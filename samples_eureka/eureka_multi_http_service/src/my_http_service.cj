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

package eureka_multi_http_service

public class MyHttpService {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")

    private let eurekaClient: EurekaClient
    private let config: MyServiceConfig
    private var server: ?Server = None
    private var timer: ?Timer = None

    public init(eurekaClient: EurekaClient, config: MyServiceConfig) {
        this.eurekaClient = eurekaClient
        this.config = config
    }

    public func start() {
        let serviceName = DEFAULT_SERVICE_NAME + config.port.toString()
        println("Start HttpService ${serviceName}, listen on ${config.port}")
        let serverBuilder = ServerBuilder()
        if (let Some(serviceLogger) <- config.httpServiceLogger) {
            serverBuilder.logger(serviceLogger)
        }
        serverBuilder.addr(config.ipaddr)
        serverBuilder.port(config.port)
        let _server = serverBuilder.build()

        _server.distributor.register("/index", {httpContext => httpContext.responseBuilder.body(serviceName)})
        this.server = _server

        spawn {
            sleep(Duration.second * 1)
            registerServer(config)
            timer = Timer.repeat(config.hearBeatDuration, config.hearBeatDuration,
                {
                    => try {
                        let result = eurekaClient.hearbeat(config.appName, config.instanceId)
                    } catch (ex: Exception) {
                        logger.error("Failure to send heartbeat for ${config.appName}/${config.instanceId}", ex)
                    }
                })
        }

        // will not return until server is stoped
        _server.serve()
    }

    public func stop() {
        println(
            "==========================De-register: ${config.appName}/${config.instanceId}==========================")
        eurekaClient.deregister(config.appName, config.instanceId)

        if (let Some(timer) <- timer) {
            timer.cancel()
        }

        if (let Some(server) <- server) {
            server.close()
        }
    }

    func registerServer(config: MyServiceConfig) {
        println("==========================Register: ${config.appName}/${config.instanceId}==========================")
        let registerIns = getRegisterInstanceInfo(config)
        let success = eurekaClient.register(registerIns)
        println(success)
    }

    func getRegisterInstanceInfo(config: MyServiceConfig) {
        let instanceInfo = InstanceInfo()
        instanceInfo.instanceId = config.instanceId
        instanceInfo.hostName = config.host
        instanceInfo.app = config.appName
        instanceInfo.ipAddr = config.ipaddr
        instanceInfo.status = "UP"
        instanceInfo.overriddenStatus = "UNKNOWN"
        instanceInfo.vipAddress = config.appName
        //instanceInfo.secureVipAddress = config.appName
        let portW = PortWrapper()
        portW.port = Int64(config.port)
        portW.enabled = "true"
        instanceInfo.port = portW
        instanceInfo.countryId = 1

        let dataCenterInfo = DefaultDataCenterInfo()
        dataCenterInfo.clazz = "com.netflix.appinfo.InstanceInfo$DefaultDataCenterInfo"
        dataCenterInfo.name = "MyOwn"
        instanceInfo.dataCenterInfo = dataCenterInfo

        let metadata = HashMap<String, String>()
        metadata.add("instanceId", config.instanceId)
        metadata.add("management.port", config.port.toString())
        instanceInfo.metadata = metadata

        return instanceInfo
    }
}
