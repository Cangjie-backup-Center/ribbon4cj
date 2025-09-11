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
 * 通用LoadBalancer实现
 * 
 * @author yangfuping
 */
public open class BaseLoadBalancer <: LoadBalancer & Resource {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")

    private var _name: String = "default_loadbalancer"

    private var _rule: Rule = RandRibbonRule()

    private var _retryHandler: RetryHandler = DefaultRetryHandler()

    private var _pingServer: PingServer = DummyPing()

    private var _pingStrategy: PingStrategy = SerialPingStrategy()

    private var _loadbalancerStats: ILoadBalancerStats = LoadBalancerStats()

    private var _healthCheckDuration = Duration.second * 10

    private var _maxTotalPingDuration = Duration.second * 5

    private var _statisDuration = Duration.second * 30

    private var _healthCheckTimer: ?Timer = None

    private let interceptors = ArrayList<LoadBalancerInterceptor>()

    private let allServers = ArrayList<ServerInstance>()

    private let reachableServers = ArrayList<ServerInstance>()

    protected let rwLock = ReadWriteLock()

    private let closed = AtomicBool(false)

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

    public open func initialize() {
        if (!(pingServer is DummyPing)) {
            let pinger = Pinger(this)
            pinger.runPing()
            if (_healthCheckDuration > Duration.Zero) {
                _healthCheckTimer = Timer.repeat(_healthCheckDuration, _healthCheckDuration, {=> pinger.runPing()})
            }
        }
    }

    public open func chooseServer(): ?ServerInstance {
        return rule.choose(this)
    }

    public open func chooseServer(key: ?RequestContext): ?ServerInstance {
        if (let Some(context) <- key) {
            return rule.choose(this, context)
        } else {
            return rule.choose(this)
        }
    }

    public open func markServerDown(instance: ServerInstance): Unit {
        var hasRemoved = false
        synchronized(rwLock.writeLock) {
            if (reachableServers.contains(instance)) {
                reachableServers.removeIf() {
                    item: ServerInstance => item == instance
                }
                hasRemoved = true
            }
        }

        if (hasRemoved) {
            logger.warn("Mark backend server ${instance} to broken status.")
        }
    }

    public open func markServerDown(servers: ArrayList<ServerInstance>): Unit {
        let hasRemoved = AtomicBool(false)
        synchronized(rwLock.writeLock) {
            reachableServers.removeIf() {
                item: ServerInstance =>
                if (servers.contains(item)) {
                    hasRemoved.store(true)
                    return true
                }
                return false
            }
        }

        if (hasRemoved.load()) {
            let brokenServersResp = LoadBalancerUtils.stringifyOfServers(servers)
            logger.warn("Mark backend server(s) ${brokenServersResp} to broken status.")
        }
    }

    public open func recoverAliveServer(instance: ServerInstance): Unit {
        var hasAppend = false
        synchronized(rwLock.writeLock) {
            if (allServers.contains(instance) && !reachableServers.contains(instance)) {
                hasAppend = true
                reachableServers.add(instance)
            }
        }

        if (hasAppend) {
            logger.info("Available server ${instance} has been added to LoadBalancer ${this.name}.")
        }
    }

    public open func recoverAliveServer(servers: ArrayList<ServerInstance>): Unit {
        var hasAppend = false
        var recoverdServers = ArrayList<ServerInstance>()
        synchronized(rwLock.writeLock) {
            for (instance in servers) {
                if (allServers.contains(instance) && !reachableServers.contains(instance)) {
                    hasAppend = true
                    reachableServers.add(instance)
                    recoverdServers.add(instance)
                }
            }
        }

        if (hasAppend) {
            logger.info("Available servers ${recoverdServers} have been added to LoadBalancer ${this.name}.")
        }
    }

    public open func setServerList(instances: ArrayList<ServerInstance>): Unit {
        synchronized(rwLock.writeLock) {
            allServers.clear()
            allServers.add(all: instances)
            if (loadbalancerStats.loadBalancer.isNone()) {
                loadbalancerStats.loadBalancer = this
            }
            loadbalancerStats.updateServerList(instances)
        }
    }

    public func getAllServers(): ArrayList<ServerInstance> {
        try {
            rwLock.readLock.lock()
            return allServers
        } finally {
            rwLock.readLock.unlock()
        }
    }

    public func getReachableServers(): ArrayList<ServerInstance> {
        try {
            rwLock.readLock.lock()
            return reachableServers
        } finally {
            rwLock.readLock.unlock()
        }
    }

    public func forceQuickPing() {
        if (!(pingServer is DummyPing)) {
            try {
                let pinger = Pinger(this)
                pinger.runPing()
            } catch (ex: Exception) {
                logger.error("LoadBalancer [${name}]: Error running forceQuickPing()", ex);
            }
        }
    }

    public func addInterceptor(interceptor: LoadBalancerInterceptor): Unit {
        this.interceptors.add(interceptor)
    }

    public func getInterceptors(): ArrayList<LoadBalancerInterceptor> {
        return interceptors
    }

    public func toString() {
        let typeinfo = TypeInfo.of(this)
        return "${typeinfo.name}{name=${name}}"
    }

    public func isClosed() {
        return closed.load()
    }

    public func close() {
        if (closed.compareAndSwap(false, true)) {
            doClose()
        }
    }

    protected open func doClose() {
        if (let Some(timer) <- _healthCheckTimer) {
            timer.cancel()
            _healthCheckTimer = None
        }
    }
}
