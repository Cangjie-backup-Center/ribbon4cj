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
 * 动态实例列表的LoadBalancer构建器
 * 
 * @author yangfuping
 *
 */
public class DynamicLoadBalancerBuilder {
    public let config: LoadBalancerConfig

    public static func builder() {
        return DynamicLoadBalancerBuilder()
    }

    public static func builder(config: LoadBalancerConfig) {
        return DynamicLoadBalancerBuilder(config)
    }

    private init() {
        config = LoadBalancerConfig()
    }

    private init(config: LoadBalancerConfig) {
        this.config = config
    }

    public func serverList(serverList: ServerList): DynamicLoadBalancerBuilder {
        config.serverList = serverList
        return this
    }

    public func serverListUpdater(serverListUpdater: ServerListUpdater): DynamicLoadBalancerBuilder {
        config.serverListUpdater = serverListUpdater
        return this
    }

    public func serverListFilter(serverListFilter: ServerListFilter): DynamicLoadBalancerBuilder {
        config.serverListFilter = serverListFilter
        return this
    }

    public func rule(rule: Rule): DynamicLoadBalancerBuilder {
        config.rule = rule
        return this
    }

    public func pingServer(pingServer: PingServer): DynamicLoadBalancerBuilder {
        config.pingServer = pingServer
        return this
    }

    public func pingStrategy(pingStrategy: PingStrategy): DynamicLoadBalancerBuilder {
        config.pingStrategy = pingStrategy
        return this
    }

    public func healthCheckDuration(healthCheckDuration: Duration): DynamicLoadBalancerBuilder {
        config.healthCheckDuration = healthCheckDuration
        return this
    }

    public func statisDuration(statisDuration: Duration): DynamicLoadBalancerBuilder {
        config.statisDuration = statisDuration
        return this
    }

    public func build(): LoadBalancer {
        let dynamicBalancer = DynamicServerListLoadBalancer(config.serverList, config.serverListFilter,
            config.serverListUpdater)
        dynamicBalancer.rule = config.rule
        dynamicBalancer.pingServer = config.pingServer
        dynamicBalancer.pingStrategy = config.pingStrategy
        dynamicBalancer.healthCheckDuration = config.healthCheckDuration
        var maxTotalPingDuration = config.maxTotalPingDuration
        if (config.healthCheckDuration > Duration.Zero && maxTotalPingDuration > config.healthCheckDuration) {
            maxTotalPingDuration = config.healthCheckDuration
        }
        dynamicBalancer.maxTotalPingDuration = maxTotalPingDuration
        dynamicBalancer.statisDuration = config.statisDuration

        dynamicBalancer.initialize()
        return dynamicBalancer
    }
}
