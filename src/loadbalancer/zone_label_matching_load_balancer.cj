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
 * 根据请求上下文信息，选出处理请求的区域标签
 *
 * @author yangfuping
 *
 */
public class ZoneLabelMatchingLoadBalancer <: ZoneAwareLoadBalancer {
    public init(serverList: ServerList, filter: ServerListFilter, serverListUpdater: ServerListUpdater) {
        super(serverList, filter, serverListUpdater)
    }

    /**
     *
     */
    public open func chooseServer(key: ?RequestContext): ?ServerInstance {
        if (let Some(singleZoneBalancer) <- chooseZoneBalancer(key)) {
            return singleZoneBalancer.chooseServer(key)
        }

        return None
    }

    private func chooseZoneBalancer(key: ?RequestContext): ?SingleZoneLoadBalancer {
        if (let Some(reqCtx) <- key) {
            // 根据标签选择区域
            if (let Some(zoneLabelChooser) <- reqCtx.zoneLabelChooser) {
                let zoneLabel = zoneLabelChooser(reqCtx)
                if (logger.isLoggable(LogLevel.DEBUG)) {
                    logger.debug("The zoneLabelChooser choose zone: " + zoneLabel)
                }
                return this.zoneToBalancers.get(zoneLabel)
            }
        }

        if (let Some(zone) <- this.loadbalancerStats.selectZone()) {
            if (logger.isLoggable(LogLevel.DEBUG)) {
                logger.debug("LoadBalancer choose zone: " + zone)
            }
            return this.zoneToBalancers.get(zone)
        }

        return None
    }
}
