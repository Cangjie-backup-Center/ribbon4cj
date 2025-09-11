/**
 * Copyright [2024-2025] Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

package ribbon4cj.loadbalancer

/**
 * 基于响应时间作为权重的负载均衡算法
 *
 * @author yangfuping
 *
 */
public open class WeightedResponseTimeRule <: RandRibbonRule {
    private let _weightedServers = AtomicReference<WeightedServers>(WeightedServers.ALL_ZERO_WEIGHTED_SERVERS)

    private let random = Random()

    private var maintainWeightTask = AtomicOptionReference<MaintainWeightsTask>()

    private var loadBalancer: ?LoadBalancer = None

    private let theadIdGen = AtomicInt64(0)

    private var _maintainWeightDuration = Duration.second * 10

    public mut prop maintainWeightDuration: Duration {
        get() {
            return _maintainWeightDuration
        }
        set(v) {
            if (v > Duration.Zero) {
                this._maintainWeightDuration = v
            }
        }
    }

    private func startMaintainTaskIfNeed() {
        if (maintainWeightTask.load().isNone()) {
            let task = MaintainWeightsTask(this, Duration.second * 10)
            if (maintainWeightTask.compareAndSwap(None, task)) {
                spawn {
                    Thread.currentThread.name = "Maintain-Weights-" + theadIdGen.fetchAdd(1).toString()
                    task.run()
                }
            }
        }
    }

    public open func choose(loadBalancer: LoadBalancer): ?ServerInstance {
        if (this.loadBalancer.isNone()) {
            this.loadBalancer = loadBalancer
        }
        startMaintainTaskIfNeed()

        let reachableServers = loadBalancer.getReachableServers()
        if (reachableServers.isEmpty()) {
            logger.warn("No reachable servers available from load balancer:  ${loadBalancer}")
            return None
        }

        let weightedServers = _weightedServers.load()
        let accumulatedWeights = weightedServers.accumulatedWeights
        // 列表中的最后一个数值为所有权重之和
        let maxTotalWeight = if (accumulatedWeights.size == 0) {
            0.0
        } else {
            accumulatedWeights[accumulatedWeights.size - 1]
        }

        if (maxTotalWeight < 0.001) {
            return super.choose(loadBalancer)
        }

        if (!isSame(reachableServers, weightedServers.rechableServers)) {
            if (let Some(maintainWeightTask) <- maintainWeightTask.load()) {
                // 唤醒维护权重的任务
                maintainWeightTask.wakeup()
            }

            return super.choose(loadBalancer)
        }

        for (i in 0..maxRetryNums) {
            let randomWeight = random.nextFloat64() * maxTotalWeight
            for (i in 0..accumulatedWeights.size) {
                let weight = accumulatedWeights[i]
                if (weight >= randomWeight) {
                    let server = reachableServers[i]
                    if (server.isAlive()) {
                        return server
                    } else {
                        break
                    }
                }
            }
        }

        logger.warn("No available alive servers after ${maxRetryNums} tries from load balancer ${loadBalancer}")
        return None
    }

    public open func choose(loadBalancer: LoadBalancer, key: RequestContext): ?ServerInstance {
        if (this.loadBalancer.isNone()) {
            this.loadBalancer = loadBalancer
        }
        startMaintainTaskIfNeed()

        let reachableServers = loadBalancer.getReachableServers()
        if (reachableServers.isEmpty()) {
            logger.warn("No reachable servers available from load balancer:  ${loadBalancer}")
            return None
        }

        let weightedServers = _weightedServers.load()
        let accumulatedWeights = weightedServers.accumulatedWeights
        // 列表中的最后一个数值为所有权重之和
        let maxTotalWeight = if (accumulatedWeights.size == 0) {
            0.0
        } else {
            accumulatedWeights[accumulatedWeights.size - 1]
        }

        if (maxTotalWeight < 0.001) {
            return super.choose(loadBalancer)
        }

        if (!isSame(reachableServers, weightedServers.rechableServers)) {
            if (let Some(maintainWeightTask) <- maintainWeightTask.load()) {
                // 唤醒维护权重的任务
                maintainWeightTask.wakeup()
            }

            return super.choose(loadBalancer)
        }

        for (i in 0..maxRetryNums) {
            let randomWeight = random.nextFloat64() * maxTotalWeight
            for (i in 0..accumulatedWeights.size) {
                let weight = accumulatedWeights[i]
                if (weight >= randomWeight) {
                    let server = reachableServers[i]
                    if (server.isAlive() && key.accept(server)) {
                        return server
                    } else {
                        break
                    }
                }
            }
        }

        logger.warn("No available alive servers after ${maxRetryNums} tries from load balancer ${loadBalancer}")
        return None
    }

    private func isSame(instances: ArrayList<ServerInstance>, compareInstances: ArrayList<ServerInstance>) {
        if (instances.size != compareInstances.size) {
            return false
        }

        for (i in 0..instances.size) {
            if (instances[i] != compareInstances[i]) {
                return false
            }
        }

        return true
    }

    public func maintainWeights() {
        if (let Some(loadBalancer) <- this.loadBalancer) {
            let reachableServers = loadBalancer.getReachableServers()
            if (reachableServers.isEmpty()) {
                let weightedServers = WeightedServers.ALL_ZERO_WEIGHTED_SERVERS
                _weightedServers.store(weightedServers)
            } else {
                let storeServers = reachableServers.clone()
                let accumulatedWeights = ArrayList<Float64>(storeServers.size)
                let lbStats = loadBalancer.loadbalancerStats
                var allZero = true

                var totalResponseTime = 0.0
                let responseTimes = ArrayList<Float64>(storeServers.size)
                for (server in storeServers) {
                    if (let Some(serverStat) <- lbStats.getServerStats(server)) {
                        let avgResponseTime = serverStat.getResponseTimeAvg()
                        if (avgResponseTime - 0.001 > 0.0) {
                            totalResponseTime += avgResponseTime
                            responseTimes.add(avgResponseTime)
                            allZero = false
                            continue
                        }
                    }

                    responseTimes.add(0.0)
                }

                if (allZero) {
                    // 所有实例尚无统计数据的情况
                    let weightedServers = WeightedServers.ALL_ZERO_WEIGHTED_SERVERS
                    _weightedServers.store(weightedServers)
                    logger.info("All severs's weighted is 0.0")
                } else {
                    // 每个服务器的权重为（所有服务器的响应时间之和 - 该服务器的响应时间），
                    // 因此响应时间越长，权重越小，被选择的可能性就越小。
                    var weightSoFar = 0.0
                    for (i in 0..storeServers.size) {
                        let weight = totalResponseTime - responseTimes[i]
                        weightSoFar += weight
                        accumulatedWeights.add(weightSoFar)
                    }

                    let weightedServers = WeightedServers(storeServers, accumulatedWeights)
                    _weightedServers.store(weightedServers)

                    logger.info("All severs's weight: " + getWeightedInfoForServer(reachableServers, accumulatedWeights))
                }
            }
        }
    }

    private func getWeightedInfoForServer(servers: ArrayList<ServerInstance>, accumulatedWeights: ArrayList<Float64>): String {
        let builder = StringBuilder()

        if (servers.size == accumulatedWeights.size) {
            var lowerLimit = 0.0
            builder.append("{")
            for (i in 0..servers.size) {
                let instance = servers[i]
                let topLimit = accumulatedWeights[i]
                let weight = topLimit - lowerLimit
                builder.append("[${instance}: weight=${weight}]")
                if (i < servers.size - 1) {
                    builder.append(", ")
                }
                lowerLimit = topLimit
            }
            builder.append("}")
        }

        return builder.toString()
    }

    public open func clone(): WeightedResponseTimeRule {
        let rule = WeightedResponseTimeRule()
        rule.maxRetryNums = this.maxRetryNums
        rule.maintainWeightDuration = this.maintainWeightDuration
        return rule
    }
}

class WeightedServers {
    static let ALL_ZERO_WEIGHTED_SERVERS = WeightedServers(ArrayList<ServerInstance>(), ArrayList<Float64>())

    // 实例列表
    let rechableServers: ArrayList<ServerInstance>
    // 实例对应的权重
    let accumulatedWeights: ArrayList<Float64>

    public init(rechableServers: ArrayList<ServerInstance>, accumulatedWeights: ArrayList<Float64>) {
        this.rechableServers = rechableServers
        this.accumulatedWeights = accumulatedWeights
    }
}

// 维护实例权重的线程
class MaintainWeightsTask {
    private let weightedRule: WeightedResponseTimeRule

    private let maintainDuration: Duration

    private let mutex = Mutex()

    private let condition = synchronized(mutex) {
        mutex.condition()
    }

    public init(weightedRule: WeightedResponseTimeRule, maintainDuration: Duration) {
        this.weightedRule = weightedRule
        this.maintainDuration = maintainDuration
    }

    public func run() {
        while (true) {
            synchronized(mutex) {
                condition.wait(timeout: maintainDuration)
            }

            weightedRule.maintainWeights()
        }
    }

    public func wakeup() {
        synchronized(mutex) {
            condition.notify()
        }
    }
}
