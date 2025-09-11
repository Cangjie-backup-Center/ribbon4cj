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
 * 单个区域的负载均衡器，用于区域感知负载均衡器中使用
 *
 * @author yangfuping
 * 
 */
protected class SingleZoneLoadBalancer <: LoadBalancer {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")
 
    private var _name: String = "single_zone_load_balancer"

    private var _rule: Rule = RandRibbonRule()

    private var _retryHandler: RetryHandler = DefaultRetryHandler()

    private var _pingServer: PingServer = DummyPing()

    private var _pingStrategy: PingStrategy = SerialPingStrategy()

    private var _healthCheckDuration = Duration.second * 10

    private var _maxTotalPingDuration = Duration.second * 5

    private var _statisDuration = Duration.second * 30

    private var _loadbalancerStats: ILoadBalancerStats = DummyLoadBalancerStats()

    private let zoneServers: ArrayList<ServerInstance>

    protected let rwLock: ReadWriteLock

    public init(zoneServers: ArrayList<ServerInstance>, rwLock: ReadWriteLock) {
        this.zoneServers = zoneServers
        this.rwLock = rwLock
    }

    public mut prop name: String {
        get() {
            return this._name
        }
        set(v) {
            this._name = v
        }
    }

    public mut prop pingServer: PingServer {
        get() {
            return this._pingServer
        }
        set(v) {
            this._pingServer = v
        }
    }

    public mut prop pingStrategy: PingStrategy {
        get() {
            return this._pingStrategy
        }
        set(v) {
            this._pingStrategy = v
        }
    }

    public mut prop healthCheckDuration: Duration {
        get() {
            return this._healthCheckDuration
        }
        set(v) {
            this._healthCheckDuration = v
        }
    }

    public mut prop maxTotalPingDuration: Duration {
        get() {
            return this._maxTotalPingDuration
        }
        set(v) {
            this._maxTotalPingDuration = v
        }
    }

    public mut prop statisDuration: Duration {
        get() {
            return this._statisDuration
        }
        set(v) {
            this._statisDuration = v
        }
    }

    public mut prop rule: Rule {
        get() {
            return this._rule
        }
        set(v) {
            this._rule = v
        }
    }

    public mut prop retryHandler: RetryHandler {
        get() {
            return this._retryHandler
        }
        set(v) {
            this._retryHandler = v
        }
    }

    public mut prop loadbalancerStats: ILoadBalancerStats {
        get() {
            return this._loadbalancerStats
        }
        set(v) {
            this._loadbalancerStats = v
        }
    }

    public func chooseServer(): ?ServerInstance {
        return rule.choose(this)
    }

    public func chooseServer(key: ?RequestContext): ?ServerInstance {
        if (let Some(context) <- key) {
            return rule.choose(this, context)
        } else {
            return rule.choose(this)
        }
    }

    public func markServerDown(instance: ServerInstance): Unit {
        // do nothing
    }

    public func markServerDown(servers: ArrayList<ServerInstance>): Unit {
        // do nothing
    }

    public func recoverAliveServer(instance: ServerInstance): Unit {
        // do nothing
    }

    public func recoverAliveServer(servers: ArrayList<ServerInstance>): Unit {
        // do nothing
    }

    public func addInterceptor(interceptor: LoadBalancerInterceptor): Unit {
        // do nothing
    }

    public func getInterceptors(): ArrayList<LoadBalancerInterceptor> {
        throw LoadBalancerException(
            "Unspported operation: invoke SingleZoneLoadBalancer::getInterceptors is not allowed!")
    }

    public func getAllServers(): ArrayList<ServerInstance> {
        try {
            rwLock.readLock.lock()
            return zoneServers
        } finally {
            rwLock.readLock.unlock()
        }
    }

    public func getReachableServers(): ArrayList<ServerInstance> {
        try {
            rwLock.readLock.lock()
            return zoneServers
        } finally {
            rwLock.readLock.unlock()
        }
    }

    public func toString() {
        let typeinfo = TypeInfo.of(this)
        return "${typeinfo.name}{name=${name}}"
    }

    public open func close() {
    }
}
