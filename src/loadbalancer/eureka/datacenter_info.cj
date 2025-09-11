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
 * DataCenterInfo
 */
public interface DataCenterInfo <: ToJson {
    mut prop name: String
    mut prop clazz:String
}

/**
 * Eureka注册中心，DataCenter序列化和反序列化用配置Bean
 * 
 * @author yangfuping
 */
public class DefaultDataCenterInfo <: DataCenterInfo & Serializable<DefaultDataCenterInfo> {
    public static let DEFAULT_CLASSNAME = "com.netflix.appinfo.InstanceInfo$DefaultDataCenterInfo"
    private var _name: String = "MyOwn"

    private var _clazz: String = DEFAULT_CLASSNAME

    public mut prop name: String {
        get() {
            return _name
        }
        set(v) {
            this._name = v
        }
    }

    public mut prop clazz: String {
        get() {
            return _clazz
        }
        set(v) {
            this._clazz = v
        }
    }

    public static func fromJson(jv: JsonValue): DataModel {
        let dataModel = DataModelStruct()
        let jsonObj = jv.asObject()
        if (let Some(jsonVal) <- jsonObj.get("@class")) {
            dataModel.add(field<String>("clazz", jsonVal.asString().toString()))
        }

        if (let Some(jsonVal) <- jsonObj.get("name")) {
            dataModel.add(field<String>("name", jsonVal.asString().toString()))
        }
        return dataModel
    }

    public func toJson(): JsonValue {
        let json = JsonObject()
        json.put("@class", JsonString(clazz))
        json.put("name", JsonString(name))
        return json
    }

    public func serialize(): DataModel {
        return DataModelStruct().add(field<String>("name", name)).add(field<String>("clazz", clazz))
    }

    public static func deserialize(dm: DataModel): DefaultDataCenterInfo {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("This data is not DataModelStruct")
        }

        var dCenter = DefaultDataCenterInfo()
        if (let Some(field) <- (dms.get("name") as DataModelString)) {
            dCenter.name = String.deserialize(dms.get("name"))
        }
        if (let Some(field) <- (dms.get("clazz") as DataModelString)) {
            dCenter.clazz = String.deserialize(dms.get("clazz"))
        }
        return dCenter
    }
}

public class AmazonDataCenterInfo <: DataCenterInfo & Serializable<AmazonDataCenterInfo> {
    public static let DEFAULT_CLASSNAME = "com.netflix.appinfo.AmazonInfo"
    private var _name: String = "Amazon"

    private var _clazz: String = DEFAULT_CLASSNAME

    private var _metadata = HashMap<String, String>()

    public mut prop name: String {
        get() {
            return _name
        }
        set(v) {
            this._name = v
        }
    }

    public mut prop clazz: String {
        get() {
            return _clazz
        }
        set(v) {
            this._clazz = v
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

    public static func fromJson(jv: JsonValue): DataModel {
        let dataModel = DataModelStruct()
        let jsonObj = jv.asObject()
        if (let Some(jsonVal) <- jsonObj.get("@class")) {
            dataModel.add(field<String>("clazz", jsonVal.asString().toString()))
        }

        if (let Some(jsonVal) <- jsonObj.get("name")) {
            dataModel.add(field<String>("name", jsonVal.asString().toString()))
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
        json.put("@class", JsonString(clazz))
        json.put("name", JsonString(name))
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
        dms.add(field<String>("name", name))
        dms.add(field<String>("clazz", clazz))
        dms.add(field<HashMap<String, String>>("metadata", metadata))
    }

    public static func deserialize(dm: DataModel): AmazonDataCenterInfo {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("This data is not DataModelStruct")
        }

        var dCenter = AmazonDataCenterInfo()
        if (let Some(field) <- (dms.get("name") as DataModelString)) {
            dCenter.name = String.deserialize(dms.get("name"))
        }
        if (let Some(field) <- (dms.get("clazz") as DataModelString)) {
            dCenter.clazz = String.deserialize(dms.get("clazz"))
        }
        if (let Some(field) <- (dms.get("metadata") as DataModelStruct)) {
            dCenter.metadata = HashMap<String, String>.deserialize(field)
        }
        return dCenter
    }
}
