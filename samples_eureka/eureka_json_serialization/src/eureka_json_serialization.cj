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

package eureka_json_serialization

import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.eureka.*
import ribbon4cj.loadbalancer.*
import std.convert.*
import std.collection.*
import std.reflect.*
import std.time.*

main() {
    testPortWrapper()
    testDataCenter()
    testLeaseInfo()
    testInstanceInfo()
    testApplication()
    testApplications()
}

func testPortWrapper() {
    let wrapper = PortWrapper()
    wrapper.port = 8081
    wrapper.enabled = "true"

    let json = wrapper.toJson().toString()
    println(json)

    let model = PortWrapper.fromJson(wrapper.toJson())
    let deser = PortWrapper.deserialize(model)
    printPortWrapper(deser)
    println(TypeInfo.of(deser.enabled))

    let model2 = wrapper.serialize()
    let deser2 = PortWrapper.deserialize(model2)
    printPortWrapper(deser2)
    println(TypeInfo.of(deser2.enabled))
}

func testDataCenter() {
    let dCenter = DefaultDataCenterInfo()
    dCenter.name = "MyOwn"

    let json = dCenter.toJson().toString()
    println(json)

    let model = DefaultDataCenterInfo.fromJson(dCenter.toJson())
    let deser = DefaultDataCenterInfo.deserialize(model)
    printDataCenter(deser)
    println(TypeInfo.of(deser.clazz))

    let model2 = dCenter.serialize()
    let deser2 = DefaultDataCenterInfo.deserialize(model2)
    printDataCenter(deser2)
    println(TypeInfo.of(deser2.clazz))
}

func testLeaseInfo() {
    let leaseInfo = LeaseInfo()
    leaseInfo.registrationTimestamp = DateTime.now().toUnixTimeStamp().toMilliseconds()
    leaseInfo.lastRenewalTimestamp = DateTime.now().toUnixTimeStamp().toMilliseconds()
    leaseInfo.serviceUpTimestamp = DateTime.now().toUnixTimeStamp().toMilliseconds()

    let json = leaseInfo.toJson().toString()
    println(json)

    let model = LeaseInfo.fromJson(leaseInfo.toJson())
    let deser = LeaseInfo.deserialize(model)
    printLeaseInfo(deser)

    let model2 = leaseInfo.serialize()
    let deser2 = LeaseInfo.deserialize(model2)
    printLeaseInfo(deser)
}

func testInstanceInfo() {
    let instanceInfo = getInstanceInfo(7111)
    let json = instanceInfo.toJson().toString()
    println(json)

    let model = InstanceInfo.fromJson(instanceInfo.toJson())
    let deser = InstanceInfo.deserialize(model)
    printInstanceInfo(deser)

    let model2 = instanceInfo.serialize()
    let deser2 = InstanceInfo.deserialize(model2)
    printInstanceInfo(deser2)
}

func testApplication() {
    let application = getApplication()
    let json = application.toJson().toString()
    println(json)

    let model = Application.fromJson(application.toJson())
    let deser = Application.deserialize(model)
    printApplication(deser)

    let model2 = application.serialize()
    let deser2 = Application.deserialize(model2)
    printApplication(deser2)
}

func testApplications() {
    let applications = getApplications()
    let json = applications.toJson().toString()
    println(json)

    let model = Applications.fromJson(applications.toJson())
    let deser = Applications.deserialize(model)
    printApplications(deser)

    let model2 = applications.serialize()
    let deser2 = Applications.deserialize(model2)
    printApplications(deser2)
}

func printPortWrapper(wrapper: PortWrapper, prefix!: String = "") {
    println("${prefix}PortWrapper.port: ${wrapper.port}")
    println("${prefix}PortWrapper.enabled: ${wrapper.enabled}")
}

func printDataCenter(dCenter: DefaultDataCenterInfo, prefix!: String = "") {
    println("${prefix}DataCenterInfo.name: ${dCenter.name}")
    println("${prefix}DataCenterInfo.clazz: ${dCenter.clazz}")
}

func printLeaseInfo(leaseInfo: LeaseInfo, prefix!: String = "") {
    println("${prefix}LeaseInfo.renewalIntervalInSecs: ${leaseInfo.renewalIntervalInSecs}")
    println("${prefix}LeaseInfo.durationInSecs: ${leaseInfo.durationInSecs}")
    println("${prefix}LeaseInfo.registrationTimestamp: ${leaseInfo.registrationTimestamp}")
    println("${prefix}LeaseInfo.lastRenewalTimestamp: ${leaseInfo.lastRenewalTimestamp}")
    println("${prefix}LeaseInfo.evictionTimestamp: ${leaseInfo.evictionTimestamp}")
    println("${prefix}LeaseInfo.serviceUpTimestamp: ${leaseInfo.serviceUpTimestamp}")
}

func printInstanceInfo(instanceInfo: InstanceInfo, prefix!: String = "") {
    // instanceInfo.metadata = HashMap<String, String>.deserialize(dms.get("metadata"))
    println("${prefix}InstanceInfo.instanceId: ${instanceInfo.instanceId}")
    println("${prefix}InstanceInfo.hostName: ${instanceInfo.hostName}")
    println("${prefix}InstanceInfo.app: ${instanceInfo.app}")
    println("${prefix}InstanceInfo.ipAddr: ${instanceInfo.ipAddr}")
    println("${prefix}InstanceInfo.status: ${instanceInfo.status}")
    println("${prefix}InstanceInfo.overriddenStatus: ${instanceInfo.overriddenStatus}")
    printPortWrapper(instanceInfo.port, prefix: "${prefix}InstanceInfo.")
    if (let Some(securePort) <- instanceInfo.securePort) {
        printPortWrapper(securePort, prefix: "${prefix}InstanceInfo.")
    }
    println("${prefix}InstanceInfo.countryId: ${instanceInfo.countryId}")
    if (let Some(dataCenterInfo) <- (instanceInfo.dataCenterInfo as DefaultDataCenterInfo)) {
        printDataCenter(dataCenterInfo, prefix: "${prefix}InstanceInfo.")
    }
    if (let Some(leaseInfo) <- instanceInfo.leaseInfo) {
        printLeaseInfo(leaseInfo, prefix: "${prefix}InstanceInfo.")
    }
    println("${prefix}InstanceInfo.homePageUrl: ${instanceInfo.homePageUrl}")
    println("${prefix}InstanceInfo.statusPageUrl: ${instanceInfo.statusPageUrl}")
    println("${prefix}InstanceInfo.healthCheckUrl: ${instanceInfo.healthCheckUrl}")
    println("${prefix}InstanceInfo.vipAddress: ${instanceInfo.vipAddress}")
    println("${prefix}InstanceInfo.secureVipAddress: ${instanceInfo.secureVipAddress}")
    println("${prefix}InstanceInfo.isCoordinatingDiscoveryServer: ${instanceInfo.isCoordinatingDiscoveryServer}")
    println("${prefix}InstanceInfo.lastUpdatedTimestamp: ${instanceInfo.lastUpdatedTimestamp}")
    println("${prefix}InstanceInfo.lastDirtyTimestamp: ${instanceInfo.lastDirtyTimestamp}")
    println("${prefix}InstanceInfo.actionType: ${instanceInfo.actionType}")
}

func printApplication(application: Application, prefix!: String = "") {
    println("${prefix}Application.name: ${application.name}")
    for (instance in application.instances) {
        let name = instance.instanceId
        printInstanceInfo(instance, prefix: "${prefix}Application.Ins[${name}].")
    }
}

func printApplications(applications: Applications, prefix!: String = "") {
    println("${prefix}applications.versionDelta: ${applications.versionDelta}")
    println("${prefix}Applications.appsHashCode: ${applications.appsHashCode}")
    for (application in applications.applications) {
        let name = application.name
        printApplication(application, prefix: "${prefix}Applications.App[${name}].")
    }
}

func getDataCenterInfo() {
    let dataCenterInfo = DefaultDataCenterInfo()
    dataCenterInfo.clazz = "com.netflix.appinfo.InstanceInfo$DefaultDataCenterInfo"
    dataCenterInfo.name = "MyOwn"
    return dataCenterInfo
}

func getLeaseInfo() {
    let leaseInfo = LeaseInfo()
    leaseInfo.registrationTimestamp = DateTime.now().toUnixTimeStamp().toMilliseconds()
    leaseInfo.lastRenewalTimestamp = DateTime.now().toUnixTimeStamp().toMilliseconds()
    leaseInfo.serviceUpTimestamp = DateTime.now().toUnixTimeStamp().toMilliseconds()
    return leaseInfo
}

func getInstanceInfo(port: Int64) {
    let instanceInfo = InstanceInfo()
    instanceInfo.instanceId = "localhost:HelloServer:${port}"
    instanceInfo.hostName = "localhost"
    instanceInfo.app = "HELLOSERVER"
    instanceInfo.ipAddr = "127.0.0.1"
    instanceInfo.status = "UP"
    instanceInfo.overriddenStatus = "UNKNOWN"
    let portW = PortWrapper()
    portW.port = port
    portW.enabled = "true"
    instanceInfo.port = portW
    let securePort = PortWrapper()
    securePort.port = 443
    securePort.enabled = "false"
    instanceInfo.securePort = securePort
    instanceInfo.countryId = 1
    instanceInfo.dataCenterInfo = getDataCenterInfo()
    instanceInfo.leaseInfo = getLeaseInfo()

    let metadata = HashMap<String, String>()
    metadata.add("instanceId", "HelloServer:${port}")
    metadata.add("management.port", "${port}")
    instanceInfo.metadata = metadata

    instanceInfo.homePageUrl = "http://localhost:${port}/"
    instanceInfo.statusPageUrl = "http://localhost:${port}/actuator/info"
    instanceInfo.healthCheckUrl = "http://localhost:${port}/actuator/health"
    instanceInfo.vipAddress = "HelloServer"
    instanceInfo.secureVipAddress = "HelloServer"
    instanceInfo.isCoordinatingDiscoveryServer = false
    instanceInfo.lastUpdatedTimestamp = DateTime.now().toUnixTimeStamp().toMilliseconds()
    instanceInfo.lastDirtyTimestamp = DateTime.now().toUnixTimeStamp().toMilliseconds()
    instanceInfo.actionType = "ADDED"
    return instanceInfo
}

func getApplication() {
    let application = Application()
    application.name = "MyAppGroup"
    let instance = getInstanceInfo(7111)
    application.instances.add(instance)
    let instance2 = getInstanceInfo(7112)
    application.instances.add(instance2)
    return application
}

func getApplications() {
    let applications = Applications()
    applications.versionDelta = 1
    applications.appsHashCode = "UP_3_"
    let app1 = getApplication()
    applications.applications.add(app1)
    return applications
}
