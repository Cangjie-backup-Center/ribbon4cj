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

internal import std.convert.*

/**
 * Eureka注册中心，PortWrapper序列化和反序列化用配置Bean
 * 
 * @author yangfuping
 */
public class PortWrapper <: ToJson & Serializable<PortWrapper> {
    private var _port: Int64 = 0
    private var _enabled: String = "false"

    public init() {
    }

    public init(port: Int64, enabled: Bool) {
        this._port = port
        this._enabled = enabled.toString()
    }

    public mut prop port: Int64 {
        get() {
            return _port
        }
        set(v) {
            this._port = v
        }
    }

    public mut prop enabled: String {
        get() {
            return _enabled
        }
        set(v) {
            this._enabled = v
        }
    }

    public static func fromJson(jv: JsonValue): DataModel {
        let dataModel = DataModelStruct()
        let jsonObj = jv.asObject()
        if (let Some(jsonVal) <- jsonObj.get("$")) {
            dataModel.add(
                field<Int64>(
                    "port",
                    jsonVal.asInt().getValue()
                )
            )
        }

        if (let Some(jsonVal) <- jsonObj.get("@enabled")) {
            if (let Some(jsonVal) <- (jsonVal as JsonString)) {
                dataModel.add(
                    field<String>(
                        "enabled",
                        jsonVal.asString().getValue()
                    )
                )
            }
        }

        return dataModel
    }

    public func toJson(): JsonValue {
        let json = JsonObject()
        json.put("$", JsonInt(port))
        json.put("@enabled", JsonString(enabled))

        return json
    }

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Int64>("port", port)).add(field<String>("enabled", enabled))
    }

    public static func deserialize(dm: DataModel): PortWrapper {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("This data is not DataModelStruct")
        }

        var portWrapper = PortWrapper()
        if (let Some(field) <- (dms.get("port") as DataModelInt)) {
            portWrapper.port = Int64.deserialize(field)
        }

        if (let Some(field) <- (dms.get("enabled") as DataModelString)) {
            portWrapper.enabled = String.deserialize(field)
        }
        return portWrapper
    }
}
