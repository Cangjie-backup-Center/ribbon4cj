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

package ribbon4cj.loadbalancer.apollo

/**
 * 基于Apollo配置中心的动态实例列表
 * 
 * @author yangfuping
 */
public class ApolloDiscoveryServerList <: ServerList {
    private let apolloClient: ApolloConfigurationsProvider

    private let serverListKey: String

    private var useIpAddr: Bool = true

    public init(apolloClient: ApolloConfigurationsProvider, serverListKey: String, useIpAddr!: Bool = true) {
        this.apolloClient = apolloClient
        this.serverListKey = serverListKey
        this.useIpAddr = useIpAddr
    }

    public func getInitialListOfServers(): ArrayList<ServerInstance> {
        return obtainServersViaDiscovery()
    }

    public func getUpdateListOfServers(): ArrayList<ServerInstance> {
        return obtainServersViaDiscovery()
    }

    private func obtainServersViaDiscovery(): ArrayList<ServerInstance> {
        let results = ArrayList<ServerInstance>()
        let jsonConfigs = apolloClient.getConfigurations()
        if (let Some(serverList) <- jsonConfigs.get(serverListKey)) {
            let jsonValue = JsonValue.fromStr(serverList.asString().getValue())
            let serverListObject = jsonValue.asObject()
            let model = ApolloInstanceInfoList.fromJson(serverListObject)
            let instanceList = ApolloInstanceInfoList.deserialize(model)

            for (instance in instanceList.instances) {
                if (instance.enabled) {
                    var host = instance.hostName
                    if (useIpAddr) {
                        host = instance.ipAddr
                    }
                    let port = UInt16(instance.port)
                    let zone = instance.zone
                    let server = ServerInstance(host, port, zone: zone)
                    results.add(server)
                }
            }
        }

        return results
    }
}
