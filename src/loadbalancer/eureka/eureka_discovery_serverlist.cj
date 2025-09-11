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

package ribbon4cj.loadbalancer.eureka

/**
 * 基于Eureka注册中心的动态实例列表
 *
 * @author yangfuping
 */
public class EurekaDiscoveryServerList <: ServerList {
    private let eurekaClient: EurekaClient

    private let vipAddresses: String

    private var isSecure: Bool = false

    private var useIpAddr: Bool = true

    public init(eurekaClient: EurekaClient, vipAddresses: String, useIpAddr!: Bool = true, isSecure!: Bool = false) {
        this.eurekaClient = eurekaClient
        this.vipAddresses = vipAddresses
        this.useIpAddr = useIpAddr
        this.isSecure = isSecure
    }

    public func getInitialListOfServers(): ArrayList<ServerInstance> {
        return obtainServersViaDiscovery()
    }

    public func getUpdateListOfServers(): ArrayList<ServerInstance> {
        return obtainServersViaDiscovery()
    }

    private func obtainServersViaDiscovery(): ArrayList<ServerInstance> {
        let results = ArrayList<ServerInstance>()
        for (address in vipAddresses.split(",")) {
            if (!isSecure) {
                appendInstances(results, address)
            } else {
                appendSecureInstances(results, address)
            }
        }

        return results
    }

    private func appendInstances(results: ArrayList<ServerInstance>, address: String) {
        let instances = eurekaClient.getInstancesByVipAddress(address)
        for (instance in instances) {
            if (instance.status == InstanceStatus.UP.value()) {
                var host = instance.hostName
                if (useIpAddr) {
                    host = instance.ipAddr
                }
                let portWrapper = instance.port
                let port = UInt16(portWrapper.port)
                let zone = InstanceInfo.getZone(instance)

                if (Bool.parse(portWrapper.enabled)) {
                    let server = ServerInstance(host, port, zone: zone)
                    results.add(server)
                }
            }
        }
    }

    private func appendSecureInstances(results: ArrayList<ServerInstance>, address: String) {
        let instances = eurekaClient.getInstancesBySecureVipAddress(address)
        for (instance in instances) {
            if (instance.status == InstanceStatus.UP.value()) {
                var host = instance.hostName
                if (useIpAddr) {
                    host = instance.ipAddr
                }

                if (let Some(portWrapper) <- instance.securePort) {
                    let port = UInt16(portWrapper.port)
                    let zone = InstanceInfo.getZone(instance)

                    if (Bool.parse(portWrapper.enabled)) {
                        let server = ServerInstance(host, port, secure: true, zone: zone)
                        results.add(server)
                    }
                }
            }
        }
    }
}
