package eureka_client

import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.eureka.*
import ribbon4cj.loadbalancer.*
import std.convert.*
import std.collection.*
import std.reflect.*
import std.time.*
import std.sync.*

main() {
    let eurekaClient = EurekaClient("localhost", 8761)
    eurekaClient.trace = true

    println("==========================All Applications==========================")
    let apps = eurekaClient.getApplications()
    println(apps.toJson().toJsonString())
    println()

    let appName = "MyHelloServer"
    let port = 7115
    let instanceId = "localhost:${appName}:${port}"
    let registerIns = getRegisterInstanceInfo(appName, 7115)

    println("==========================Register: ${appName}/${instanceId}==========================")
    let success = eurekaClient.register(registerIns)
    println(success)
    println()

    hearBeat(eurekaClient, appName, instanceId, Duration.second * 3)
    hearBeat(eurekaClient, appName, instanceId, Duration.second * 3)

    spawn {
        while (true) {
            hearBeat(eurekaClient, appName, instanceId, Duration.second * 40)
        }
    }

    println("==========================Applcation: ${appName}==========================")
    let app = eurekaClient.getApplication(appName)
    println(app.toJson().toJsonString())
    println()

    println("==========================Instance: ${instanceId}==========================")
    let ins = eurekaClient.getInstance(appName, "${instanceId}")
    println(ins.toJson().toJsonString())
    println()

    println("==========================Instance: ${instanceId}==========================")
    let ins2 = eurekaClient.getInstance("${instanceId}")
    println(ins2.toJson().toJsonString())
    println()

    sleep(Duration.minute * 10)

    deRegister(eurekaClient, appName, instanceId)

    return
}

func hearBeat(eurekaClient: EurekaClient, appName: String, instanceId: String, duration: Duration) {
    println("==========================Send HeatBear to ${appName}/${instanceId}==========================")
    let hbSucc = eurekaClient.hearbeat(appName, "${instanceId}")
    println(hbSucc)
    println()

    sleep(duration)
}

func deRegister(eurekaClient: EurekaClient, appName: String, instanceId: String) {
    println("==========================De-register: ${appName}/${instanceId}==========================")
    let result = eurekaClient.deregister(appName, instanceId)
    println(result)
}

func getRegisterInstanceInfo(appName: String, port: Int64) {
    let instanceInfo = InstanceInfo()
    instanceInfo.instanceId = "localhost:${appName}:${port}"
    instanceInfo.hostName = "localhost"
    instanceInfo.app = appName
    instanceInfo.ipAddr = "127.0.0.1"
    instanceInfo.status = "UP"
    instanceInfo.overriddenStatus = "UNKNOWN"
    instanceInfo.vipAddress = appName
    //instanceInfo.secureVipAddress = appName
    let portW = PortWrapper()
    portW.port = port
    portW.enabled = "true"
    instanceInfo.port = portW
    instanceInfo.countryId = 1
    instanceInfo.dataCenterInfo = getDataCenterInfo()

    let metadata = HashMap<String, String>()
    metadata.add("instanceId", "HelloServer:${port}")
    metadata.add("management.port", "${port}")
    instanceInfo.metadata = metadata

    return instanceInfo
}

func getDataCenterInfo() {
    let dataCenterInfo = DefaultDataCenterInfo()
    dataCenterInfo.clazz = "com.netflix.appinfo.InstanceInfo$DefaultDataCenterInfo"
    dataCenterInfo.name = "MyOwn"
    return dataCenterInfo
}
