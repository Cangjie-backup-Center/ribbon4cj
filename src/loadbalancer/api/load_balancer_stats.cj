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

package ribbon4cj.loadbalancer.api

/**
 * 请求统计接口ILoadBalancerStats的实现类，统计实例和区域处理的请求数，以及实例处理请求平均响应时间
 *
 * @author yangfuping
 */
public class LoadBalancerStats <: ILoadBalancerStats {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")

    private let serverStats = ConcurrentHashMap<ServerInstance, ServerStats>()
    private let zoneStats = ConcurrentHashMap<String, ZoneStats>()

    private var _loadBalancer: ?LoadBalancer = None

    public mut prop loadBalancer: ?LoadBalancer {
        get() {
            return _loadBalancer
        }
        set(v) {
            this._loadBalancer = v
        }
    }

    public func updateServerList(servers: ArrayList<ServerInstance>) {
        let iter = serverStats.iterator()
        let allZones = getZones(servers)
        let removedServers = ArrayList<ServerInstance>()
        while (true) {
            match (iter.next()) {
                case Some(entry) =>
                    var instance = entry[0]
                    if (!servers.contains(instance)) {
                        removedServers.add(instance)
                    }
                case None => break
            }
        }

        let zoneIter = zoneStats.iterator()
        let removedZones = ArrayList<String>()
        while (true) {
            match (zoneIter.next()) {
                case Some(entry) =>
                    var zone = entry[0]
                    if (!allZones.contains(zone)) {
                        removedZones.add(zone)
                    }
                case None => break
            }
        }

        for (instance in removedServers) {
            serverStats.remove(instance)
            if (logger.isLoggable(LogLevel.DEBUG)) {
                logger.debug("Remove ServerStats: ${instance}")
            }
        }

        for (zone in removedZones) {
            zoneStats.remove(zone)
            if (logger.isLoggable(LogLevel.DEBUG)) {
                logger.debug("Remove ZoneStats: ${zone}")
            }
        }
    }

    private func getZones(servers: ArrayList<ServerInstance>): ArrayList<String> {
        let zones = ArrayList<String>()
        for (instance in servers) {
            let zone = instance.getZone()
            if (!zones.contains(zone)) {
                zones.add(zone)
            }

            if (!zoneStats.contains(zone)) {
                if (let Some(loadBalancer) <- _loadBalancer) {
                    if (let zoneLoadBalancer: IZoneAwareLoadBalancer <- loadBalancer) {
                        let zoneStat = ZoneStats(zone, zoneLoadBalancer)
                        if (logger.isLoggable(LogLevel.DEBUG)) {
                            logger.debug("Add ZoneStats: ${zone}")
                        }
                        zoneStats.add(zone, zoneStat)
                    }
                }
            }
        }
        return zones
    }

    public func recordPreInvoke(instance: ServerInstance) {
        preRecordServerStats(instance)
        preRecordZoneStats(instance)
    }

    /**
     * 记录实例的总调用次数和活跃调用次数
     *
     */
    private func preRecordServerStats(instance: ServerInstance) {
        if (let Some(existStat) <- serverStats.get(instance)) {
            existStat.incrementTotalRequest()
            existStat.incrementActiveRequest()
            return
        }

        var serverStat = ServerStats(instance)
        if (let Some(existStat) <- serverStats.addIfAbsent(instance, serverStat)) {
            existStat.incrementTotalRequest()
            existStat.incrementActiveRequest()
            return
        }

        if (let Some(loadBalancer) <- _loadBalancer) {
            serverStat.statisDuration = loadBalancer.statisDuration
        }
        serverStat.incrementTotalRequest()
        serverStat.incrementActiveRequest()
        return
    }

    /**
     * 记录区域的总调用次数和活跃调用次数
     *
     */
    private func preRecordZoneStats(instance: ServerInstance) {
        if (let Some(loadBalancer) <- _loadBalancer) {
            if (let zoneLoadBalancer: IZoneAwareLoadBalancer <- loadBalancer) {
                let zone = instance.getZone()
                if (let Some(existZoneStat) <- zoneStats.get(instance.getZone())) {
                    existZoneStat.incrementTotalRequest()
                    existZoneStat.incrementActiveRequest()
                    return
                }

                var zoneStat = ZoneStats(zone, zoneLoadBalancer)
                if (let Some(existZoneStat) <- zoneStats.addIfAbsent(zone, zoneStat)) {
                    existZoneStat.incrementTotalRequest()
                    existZoneStat.incrementActiveRequest()
                    return
                }

                zoneStat.incrementTotalRequest()
                zoneStat.incrementActiveRequest()
            }
        }
        return
    }

    public func recordPostInvoke(instance: ServerInstance) {
        if (let Some(existStat) <- serverStats.get(instance)) {
            existStat.decrementActiveRequest()
        }

        if (let Some(existZoneStat) <- zoneStats.get(instance.getZone())) {
            existZoneStat.decrementActiveRequest()
        }
    }

    public func recordPostInvoke(instance: ServerInstance, startTime: DateTime, endTime: DateTime): Unit {
        if (let Some(existStat) <- serverStats.get(instance)) {
            existStat.decrementActiveRequest()
            existStat.recordResponseTime(startTime, endTime)
        }

        if (let Some(existZoneStat) <- zoneStats.get(instance.getZone())) {
            existZoneStat.decrementActiveRequest()
        }
    }

    public func getServerStats(instance: ServerInstance): ?ServerStats {
        return serverStats.get(instance)
    }

    public func selectZone(): ?String {
        let sortedList = ArrayList<ZoneWithLoad>()
        for (entry in zoneStats) {
            let zone = entry[0]
            let zoneStats = entry[1]
            let totalRequestsPerServer = zoneStats.getTotalReqeustsPerServer()
            let loadPerServer = zoneStats.getLoadPerServer()
            let zoneWithLoad = ZoneWithLoad(zone, loadPerServer, totalRequestsPerServer)
            sortedList.add(zoneWithLoad)
        }

        if (logger.isLoggable(LogLevel.DEBUG)) {
            logger.debug("All zone status: " + getZoneWithLoadInfo(sortedList))
        }

        if (let Some(loadBalancer) <- _loadBalancer) {
            if (let zoneLoadBalancer: IZoneAwareLoadBalancer <- loadBalancer) {
                let reachableServersZoneMap = zoneLoadBalancer.reachableServersZoneMap
                if (sortedList.size == 1) {
                    let zone = sortedList[0].zone
                    if (reachableServersZoneMap.contains(zone)) {
                        return zone
                    }
                }

                if (sortedList.size > 0) {
                    sort(sortedList)

                    if (logger.isLoggable(LogLevel.DEBUG)) {
                        logger.debug(
                            "Reachable servers for zones: " + getReachableServersZoneInfo(reachableServersZoneMap))
                    }

                    for (i in 0..sortedList.size) {
                        let zone = sortedList[i].zone
                        if (reachableServersZoneMap.contains(zone)) {
                            return zone
                        }
                    }
                }
            }
        }

        return None
    }

    private func getZoneWithLoadInfo(zoneWithLoadList: ArrayList<ZoneWithLoad>): String {
        let builder = StringBuilder()
        builder.append("{")
        for (i in 0..zoneWithLoadList.size) {
            let zoneWithLoad = zoneWithLoadList[i]
            builder.append(
                "[zone=${zoneWithLoad.zone}, loadPerServer=${zoneWithLoad.loadPerServer}}, totalRequestPerServer=${zoneWithLoad.totalRequestPerServer}]")
            if (i < zoneWithLoadList.size - 1) {
                builder.append(", ")
            }
        }
        builder.append("}")

        return builder.toString()
    }

    private func getReachableServersZoneInfo(reachableServersZoneMap: HashMap<String, ArrayList<ServerInstance>>): String {
        let builder = StringBuilder()
        builder.append("{")
        var index = 0
        for ((zone, servers) in reachableServersZoneMap) {
            let serversInfo = getServersInfo(servers)
            builder.append("[zone: ${zone}, servers: ${serversInfo}]")
            index++
            if (index < reachableServersZoneMap.size - 1) {
                builder.append(", ")
            }
        }
        builder.append("}")
        return builder.toString()
    }

    private func getServersInfo(instances: ArrayList<ServerInstance>): String {
        let builder = StringBuilder()
        var index = 0
        for (instance in instances) {
            builder.append(instance)
            index++
            if (index < instances.size - 1) {
                builder.append(", ")
            }
        }
        return builder.toString()
    }
}

class ZoneWithLoad <: Comparable<ZoneWithLoad> & ToString {
    private let _zone: String
    private let _loadPerServer: Float64
    private let _totalRequestPerServer: Float64

    public init(zone: String, loadPerServer: Float64, _totalRequestPerServer: Float64) {
        this._zone = zone
        this._loadPerServer = loadPerServer
        this._totalRequestPerServer = _totalRequestPerServer
    }

    public prop zone: String {
        get() {
            return _zone
        }
    }

    public prop loadPerServer: Float64 {
        get() {
            return _loadPerServer
        }
    }

    public prop totalRequestPerServer: Float64 {
        get() {
            return _totalRequestPerServer
        }
    }

    public func compare(that: ZoneWithLoad): Ordering {
        // 先比较当前的平均负载，再比较平均服务过的总请求数
        if (_loadPerServer > that._loadPerServer) {
            return Ordering.GT
        } else if (_loadPerServer == that._loadPerServer) {
            if (_totalRequestPerServer > that._totalRequestPerServer) {
                return Ordering.GT
            } else if (_totalRequestPerServer == that._totalRequestPerServer) {
                return Ordering.EQ
            } else {
                return Ordering.LT
            }
        } else {
            return Ordering.LT
        }
    }

    public operator func <(rhs: ZoneWithLoad): Bool {
        // 先比较当前的平均负载，再比较平均服务过的总请求数
        return (_loadPerServer == rhs._loadPerServer && _totalRequestPerServer < rhs._totalRequestPerServer) ||
            _loadPerServer < rhs._loadPerServer
    }

    public operator func <=(rhs: ZoneWithLoad): Bool {
        // 先比较当前的平均负载，再比较平均服务过的总请求数
        return (_loadPerServer == rhs._loadPerServer && _totalRequestPerServer <= rhs._totalRequestPerServer) ||
            _loadPerServer <= rhs._loadPerServer
    }

    public operator func ==(rhs: ZoneWithLoad): Bool {
        // 先比较当前的平均负载，再比较平均服务过的总请求数
        return _loadPerServer == rhs._loadPerServer && _totalRequestPerServer == rhs._totalRequestPerServer
    }

    public operator func >(rhs: ZoneWithLoad): Bool {
        // 先比较当前的平均负载，再比较平均服务过的总请求数
        return (_loadPerServer == rhs._loadPerServer && _totalRequestPerServer > rhs._totalRequestPerServer) ||
            _loadPerServer > rhs._loadPerServer
    }

    public operator func >=(rhs: ZoneWithLoad): Bool {
        // 先比较当前的平均负载，再比较平均服务过的总请求数
        return (_loadPerServer == rhs._loadPerServer && _totalRequestPerServer >= rhs._totalRequestPerServer) ||
            _loadPerServer > rhs._loadPerServer
    }

    public func toString(): String {
        return "ZoneWithLoad{zone=${zone}, loadPerServer=${_loadPerServer}}, totalRequestPerServer=${_totalRequestPerServer}"
    }
}
