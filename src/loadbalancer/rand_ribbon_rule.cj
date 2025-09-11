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
 * 轮询规则实现
 *
 * @author yangfuping
 *
 */
public open class RandRibbonRule <: Rule {
    protected static let logger = LoggerFactory.getLogger("ribbon4cj")

    private let indexGenerator = AtomicUInt32(0)

    private var _maxRetryNums = 10

    public mut prop maxRetryNums: Int64 {
        get() {
            return this._maxRetryNums
        }
        set(v) {
            this._maxRetryNums = v
        }
    }

    public open func choose(loadBalancer: LoadBalancer): ?ServerInstance {
        let allServers = loadBalancer.getAllServers()
        let reachableServers = loadBalancer.getReachableServers()
        if (reachableServers.isEmpty() || allServers.isEmpty()) {
            logger.warn("No reachable servers available from load balancer:  ${loadBalancer}")
            return None
        }

        for (i in 0..maxRetryNums) {
            let nextIndex = nextIndex(reachableServers.size)
            let server = reachableServers[nextIndex]
            if (server.isAlive()) {
                return server
            } else {
                continue
            }
        }

        logger.warn("No available alive servers after ${maxRetryNums} tries from load balancer ${loadBalancer}")
        return None
    }

    public open func choose(loadBalancer: LoadBalancer, key: RequestContext): ?ServerInstance {
        let allServers = loadBalancer.getAllServers()
        let reachableServers = loadBalancer.getReachableServers()
        if (reachableServers.isEmpty() || allServers.isEmpty()) {
            logger.warn("No reachable servers available from load balancer:  ${loadBalancer}")
            return None
        }

        for (i in 0..maxRetryNums) {
            let nextIndex = nextIndex(reachableServers.size)
            let server = reachableServers[nextIndex]
            if (server.isAlive() && key.accept(server)) {
                return server
            } else {
                continue
            }
        }

        logger.warn("No available alive servers after ${maxRetryNums} tries from load balancer ${loadBalancer}")
        return None
    }

    private func nextIndex(modulo: Int64): Int64 {
        let current = indexGenerator.fetchAdd(1)
        let next = Int64((current + 1)) % modulo
        return next
    }

    public open func clone(): RandRibbonRule {
        let rule = RandRibbonRule()
        rule.maxRetryNums = this.maxRetryNums
        return rule
    }
}
