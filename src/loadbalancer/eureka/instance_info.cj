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
 * Eureka注册中心，Instance序列化和反序列化用配置Bean
 * 
 * @author yangfuping
 */
public class InstanceInfo <: ToJson & Serializable<InstanceInfo> {
    private var _instanceId: String = ""
    private var _app: String = ""
    private var _appGroupName: ?String = None
    private var _ipAddr: String = ""
    private var _sid: String = "na"
    private var _hostName: String = ""
    private var _status: String = ""
    private var _overriddenStatus: String = "UNKNOWN"
    private var _port: PortWrapper = PortWrapper(7001, true)
    private var _securePort: ?PortWrapper = None
    private var _countryId: Int64 = 1
    private var _dataCenterInfo: DataCenterInfo = DefaultDataCenterInfo()
    private var _leaseInfo: ?LeaseInfo = None
    private var _metadata = HashMap<String, String>()
    private var _homePageUrl: ?String = None
    private var _statusPageUrl: ?String = None
    private var _healthCheckUrl: ?String = None
    private var _secureHealthCheckUrl: ?String = None
    private var _vipAddress: ?String = None
    private var _secureVipAddress: ?String = None
    private var _isCoordinatingDiscoveryServer: Bool = false
    private var _lastUpdatedTimestamp: ?Int64 = 0
    private var _lastDirtyTimestamp: ?Int64 = 0
    private var _actionType: ?String = None
    private var _asgName: ?String = None

    public mut prop instanceId: String {
        get() {
            return _instanceId
        }
        set(v) {
            this._instanceId = v
        }
    }

    public mut prop app: String {
        get() {
            return _app
        }
        set(v) {
            this._app = v
        }
    }

    public mut prop appGroupName: ?String {
        get() {
            return _appGroupName
        }
        set(v) {
            this._appGroupName = v
        }
    }

    public mut prop sid: String {
        get() {
            return _sid
        }
        set(v) {
            this._sid = v
        }
    }

    public mut prop ipAddr: String {
        get() {
            return _ipAddr
        }
        set(v) {
            this._ipAddr = v
        }
    }

    public mut prop hostName: String {
        get() {
            return _hostName
        }
        set(v) {
            this._hostName = v
        }
    }

    public mut prop status: String {
        get() {
            return _status
        }
        set(v) {
            this._status = v
        }
    }

    public mut prop overriddenStatus: String {
        get() {
            return _overriddenStatus
        }
        set(v) {
            this._overriddenStatus = v
        }
    }

    public mut prop port: PortWrapper {
        get() {
            return _port
        }
        set(v) {
            this._port = v
        }
    }

    public mut prop securePort: ?PortWrapper {
        get() {
            return _securePort
        }
        set(v) {
            this._securePort = v
        }
    }

    public mut prop countryId: Int64 {
        get() {
            return _countryId
        }
        set(v) {
            this._countryId = v
        }
    }

    public mut prop dataCenterInfo: DataCenterInfo {
        get() {
            return _dataCenterInfo
        }
        set(v) {
            this._dataCenterInfo = v
        }
    }

    public mut prop leaseInfo: ?LeaseInfo {
        get() {
            return _leaseInfo
        }
        set(v) {
            this._leaseInfo = v
        }
    }

    public mut prop metadata: HashMap<String, String> {
        get() {
            return _metadata
        }
        set(v) {
            this._metadata = v
        }
    }

    public mut prop homePageUrl: ?String {
        get() {
            return _homePageUrl
        }
        set(v) {
            this._homePageUrl = v
        }
    }

    public mut prop statusPageUrl: ?String {
        get() {
            return _statusPageUrl
        }
        set(v) {
            this._statusPageUrl = v
        }
    }

    public mut prop healthCheckUrl: ?String {
        get() {
            return _healthCheckUrl
        }
        set(v) {
            this._healthCheckUrl = v
        }
    }

    public mut prop secureHealthCheckUrl: ?String {
        get() {
            return _secureHealthCheckUrl
        }
        set(v) {
            this._secureHealthCheckUrl = v
        }
    }

    public mut prop vipAddress: ?String {
        get() {
            return _vipAddress
        }
        set(v) {
            this._vipAddress = v
        }
    }

    public mut prop secureVipAddress: ?String {
        get() {
            return _secureVipAddress
        }
        set(v) {
            this._secureVipAddress = v
        }
    }

    public mut prop isCoordinatingDiscoveryServer: Bool {
        get() {
            return _isCoordinatingDiscoveryServer
        }
        set(v) {
            this._isCoordinatingDiscoveryServer = v
        }
    }

    public mut prop lastUpdatedTimestamp: ?Int64 {
        get() {
            return _lastUpdatedTimestamp
        }
        set(v) {
            this._lastUpdatedTimestamp = v
        }
    }

    public mut prop lastDirtyTimestamp: ?Int64 {
        get() {
            return _lastDirtyTimestamp
        }
        set(v) {
            this._lastDirtyTimestamp = v
        }
    }

    public mut prop actionType: ?String {
        get() {
            return _actionType
        }
        set(v) {
            this._actionType = v
        }
    }

    public mut prop asgName: ?String {
        get() {
            return _asgName
        }
        set(v) {
            this._asgName = v
        }
    }

    public static func fromJson(jv: JsonValue): DataModel {
        let jsonObj = jv.asObject()
        let dataModel = DataModelStruct()

        if (let Some(jsonVal) <- jsonObj.get("instanceId")) {
            dataModel.add(field<String>("instanceId", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("app")) {
            dataModel.add(field<String>("app", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("appGroupName")) {
            dataModel.add(field<String>("appGroupName", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("ipAddr")) {
            dataModel.add(field<String>("ipAddr", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("sid")) {
            dataModel.add(field<String>("sid", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("homePageUrl")) {
            dataModel.add(field<String>("homePageUrl", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("statusPageUrl")) {
            dataModel.add(field<String>("statusPageUrl", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("healthCheckUrl")) {
            dataModel.add(field<String>("healthCheckUrl", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("secureHealthCheckUrl")) {
            dataModel.add(field<String>("secureHealthCheckUrl", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("vipAddress")) {
            dataModel.add(field<String>("vipAddress", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("secureVipAddress")) {
            dataModel.add(field<String>("secureVipAddress", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("countryId")) {
            dataModel.add(field<Int64>("countryId", jsonVal.asInt().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("dataCenterInfo")) {
            if (let Some(className) <- jsonVal.asObject().get("@class")) {
                match (className.asString().getValue()) {
                    case "com.netflix.appinfo.InstanceInfo$DefaultDataCenterInfo" =>
                        let dataCenterInfoDms = DefaultDataCenterInfo.fromJson(jsonVal)
                        let dataCenterInfoDeser = DefaultDataCenterInfo.deserialize(dataCenterInfoDms)
                        dataModel.add(field<DefaultDataCenterInfo>("defaultDataCenterInfo", dataCenterInfoDeser))
                    case "com.netflix.appinfo.AmazonInfo" =>
                        let dataCenterInfoDms = AmazonDataCenterInfo.fromJson(jsonVal)
                        let dataCenterInfoDeser = AmazonDataCenterInfo.deserialize(dataCenterInfoDms)
                        dataModel.add(field<AmazonDataCenterInfo>("amazonDataCenterInfo", dataCenterInfoDeser))
                    case _ => {=>}
                }
            }
        }
        if (let Some(jsonVal) <- jsonObj.get("hostName")) {
            dataModel.add(field<String>("hostName", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("status")) {
            dataModel.add(field<String>("status", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("overriddenStatus")) {
            dataModel.add(field<String>("overriddenStatus", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("leaseInfo")) {
            let leaseInfoDms = LeaseInfo.fromJson(jsonVal)
            let leaseInfoDeser = LeaseInfo.deserialize(leaseInfoDms)
            dataModel.add(field<LeaseInfo>("leaseInfo", leaseInfoDeser))
        }
        if (let Some(jsonVal) <- jsonObj.get("isCoordinatingDiscoveryServer")) {
            if (let Some(jsonVal) <- (jsonVal as JsonString)) {
                dataModel.add(field<Bool>("isCoordinatingDiscoveryServer", Bool.parse(jsonVal.asString().getValue())))
            } else if (let Some(jsonVal) <- (jsonVal as JsonBool)) {
                dataModel.add(field<Bool>("isCoordinatingDiscoveryServer", jsonVal.asBool().getValue()))
            }
        }
        if (let Some(jsonVal) <- jsonObj.get("lastUpdatedTimestamp")) {
            if (let Some(jsonVal) <- (jsonVal as JsonString)) {
                dataModel.add(field<Int64>("lastUpdatedTimestamp", Int64.parse(jsonVal.asString().getValue())))
            } else if (let Some(jsonVal) <- (jsonVal as JsonInt)) {
                dataModel.add(field<Int64>("lastUpdatedTimestamp", jsonVal.asInt().getValue()))
            }
        }
        if (let Some(jsonVal) <- jsonObj.get("lastDirtyTimestamp")) {
            if (let Some(jsonVal) <- (jsonVal as JsonString)) {
                dataModel.add(field<Int64>("lastDirtyTimestamp", Int64.parse(jsonVal.asString().getValue())))
            } else if (let Some(jsonVal) <- (jsonVal as JsonInt)) {
                dataModel.add(field<Int64>("lastDirtyTimestamp", jsonVal.asInt().getValue()))
            }
        }
        if (let Some(jsonVal) <- jsonObj.get("actionType")) {
            dataModel.add(field<String>("actionType", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("asgName")) {
            dataModel.add(field<String>("asgName", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("port")) {
            let portDms = PortWrapper.fromJson(jsonVal)
            let portDeser = PortWrapper.deserialize(portDms)
            dataModel.add(field<PortWrapper>("port", portDeser))
        }
        if (let Some(jsonVal) <- jsonObj.get("securePort")) {
            let securePortDms = PortWrapper.fromJson(jsonVal)
            let securePortDeser = PortWrapper.deserialize(securePortDms)
            dataModel.add(field<PortWrapper>("securePort", securePortDeser))
        }
        if (let Some(jsonVal) <- jsonObj.get("metadata")) {
            let metadataMap = HashMap<String, String>()
            let metadataFields = jsonVal.asObject().getFields()
            for ((k, v) in metadataFields) {
                metadataMap.add(k, v.asString().getValue())
            }
            dataModel.add(field<HashMap<String, String>>("metadata", metadataMap))
        }

        return dataModel
    }

    public func toJson(): JsonValue {
        let json = JsonObject()
        json.put("instanceId", JsonString(instanceId))
        json.put("app", JsonString(app))
        if (let Some(appGroupName) <- appGroupName) {
            json.put("appGroupName", JsonString(appGroupName))
        }
        json.put("ipAddr", JsonString(ipAddr))
        json.put("sid", JsonString(sid))
        if (let Some(homePageUrl) <- homePageUrl) {
            json.put("homePageUrl", JsonString(homePageUrl))
        }
        if (let Some(statusPageUrl) <- statusPageUrl) {
            json.put("statusPageUrl", JsonString(statusPageUrl))
        }
        if (let Some(healthCheckUrl) <- healthCheckUrl) {
            json.put("healthCheckUrl", JsonString(healthCheckUrl))
        }
        if (let Some(secureHealthCheckUrl) <- secureHealthCheckUrl) {
            json.put("secureHealthCheckUrl", JsonString(secureHealthCheckUrl))
        }
        if (let Some(vipAddress) <- vipAddress) {
            json.put("vipAddress", JsonString(vipAddress))
        }
        if (let Some(secureVipAddress) <- secureVipAddress) {
            json.put("secureVipAddress", JsonString(secureVipAddress))
        }
        json.put("countryId", JsonInt(countryId))
        json.put("dataCenterInfo", dataCenterInfo.toJson())
        json.put("hostName", JsonString(hostName))
        json.put("status", JsonString(status))
        json.put("overriddenStatus", JsonString(overriddenStatus))
        if (let Some(leaseInfo) <- leaseInfo) {
            json.put("leaseInfo", leaseInfo.toJson())
        }
        json.put("isCoordinatingDiscoveryServer", JsonBool(isCoordinatingDiscoveryServer))
        if (let Some(lastUpdatedTimestamp) <- lastUpdatedTimestamp) {
            json.put("lastUpdatedTimestamp", JsonInt(lastUpdatedTimestamp))
        }
        if (let Some(lastDirtyTimestamp) <- lastDirtyTimestamp) {
            json.put("lastDirtyTimestamp", JsonInt(lastDirtyTimestamp))
        }
        if (let Some(actionType) <- actionType) {
            json.put("actionType", JsonString(actionType))
        }
        if (let Some(asgName) <- asgName) {
            json.put("asgName", JsonString(asgName))
        }
        json.put("port", port.toJson())
        if (let Some(securePort) <- securePort) {
            json.put("securePort", securePort.toJson())
        }
        if (metadata.isEmpty()) {
            json.put("metadata", JsonObject())
        } else {
            let jsonMap = HashMap<String, JsonValue>()
            for ((k, v) in metadata) {
                jsonMap.add(k, JsonString(v))
            }
            json.put("metadata", JsonObject(jsonMap))
        }

        return json
    }

    public func serialize(): DataModel {
        let dms = DataModelStruct()
        dms.add(field<String>("instanceId", instanceId))
        dms.add(field<String>("app", app))
        if (let Some(appGroupName) <- appGroupName) {
            dms.add(field<String>("appGroupName", appGroupName))
        }
        dms.add(field<String>("ipAddr", ipAddr))
        dms.add(field<String>("sid", sid))
        if (let Some(homePageUrl) <- homePageUrl) {
            dms.add(field<String>("homePageUrl", homePageUrl))
        }
        if (let Some(statusPageUrl) <- statusPageUrl) {
            dms.add(field<String>("statusPageUrl", statusPageUrl))
        }
        if (let Some(healthCheckUrl) <- healthCheckUrl) {
            dms.add(field<String>("healthCheckUrl", healthCheckUrl))
        }
        if (let Some(secureHealthCheckUrl) <- secureHealthCheckUrl) {
            dms.add(field<String>("secureHealthCheckUrl", secureHealthCheckUrl))
        }
        if (let Some(vipAddress) <- vipAddress) {
            dms.add(field<String>("vipAddress", vipAddress))
        }
        if (let Some(secureVipAddress) <- secureVipAddress) {
            dms.add(field<String>("secureVipAddress", secureVipAddress))
        }
        dms.add(field<Int64>("countryId", countryId))
        if (let Some(dataCenterInfo) <- (dataCenterInfo as DefaultDataCenterInfo)) {
            dms.add(field<DefaultDataCenterInfo>("defaultDataCenterInfo", dataCenterInfo))
        } else if (let Some(dataCenterInfo) <- (dataCenterInfo as AmazonDataCenterInfo)) {
            dms.add(field<AmazonDataCenterInfo>("amazonDataCenterInfo", dataCenterInfo))
        }
        dms.add(field<String>("hostName", hostName))
        dms.add(field<String>("status", status))
        dms.add(field<String>("overriddenStatus", overriddenStatus))
        if (let Some(leaseInfo) <- leaseInfo) {
            dms.add(field<LeaseInfo>("leaseInfo", leaseInfo))
        }
        dms.add(field<Bool>("isCoordinatingDiscoveryServer", isCoordinatingDiscoveryServer))
        if (let Some(lastUpdatedTimestamp) <- lastUpdatedTimestamp) {
            dms.add(field<Int64>("lastUpdatedTimestamp", lastUpdatedTimestamp))
        }
        if (let Some(lastDirtyTimestamp) <- lastDirtyTimestamp) {
            dms.add(field<Int64>("lastDirtyTimestamp", lastDirtyTimestamp))
        }
        if (let Some(actionType) <- actionType) {
            dms.add(field<String>("actionType", actionType))
        }
        if (let Some(asgName) <- asgName) {
            dms.add(field<String>("asgName", asgName))
        }
        dms.add(field<PortWrapper>("port", port))
        if (let Some(securePort) <- securePort) {
            dms.add(field<PortWrapper>("securePort", securePort))
        }
        dms.add(field<HashMap<String, String>>("metadata", metadata))
        return dms
    }

    public static func deserialize(dm: DataModel): InstanceInfo {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("This data is not DataModelStruct")
        }

        var instanceInfo = InstanceInfo()
        if (let Some(field) <- (dms.get("instanceId") as DataModelString)) {
            instanceInfo.instanceId = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("app") as DataModelString)) {
            instanceInfo.app = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("appGroupName") as DataModelString)) {
            instanceInfo.appGroupName = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("ipAddr") as DataModelString)) {
            instanceInfo.ipAddr = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("sid") as DataModelString)) {
            instanceInfo.sid = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("homePageUrl") as DataModelString)) {
            instanceInfo.homePageUrl = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("statusPageUrl") as DataModelString)) {
            instanceInfo.statusPageUrl = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("healthCheckUrl") as DataModelString)) {
            instanceInfo.healthCheckUrl = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("secureHealthCheckUrl") as DataModelString)) {
            instanceInfo.secureHealthCheckUrl = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("vipAddress") as DataModelString)) {
            instanceInfo.vipAddress = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("secureVipAddress") as DataModelString)) {
            instanceInfo.secureVipAddress = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("countryId") as DataModelInt)) {
            instanceInfo.countryId = Int64.deserialize(field)
        }
        if (let Some(field) <- (dms.get("defaultDataCenterInfo") as DataModelStruct)) {
            instanceInfo.dataCenterInfo = DefaultDataCenterInfo.deserialize(field)
        } else if (let Some(field) <- (dms.get("amazonDataCenterInfo") as DataModelStruct)) {
            instanceInfo.dataCenterInfo = AmazonDataCenterInfo.deserialize(field)
        }
        if (let Some(field) <- (dms.get("hostName") as DataModelString)) {
            instanceInfo.hostName = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("status") as DataModelString)) {
            instanceInfo.status = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("overriddenStatus") as DataModelString)) {
            instanceInfo.overriddenStatus = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("leaseInfo") as DataModelStruct)) {
            instanceInfo.leaseInfo = LeaseInfo.deserialize(field)
        }
        if (let Some(field) <- (dms.get("isCoordinatingDiscoveryServer") as DataModelBool)) {
            instanceInfo.isCoordinatingDiscoveryServer = Bool.deserialize(field)
        }
        if (let Some(field) <- (dms.get("lastUpdatedTimestamp") as DataModelInt)) {
            instanceInfo.lastUpdatedTimestamp = Int64.deserialize(field)
        }
        if (let Some(field) <- (dms.get("lastDirtyTimestamp") as DataModelInt)) {
            instanceInfo.lastDirtyTimestamp = Int64.deserialize(field)
        }
        if (let Some(field) <- (dms.get("actionType") as DataModelString)) {
            instanceInfo.actionType = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("asgName") as DataModelString)) {
            instanceInfo.asgName = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("port") as DataModelStruct)) {
            instanceInfo.port = PortWrapper.deserialize(field)
        }
        if (let Some(field) <- (dms.get("securePort") as DataModelStruct)) {
            instanceInfo.securePort = PortWrapper.deserialize(field)
        }
        if (let Some(field) <- (dms.get("metadata") as DataModelStruct)) {
            instanceInfo.metadata = HashMap<String, String>.deserialize(field)
        }

        return instanceInfo
    }

    public static func getZone(info: InstanceInfo): String {
        let dCenter = info.dataCenterInfo
        if (dCenter.clazz == DefaultDataCenterInfo.DEFAULT_CLASSNAME) {
            if (let Some(dCentInfo) <- (dCenter as DefaultDataCenterInfo)) {
                return dCentInfo.name
            }
        }

        return "default"
    }
}
