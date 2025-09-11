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
 * 统计一个区域的状态
 *
 * @author yangfuping
 */
public class ZoneStats <: ToString {
    private let zone: String

    private let zoneLoadBalancer: IZoneAwareLoadBalancer

    private let totalRequests = AtomicInt64(0)

    private let activeRequests = AtomicInt64(0)

    public init(zone: String, zoneLoadBalancer: IZoneAwareLoadBalancer) {
        this.zone = zone
        this.zoneLoadBalancer = zoneLoadBalancer
    }

    public func incrementTotalRequest() {
        activeRequests.fetchAdd(1)
    }

    public func incrementActiveRequest() {
        totalRequests.fetchAdd(1)
    }

    public func decrementActiveRequest() {
        activeRequests.fetchSub(1)
    }

    /**
     * 获取该区域(zone)的每个实例处理过的请求数的平均值
     *
     */
    public func getTotalReqeustsPerServer(): Float64 {
        if (let Some(zoneInstances) <- zoneLoadBalancer.reachableServersZoneMap.get(zone)) {
            let instanceCount = zoneInstances.size
            if (totalRequests.load() == 0) {
                return 0.0
            }

            if (instanceCount > 0) {
                return Float64(totalRequests.load()) / Float64(zoneInstances.size)
            }
        }

        // 该区域没有实例，避免筛选到该区域
        return Float64.Max
    }

    /**
     * 获取该区域(zone)的每个实例正在处理的请求数的平均值，即平均负载
     * 在LoadBalancer/LoadBalancerClient多线程使用的场景下，该值才会大于0
     *
     */
    public func getLoadPerServer(): Float64 {
        if (let Some(zoneInstances) <- zoneLoadBalancer.reachableServersZoneMap.get(zone)) {
            let instanceCount = zoneInstances.size
            if (activeRequests.load() == 0) {
                return 0.0
            }

            if (instanceCount > 0) {
                return Float64(activeRequests.load()) / Float64(zoneInstances.size)
            }
        }

        // 该区域没有实例，避免筛选到该区域
        return Float64.Max
    }

    public func toString(): String {
        return "ZoneStats{zone=${zone}, totalRequests=${totalRequests.load()}, activeRequests=${activeRequests.load()}}"
    }
}
