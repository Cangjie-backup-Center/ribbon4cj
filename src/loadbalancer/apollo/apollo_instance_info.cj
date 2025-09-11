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
 * Apollo服务端存储的实例信息
 * 
 * @author yangfuping
 */
public class ApolloInstanceInfo <: ToJson & Serializable<ApolloInstanceInfo> {
    private var _instanceId: String = ""
    private var _hostName: String = ""
    private var _ipAddr: String = ""
    private var _port: Int64 = -1
    private var _zone: String = ""
    private var _enabled: Bool = false

    public mut prop instanceId: String {
        get() {
            return _instanceId
        }
        set(v) {
            this._instanceId = v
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

    public mut prop ipAddr: String {
        get() {
            return _ipAddr
        }
        set(v) {
            this._ipAddr = v
        }
    }

    public mut prop port: Int64 {
        get() {
            return _port
        }
        set(v) {
            this._port = v
        }
    }

    public mut prop zone: String {
        get() {
            return _zone
        }
        set(v) {
            this._zone = v
        }
    }

    public mut prop enabled: Bool {
        get() {
            return _enabled
        }
        set(v) {
            this._enabled = v
        }
    }

    public static func fromJson(jv: JsonValue): DataModel {
        let jsonObj = jv.asObject()
        let dataModel = DataModelStruct()
        if (let Some(jsonVal) <- jsonObj.get("instanceId")) {
            dataModel.add(field<String>("instanceId", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("hostName")) {
            dataModel.add(field<String>("hostName", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("ipAddr")) {
            dataModel.add(field<String>("ipAddr", jsonVal.asString().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("port")) {
            dataModel.add(field<Int64>("port", jsonVal.asInt().getValue()))
        }
        if (let Some(jsonVal) <- jsonObj.get("enabled")) {
            dataModel.add(field<Bool>("enabled", jsonVal.asBool().getValue()))
        }
        return dataModel
    }

    public func toJson(): JsonValue {
        let json = JsonObject()
        json.put("instanceId", JsonString(instanceId))
        json.put("hostName", JsonString(hostName))
        json.put("ipAddr", JsonString(ipAddr))
        json.put("port", JsonInt(port))
        json.put("enabled", JsonBool(enabled))
        return json
    }

    public func serialize(): DataModel {
        let dms = DataModelStruct()
        dms.add(field<String>("instanceId", instanceId))
        dms.add(field<String>("hostName", hostName))
        dms.add(field<String>("ipAddr", ipAddr))
        dms.add(field<Int64>("port", port))
        dms.add(field<Bool>("enabled", enabled))
        return dms
    }

    public static func deserialize(dm: DataModel): ApolloInstanceInfo {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("This data is not DataModelStruct")
        }

        var instanceInfo = ApolloInstanceInfo()
        if (let Some(field) <- (dms.get("instanceId") as DataModelString)) {
            instanceInfo.instanceId = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("hostName") as DataModelString)) {
            instanceInfo.hostName = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("ipAddr") as DataModelString)) {
            instanceInfo.ipAddr = String.deserialize(field)
        }
        if (let Some(field) <- (dms.get("port") as DataModelInt)) {
            instanceInfo.port = Int64.deserialize(field)
        }
        if (let Some(field) <- (dms.get("enabled") as DataModelBool)) {
            instanceInfo.enabled = Bool.deserialize(field)
        }
        return instanceInfo
    }
}
