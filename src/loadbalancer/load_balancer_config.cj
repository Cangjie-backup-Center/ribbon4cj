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
 * LoadBalancer配置
 * 
 * @author yangfuping
 *
 */
public class LoadBalancerConfig {
    // 固定的服务端列表
    private let _serverInstances = ArrayList<ServerInstance>()

    // 动态发现的服务端列表
    private var _serverList: ServerList = DummyServerList()

    private var _serverListUpdater: ServerListUpdater = DummyServerListUpdater()

    private var _serverListFilter: ServerListFilter = DummyServerListFilter()

    private var _pingServer: PingServer = DummyPing()

    private var _rule: Rule = RandRibbonRule()

    private var _pingStrategy: PingStrategy = SerialPingStrategy()

    // 执行健康检查请求的时间间隔
    private var _healthCheckDuration = Duration.second * 10

    // 限制执行健康检查的最大时长
    private var _maxTotalPingDuration = Duration.second * 5

    // 统计请求响应时间的间隔
    private var _statisDuration = Duration.second * 30

    public func addServerInstance(instance: ServerInstance) {
        if (!_serverInstances.contains(instance)) {
            _serverInstances.add(instance)
        }
    }

    public func addServerInstances(instances: Array<ServerInstance>) {
        for (instance in instances) {
            addServerInstance(instance)
        }
    }

    public func addServerInstances(instances: ArrayList<ServerInstance>) {
        for (instance in instances) {
            addServerInstance(instance)
        }
    }

    public prop serverInstances: ArrayList<ServerInstance> {
        get() {
            return _serverInstances
        }
    }

    public mut prop serverList: ServerList {
        get() {
            return _serverList
        }
        set(v) {
            this._serverList = v
        }
    }

    public mut prop serverListUpdater: ServerListUpdater {
        get() {
            return _serverListUpdater
        }
        set(v) {
            this._serverListUpdater = v
        }
    }

    public mut prop serverListFilter: ServerListFilter {
        get() {
            return _serverListFilter
        }
        set(v) {
            this._serverListFilter = v
        }
    }

    public mut prop pingServer: PingServer {
        get() {
            return _pingServer
        }
        set(v) {
            this._pingServer = v
        }
    }

    public mut prop pingStrategy: PingStrategy {
        get() {
            return _pingStrategy
        }
        set(v) {
            this._pingStrategy = v
        }
    }

    public mut prop rule: Rule {
        get() {
            return _rule
        }
        set(v) {
            this._rule = v
        }
    }

    public mut prop healthCheckDuration: Duration {
        get() {
            return _healthCheckDuration
        }
        set(v) {
            this._healthCheckDuration = v
        }
    }

    public mut prop maxTotalPingDuration: Duration {
        get() {
            return _maxTotalPingDuration
        }
        set(v) {
            if (v > Duration.Zero) {
                this._maxTotalPingDuration = v
            }
        }
    }

    public mut prop statisDuration: Duration {
        get() {
            return this._statisDuration
        }
        set(v) {
            if (v > Duration.Zero) {
                this._statisDuration = v
            }
        }
    }
}
