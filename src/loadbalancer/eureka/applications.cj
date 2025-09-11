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
 * Eureka注册中心，Applications序列化和反序列化用配置Bean
 * 
 * @author yangfuping
 */
public class Applications <: ToJson & Serializable<Applications> {
    private var _versionDelta: Int64 = 0
    private var _appsHashCode = ""
    private var _applications: ArrayList<Application> = ArrayList<Application>()

    public mut prop versionDelta: Int64 {
        get() {
            return this._versionDelta
        }
        set(v) {
            this._versionDelta = v
        }
    }

    public mut prop appsHashCode: String {
        get() {
            return this._appsHashCode
        }
        set(v) {
            this._appsHashCode = v
        }
    }

    public mut prop applications: ArrayList<Application> {
        get() {
            return this._applications
        }
        set(v) {
            this._applications = v
        }
    }

    public static func fromJson(jv: JsonValue): DataModel {
        let dataModel = DataModelStruct()
        let jsonObj = jv.asObject()
        dataModel.add(
            field<Int64>(
                "versionDelta",
                Int64.parse(jsonObj.get("versions__delta").getOrDefault({=> JsonString("0")}).asString().getValue())
            )
        )

        dataModel.add(
            field<String>(
                "appsHashCode",
                jsonObj.get("apps__hashcode").getOrDefault({=> JsonString("")}).asString().getValue()
            )
        )

        let apps = ArrayList<Application>()
        let appArray = jsonObj.get("application").getOrDefault({=> JsonArray()}).asArray().getItems()
        for (item in appArray) {
            let appModel = Application.fromJson(item)
            let app = Application.deserialize(appModel)
            apps.add(app)
        }

        dataModel.add(field<ArrayList<Application>>("applications", apps))
        return dataModel
    }

    public func toJson(): JsonValue {
        let json = JsonObject()
        json.put("versions__delta", JsonString(versionDelta.toString()))
        json.put("apps__hashcode", JsonString(appsHashCode))
        let appsJsonArr = JsonArray()
        for (item in applications) {
            let appJson = item.toJson()
            appsJsonArr.add(appJson)
        }
        json.put("application", appsJsonArr)
        return json
    }

    public func serialize(): DataModel {
        let dms = DataModelStruct()
        dms.add(field<Int64>("versionDelta", versionDelta))
        dms.add(field<String>("appsHashCode", appsHashCode))
        dms.add(field<ArrayList<Application>>("applications", applications))
        return dms
    }

    public static func deserialize(dm: DataModel): Applications {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("This data is not DataModelStruct")
        }

        var app = Applications()
        app.versionDelta = Int64.deserialize(dms.get("versionDelta"))
        app.appsHashCode = String.deserialize(dms.get("appsHashCode"))
        app.applications = ArrayList<Application>.deserialize(dms.get("applications"))
        return app
    }
}
