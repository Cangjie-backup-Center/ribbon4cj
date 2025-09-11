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
 * ApolloInstanceInfo列表
 * 
 * @author yangfuping
 */
public class ApolloInstanceInfoList <: ToJson & Serializable<ApolloInstanceInfoList> {
    private var _instances: ArrayList<ApolloInstanceInfo> = ArrayList<ApolloInstanceInfo>()

    public mut prop instances: ArrayList<ApolloInstanceInfo> {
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

        let result = ArrayList<ApolloInstanceInfo>()
        let instanceArray = jsonObj.get("instances").getOrDefault({=> JsonArray()}).asArray().getItems()
        for (item in instanceArray) {
            let intanceModel = ApolloInstanceInfo.fromJson(item)
            let instance = ApolloInstanceInfo.deserialize(intanceModel)
            result.add(instance)
        }

        dataModel.add(field<ArrayList<ApolloInstanceInfo>>("instances", result))
        return dataModel
    }

    public func toJson(): JsonValue {
        let json = JsonObject()
        let instanceJsonArr = JsonArray()
        for (item in instances) {
            let instanceJson = item.toJson()
            instanceJsonArr.add(instanceJson)
        }
        json.put("instances", instanceJsonArr)
        return json
    }

    public func serialize(): DataModel {
        let dms = DataModelStruct()
        dms.add(field<ArrayList<ApolloInstanceInfo>>("instances", instances))
        return dms
    }

    public static func deserialize(dm: DataModel): ApolloInstanceInfoList {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("This data is not DataModelStruct")
        }

        var app = ApolloInstanceInfoList()
        app.instances = ArrayList<ApolloInstanceInfo>.deserialize(dms.get("instances"))
        return app
    }
}
