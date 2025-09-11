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
 * 区域感知负载均衡器，避免将所有请求负载到同一区域的负载均衡器。
 *
 * @author yangfuping
 *
 */
public open class ZoneAwareLoadBalancer <: DynamicServerListLoadBalancer & IZoneAwareLoadBalancer {
    private let _reachableServersZoneMap = HashMap<String, ArrayList<ServerInstance>>()

    // 每个区域一个独立的负载均衡器
    private let _zoneToBalancers = HashMap<String, SingleZoneLoadBalancer>()

    public init(serverList: ServerList, filter: ServerListFilter, serverListUpdater: ServerListUpdater) {
        super(serverList, filter, serverListUpdater)
    }

    public prop reachableServersZoneMap: HashMap<String, ArrayList<ServerInstance>> {
        get() {
            return this._reachableServersZoneMap
        }
    }

    protected prop zoneToBalancers: HashMap<String, SingleZoneLoadBalancer> {
        get() {
            return this._zoneToBalancers
        }
    }

    public open func initialize() {
        this.setServerList(serverList.getInitialListOfServers())
        super.initialize()
    }

    public open func setServerList(instances: ArrayList<ServerInstance>): Unit {
        let (zoneInstances, zoneBalancers) = getZoneInstancesAndZoneBalancers(instances)
        synchronized(rwLock.writeLock) {
            super.setServerList(instances)
            _reachableServersZoneMap.clear()
            _reachableServersZoneMap.add(all: zoneInstances)

            _zoneToBalancers.clear()
            _zoneToBalancers.add(all: zoneBalancers)
        }
    }

    private func getZoneInstancesAndZoneBalancers(instances: ArrayList<ServerInstance>): (HashMap<String, ArrayList<ServerInstance>>, 
        HashMap<String, SingleZoneLoadBalancer>) {
        let zoneInstances = HashMap<String, ArrayList<ServerInstance>>()
        let zoneBalancers = HashMap<String, SingleZoneLoadBalancer>()
        for (instance in instances) {
            let zone = instance.getZone()
            if (let Some(zoneServerList) <- zoneInstances.get(zone)) {
                if (!zoneServerList.contains(instance)) {
                    zoneServerList.add(instance)
                }
            } else {
                let zoneServerList = ArrayList<ServerInstance>()
                zoneServerList.add(instance)
                zoneInstances.add(zone, zoneServerList)

                let balancer = SingleZoneLoadBalancer(zoneServerList, this.rwLock)
                balancer.name = zone
                // rule需要克隆
                balancer.rule = this.rule.clone()
                zoneBalancers.add(zone, balancer)
            }
        }
        return (zoneInstances, zoneBalancers)
    }

    public open func chooseServer(): ?ServerInstance {
        if (let Some(singleZoneBalancer) <- chooseZoneBalancer()) {
            return singleZoneBalancer.chooseServer()
        }

        return None
    }

    public open func chooseServer(key: ?RequestContext): ?ServerInstance {
        if (let Some(singleZoneBalancer) <- chooseZoneBalancer()) {
            return singleZoneBalancer.chooseServer(key)
        }

        return None
    }

    private func chooseZoneBalancer(): ?SingleZoneLoadBalancer {
        if (let Some(zone) <- this.loadbalancerStats.selectZone()) {
            if (logger.isLoggable(LogLevel.DEBUG)) {
                logger.debug("LoadBalancer choose zone: " + zone)
            }
            return this._zoneToBalancers.get(zone)
        }

        return None
    }

    public open func markServerDown(instance: ServerInstance): Unit {
        synchronized(rwLock.writeLock) {
            super.markServerDown(instance)
            let zone = instance.getZone()
            if (let Some(zoneServers) <- _reachableServersZoneMap.get(zone)) {
                zoneServers.removeIf {item: ServerInstance => item == instance}
            }
        }
    }

    public open func markServerDown(servers: ArrayList<ServerInstance>): Unit {
        synchronized(rwLock.writeLock) {
            super.markServerDown(servers)
            for (instance in servers) {
                let zone = instance.getZone()
                if (let Some(zoneServers) <- _reachableServersZoneMap.get(zone)) {
                    zoneServers.removeIf {item: ServerInstance => item == instance}
                }
            }
        }
    }

    public open func recoverAliveServer(instance: ServerInstance): Unit {
        synchronized(rwLock.writeLock) {
            super.recoverAliveServer(instance)
            let zone = instance.getZone()
            if (let Some(zoneServers) <- _reachableServersZoneMap.get(zone)) {
                if (!zoneServers.contains(instance)) {
                    zoneServers.add(instance)
                }
            }
        }
    }

    public open func recoverAliveServer(servers: ArrayList<ServerInstance>): Unit {
        synchronized(rwLock.writeLock) {
            super.recoverAliveServer(servers)
            for (instance in servers) {
                let zone = instance.getZone()
                if (let Some(zoneServers) <- _reachableServersZoneMap.get(zone)) {
                    zoneServers.add(instance)
                }
            }
        }
    }

    public open func doClose() {
        super.doClose()
        synchronized(rwLock.writeLock) {
            for ((zone, balancer) in _zoneToBalancers) {
                balancer.close()
            }
        }
    }
}
