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
 * Eureka注册中心，Application序列化和反序列化用配置Bean
 * 
 * @author yangfuping
 */
public class Application <: ToJson & Serializable<Application> {
    private var _name: String = ""

    private var _instances: ArrayList<InstanceInfo> = ArrayList<InstanceInfo>()

    public mut prop name: String {
        get() {
            return this._name
        }
        set(v) {
            this._name = v
        }
    }

    public mut prop instances: ArrayList<InstanceInfo> {
        get() {
            return this._instances
        }
        set(v) {
            this._instances = v
        }
    }

    public static func fromJson(jv: JsonValue): DataModel {
        let dataModel = DataModelStruct()
        let jsonObj = jv.asObject()
        dataModel.add(
            field<String>(
                "name",
                jsonObj.get("name").getOrDefault({=> JsonString("")}).asString().getValue()
            )
        )

        let result = ArrayList<InstanceInfo>()
        let instanceArray = jsonObj.get("instance").getOrDefault({=> JsonArray()}).asArray().getItems()
        for (item in instanceArray) {
            let intanceModel = InstanceInfo.fromJson(item)
            let instance = InstanceInfo.deserialize(intanceModel)
            result.add(instance)
        }

        dataModel.add(field<ArrayList<InstanceInfo>>("instances", result))
        return dataModel
    }

    public func toJson(): JsonValue {
        let json = JsonObject()
        json.put("name", JsonString(name))
        let instanceJsonArr = JsonArray()
        for (item in instances) {
            let instanceJson = item.toJson()
            instanceJsonArr.add(instanceJson)
        }
        json.put("instance", instanceJsonArr)
        return json
    }

    public func serialize(): DataModel {
        let dms = DataModelStruct()
        dms.add(field<String>("name", name))
        dms.add(field<ArrayList<InstanceInfo>>("instances", instances))
        return dms
    }

    public static func deserialize(dm: DataModel): Application {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("This data is not DataModelStruct")
        }

        var app = Application()
        app.name = String.deserialize(dms.get("name"))
        app.instances = ArrayList<InstanceInfo>.deserialize(dms.get("instances"))
        return app
    }
}
