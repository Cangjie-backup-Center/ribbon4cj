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
 * Eureka注册中心，Lease序列化和反序列化用配置Bean
 * 
 * @author yangfuping
 */
public class LeaseInfo <: ToJson & Serializable<LeaseInfo> {
    private var _renewalIntervalInSecs: Int64 = 30
    private var _durationInSecs: Int64 = 90
    private var _registrationTimestamp: Int64 = 0
    private var _lastRenewalTimestamp: Int64 = 0
    private var _evictionTimestamp: Int64 = 0
    private var _serviceUpTimestamp: Int64 = 0

    public mut prop renewalIntervalInSecs: Int64 {
        get() {
            return _renewalIntervalInSecs
        }
        set(v) {
            this._renewalIntervalInSecs = v
        }
    }

    public mut prop durationInSecs: Int64 {
        get() {
            return _durationInSecs
        }
        set(v) {
            this._durationInSecs = v
        }
    }

    public mut prop registrationTimestamp: Int64 {
        get() {
            return _registrationTimestamp
        }
        set(v) {
            this._registrationTimestamp = v
        }
    }

    public mut prop lastRenewalTimestamp: Int64 {
        get() {
            return _lastRenewalTimestamp
        }
        set(v) {
            this._lastRenewalTimestamp = v
        }
    }

    public mut prop evictionTimestamp: Int64 {
        get() {
            return _evictionTimestamp
        }
        set(v) {
            this._evictionTimestamp = v
        }
    }

    public mut prop serviceUpTimestamp: Int64 {
        get() {
            return _serviceUpTimestamp
        }
        set(v) {
            this._serviceUpTimestamp = v
        }
    }

    public static func fromJson(jv: JsonValue): DataModel {
        let dataModel = DataModelStruct()
        let jsonObj = jv.asObject()
        if (let Some(jsonVal) <- jsonObj.get("renewalIntervalInSecs")) {
            dataModel.add(
                field<Int64>(
                    "renewalIntervalInSecs",
                    jsonVal.asInt().getValue()
                )
            )
        }

        if (let Some(jsonVal) <- jsonObj.get("durationInSecs")) {
            dataModel.add(
                field<Int64>(
                    "durationInSecs",
                    jsonVal.asInt().getValue()
                )
            )
        }

        if (let Some(jsonVal) <- jsonObj.get("registrationTimestamp")) {
            dataModel.add(
                field<Int64>(
                    "registrationTimestamp",
                    jsonVal.asInt().getValue()
                )
            )
        }

        if (let Some(jsonVal) <- jsonObj.get("lastRenewalTimestamp")) {
            dataModel.add(
                field<Int64>(
                    "lastRenewalTimestamp",
                    jsonVal.asInt().getValue()
                )
            )
        }

        if (let Some(jsonVal) <- jsonObj.get("evictionTimestamp")) {
            dataModel.add(
                field<Int64>(
                    "evictionTimestamp",
                    jsonVal.asInt().getValue()
                )
            )
        }

        if (let Some(jsonVal) <- jsonObj.get("serviceUpTimestamp")) {
            dataModel.add(
                field<Int64>(
                    "serviceUpTimestamp",
                    jsonVal.asInt().getValue()
                )
            )
        }

        return dataModel
    }

    public func toJson(): JsonValue {
        let json = JsonObject()
        json.put("renewalIntervalInSecs", JsonInt(renewalIntervalInSecs))
        json.put("durationInSecs", JsonInt(durationInSecs))
        json.put("registrationTimestamp", JsonInt(registrationTimestamp))
        json.put("lastRenewalTimestamp", JsonInt(lastRenewalTimestamp))
        json.put("evictionTimestamp", JsonInt(evictionTimestamp))
        json.put("serviceUpTimestamp", JsonInt(serviceUpTimestamp))
        return json
    }

    public func serialize(): DataModel {
        let dms = DataModelStruct()
        dms.add(field<Int64>("renewalIntervalInSecs", renewalIntervalInSecs))
        dms.add(field<Int64>("durationInSecs", durationInSecs))
        dms.add(field<Int64>("registrationTimestamp", registrationTimestamp))
        dms.add(field<Int64>("lastRenewalTimestamp", lastRenewalTimestamp))
        dms.add(field<Int64>("evictionTimestamp", evictionTimestamp))
        dms.add(field<Int64>("serviceUpTimestamp", serviceUpTimestamp))
        return dms
    }

    public static func deserialize(dm: DataModel): LeaseInfo {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("This data is not DataModelStruct")
        }

        var leaseInfo = LeaseInfo()
        if (let Some(field) <- (dms.get("renewalIntervalInSecs") as DataModelInt)) {
            leaseInfo.renewalIntervalInSecs = Int64.deserialize(field)
        }
        if (let Some(field) <- (dms.get("durationInSecs") as DataModelInt)) {
            leaseInfo.durationInSecs = Int64.deserialize(field)
        }
        if (let Some(field) <- (dms.get("registrationTimestamp") as DataModelInt)) {
            leaseInfo.registrationTimestamp = Int64.deserialize(field)
        }
        if (let Some(field) <- (dms.get("lastRenewalTimestamp") as DataModelInt)) {
            leaseInfo.lastRenewalTimestamp = Int64.deserialize(field)
        }
        if (let Some(field) <- (dms.get("evictionTimestamp") as DataModelInt)) {
            leaseInfo.evictionTimestamp = Int64.deserialize(field)
        }
        if (let Some(field) <- (dms.get("serviceUpTimestamp") as DataModelInt)) {
            leaseInfo.serviceUpTimestamp = Int64.deserialize(field)
        }
        return leaseInfo
    }
}
