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
 * 探活器，调用PingStrategy对负载均衡的所有实例列表的实例进行探活
 *
 * @author yangfuping
 *
 */
public class Pinger {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")

    private let loadBalancer: BaseLoadBalancer

    public init(loadBalancer: BaseLoadBalancer) {
        this.loadBalancer = loadBalancer
    }

    public func runPing() {
        // 先检查可用列表
        let pingServer = loadBalancer.pingServer
        let reachableServers = loadBalancer.getReachableServers()

        if (logger.isLoggable(LogLevel.DEBUG)) {
            let reachableServersResp = LoadBalancerUtils.stringifyOfServers(reachableServers)
            logger.debug("Do health check for reachable servers: ${reachableServersResp}")
        }

        let logResultPolicy = PingServerPolicy()
        logResultPolicy.logPingResult = true
        logResultPolicy.maxTotalPingDuration = loadBalancer.maxTotalPingDuration
        let result = loadBalancer.pingStrategy.pingServer(pingServer, reachableServers, logResultPolicy)
        let downServers = ArrayList<ServerInstance>()
        for ((instance, alive) in result) {
            if (!alive) {
                logger.info("The backend server ${instance} is broken.")
                downServers.add(instance)
            }
        }

        if (!downServers.isEmpty()) {
            loadBalancer.markServerDown(downServers)
        }

        // 尝试对坏实例列表进行恢复
        let allServers = loadBalancer.getAllServers()
        let brokenServers = getBrokenServers(allServers, reachableServers)
        if (logger.isLoggable(LogLevel.DEBUG)) {
            let brokenServersResp = LoadBalancerUtils.stringifyOfServers(brokenServers)
            logger.debug("Do health check for broken servers: ${brokenServersResp}")
        }

        if (!brokenServers.isEmpty()) {
            let recoveredServers = ArrayList<ServerInstance>()
            let noneLogPolicy = PingServerPolicy()
            noneLogPolicy.logPingResult = false
            noneLogPolicy.maxTotalPingDuration = loadBalancer.maxTotalPingDuration
            let recoverResult = loadBalancer.pingStrategy.pingServer(pingServer, brokenServers, noneLogPolicy)
            for ((instance, alive) in recoverResult) {
                if (alive) {
                    logger.info("The backend server ${instance} became available.")
                    recoveredServers.add(instance)
                }
            }

            if (!recoveredServers.isEmpty()) {
                if (logger.isLoggable(LogLevel.DEBUG)) {
                    let recoverServersResp = LoadBalancerUtils.stringifyOfServers(recoveredServers)
                    logger.debug("Recoverd servers: ${recoverServersResp}")
                }
                loadBalancer.recoverAliveServer(recoveredServers)
            }
        }
    }

    private func getBrokenServers(allServers: ArrayList<ServerInstance>, reachableServers: ArrayList<ServerInstance>): ArrayList<ServerInstance> {
        let brokenServers = allServers.clone()
        brokenServers.removeIf() {
            item: ServerInstance => reachableServers.contains(item)
        }
        return brokenServers
    }
}
