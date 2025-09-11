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
 * Eureka客户端实现
 *
 * @author yangfuping
 */
public class EurekaClient {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")
    private var host: String = "localhost"

    private var port: Int64 = 8761

    private var serviceUrl = "/eureka/v2"

    private var secure = false

    private var _trace = false

    public init(host: String, port: Int64) {
        this.host = host
        this.port = port
    }

    public init(host: String, port: Int64, serviceUrl: String) {
        this.host = host
        this.port = port
        this.serviceUrl = serviceUrl
    }

    public mut prop trace: Bool {
        get() {
            return this._trace
        }
        set(v) {
            this._trace = v
        }
    }

    public func register(instance: InstanceInfo): Bool {
        let client = ClientBuilder().build()
        try {
            let reqBuilder = HttpRequestBuilder()

            reqBuilder.method("POST")
            reqBuilder.header("Content-Type", "application/json")
            reqBuilder.url(getBaseUrl() + "apps/${instance.app}")

            let registerRequest = JsonObject()
            registerRequest.put("instance", instance.toJson())
            reqBuilder.body(registerRequest.toString())

            if (trace) {
                logger.info("Register instance:" + registerRequest.toJsonString())
            }

            let httpRequest = reqBuilder.build()
            let response = client.send(httpRequest)
            let status = response.status
            if (status == HttpStatusCode.STATUS_NO_CONTENT) {
                return true
            }

            let reader = StringReader(response.body)
            let errContent = reader.readToEnd()
            throw EurekaException(
                "Failure to register instance ${instance.instanceId}, status: ${status}, message: ${errContent}")
        } finally {
            client.close()
        }
    }

    public func deregister(appId: String, instanceId: String): Bool {
        let client = ClientBuilder().build()
        try {
            let reqBuilder = HttpRequestBuilder()

            reqBuilder.method("DELETE")
            reqBuilder.url(getBaseUrl() + "apps/${appId}/${instanceId}")
            reqBuilder.body("")
            let httpRequest = reqBuilder.build()
            let response = client.send(httpRequest)

            let status = response.status
            if (status == HttpStatusCode.STATUS_OK) {
                return true
            }

            let reader = StringReader(response.body)
            let errContent = reader.readToEnd()
            throw EurekaException(
                "Failure to de-register instance ${instanceId}, status: ${status}, message: ${errContent}")
        } finally {
            client.close()
        }
    }

    public func hearbeat(appId: String, instanceId: String): Bool {
        let client = ClientBuilder().build()
        try {
            let reqBuilder = HttpRequestBuilder()

            reqBuilder.method("PUT")
            reqBuilder.url(getBaseUrl() + "apps/${appId}/${instanceId}")
            reqBuilder.body("")
            let httpRequest = reqBuilder.build()
            let response = client.send(httpRequest)

            let status = response.status
            if (status == HttpStatusCode.STATUS_OK) {
                return true
            }

            let reader = StringReader(response.body)
            let errContent = reader.readToEnd()
            throw EurekaException("Failure to send hearbeat request, status: ${status}, message: ${errContent}")
        } finally {
            client.close()
        }
    }

    public func getApplications(): Applications {
        let client = ClientBuilder().build()
        try {
            let reqBuilder = HttpRequestBuilder()

            reqBuilder.method("GET")
            reqBuilder.url(getBaseUrl() + "apps")
            reqBuilder.header("Accept", "application/json")
            reqBuilder.body("")
            let httpRequest = reqBuilder.build()
            let response = client.send(httpRequest)

            let status = response.status
            if (status == HttpStatusCode.STATUS_OK) {
                let reader = StringReader(response.body)
                let rawResponse = reader.readToEnd()
                if (trace) {
                    logger.info("Get all applications:" + rawResponse)
                }
                let jsonValue = JsonValue.fromStr(rawResponse)
                let model = Applications.fromJson(
                    jsonValue.asObject().get("applications").getOrDefault({=> JsonObject()}))
                let apps = Applications.deserialize(model)
                return apps
            }

            let reader = StringReader(response.body)
            let errContent = reader.readToEnd()
            throw EurekaException("Failure to get Applications from eureka, status: ${status}, message: ${errContent}")
        } finally {
            client.close()
        }
    }

    public func getApplication(appId: String): Application {
        let client = ClientBuilder().build()
        try {
            let reqBuilder = HttpRequestBuilder()

            reqBuilder.method("GET")
            reqBuilder.url(getBaseUrl() + "apps/${appId}")
            reqBuilder.header("Accept", "application/json")
            reqBuilder.body("")
            let httpRequest = reqBuilder.build()
            let response = client.send(httpRequest)

            let status = response.status
            if (status == HttpStatusCode.STATUS_OK) {
                let reader = StringReader(response.body)
                let rawResponse = reader.readToEnd()
                if (trace) {
                    logger.info("Get application ${appId}:" + rawResponse)
                }
                let jsonValue = JsonValue.fromStr(rawResponse)
                let model = Application.fromJson(
                    jsonValue.asObject().get("application").getOrDefault({=> JsonObject()}))
                let app = Application.deserialize(model)
                return app
            }

            let reader = StringReader(response.body)
            let errContent = reader.readToEnd()
            throw EurekaException(
                "Failure to query all instances in application ${appId} from eureka, status: ${status}, message: ${errContent}"
            )
        } finally {
            client.close()
        }
    }

    public func getInstance(appId: String, instanceId: String): InstanceInfo {
        let client = ClientBuilder().build()
        try {
            let reqBuilder = HttpRequestBuilder()

            reqBuilder.method("GET")
            reqBuilder.url(getBaseUrl() + "apps/${appId}/${instanceId}")
            reqBuilder.header("Accept", "application/json")
            reqBuilder.body("")
            let httpRequest = reqBuilder.build()
            let response = client.send(httpRequest)

            let status = response.status
            if (status == HttpStatusCode.STATUS_OK) {
                let reader = StringReader(response.body)
                let rawResponse = reader.readToEnd()
                if (trace) {
                    logger.info("Get instance ${appId}/${instanceId}:" + rawResponse)
                }
                let jsonValue = JsonValue.fromStr(rawResponse)
                let model = InstanceInfo.fromJson(jsonValue.asObject().get("instance").getOrDefault({=> JsonObject()}))
                let instance = InstanceInfo.deserialize(model)
                return instance
            }

            let reader = StringReader(response.body)
            let errContent = reader.readToEnd()
            throw EurekaException(
                "Failure to query instance ${appId}/${instanceId} from eureka, status: ${status}, message: ${errContent}"
            )
        } finally {
            client.close()
        }
    }

    public func getInstance(instanceId: String): InstanceInfo {
        let client = ClientBuilder().build()
        try {
            let reqBuilder = HttpRequestBuilder()

            reqBuilder.method("GET")
            reqBuilder.url(getBaseUrl() + "instances/${instanceId}")
            reqBuilder.header("Accept", "application/json")
            reqBuilder.body("")
            let httpRequest = reqBuilder.build()
            let response = client.send(httpRequest)

            let status = response.status
            if (status == HttpStatusCode.STATUS_OK) {
                let reader = StringReader(response.body)
                let rawResponse = reader.readToEnd()
                if (trace) {
                    logger.info("Get instance ${instanceId}:" + rawResponse)
                }
                let jsonValue = JsonValue.fromStr(rawResponse)
                let model = InstanceInfo.fromJson(jsonValue.asObject().get("instance").getOrDefault({=> JsonObject()}))
                let instance = InstanceInfo.deserialize(model)
                return instance
            }

            let reader = StringReader(response.body)
            let errContent = reader.readToEnd()
            throw EurekaException(
                "Failure to query instance ${instanceId} from eureka, status: ${status}, message: ${errContent}")
        } finally {
            client.close()
        }
    }

    public func getApplicationByVipAddress(vipAddress: String): Applications {
        let client = ClientBuilder().build()
        try {
            let reqBuilder = HttpRequestBuilder()

            reqBuilder.method("GET")
            reqBuilder.url(getBaseUrl() + "vips/${vipAddress}")
            reqBuilder.header("Accept", "application/json")
            reqBuilder.body("")
            let httpRequest = reqBuilder.build()
            let response = client.send(httpRequest)

            let status = response.status
            if (status == HttpStatusCode.STATUS_OK) {
                let reader = StringReader(response.body)
                let rawResponse = reader.readToEnd()
                if (trace) {
                    logger.info("Get application by vipAddress ${vipAddress}:" + rawResponse)
                }
                let jsonValue = JsonValue.fromStr(rawResponse)
                let model = Applications.fromJson(
                    jsonValue.asObject().get("applications").getOrDefault({=> JsonObject()}))
                let apps = Applications.deserialize(model)
                return apps
            }

            let reader = StringReader(response.body)
            let errContent = reader.readToEnd()
            throw EurekaException(
                "Failure to query application by vipAddress ${vipAddress} from eureka, status: ${status}, message: ${errContent}"
            )
        } finally {
            client.close()
        }
    }

    public func getApplicationBySecureVipAddress(vipAddress: String): Applications {
        let client = ClientBuilder().build()
        try {
            let reqBuilder = HttpRequestBuilder()

            reqBuilder.method("GET")
            reqBuilder.url(getBaseUrl() + "svips/${vipAddress}")
            reqBuilder.header("Accept", "application/json")
            reqBuilder.body("")
            let httpRequest = reqBuilder.build()
            let response = client.send(httpRequest)

            let status = response.status
            if (status == HttpStatusCode.STATUS_OK) {
                let reader = StringReader(response.body)
                let rawResponse = reader.readToEnd()
                if (trace) {
                    logger.info("Get application by vipAddress ${vipAddress}:" + rawResponse)
                }
                let jsonValue = JsonValue.fromStr(rawResponse)
                let model = Applications.fromJson(
                    jsonValue.asObject().get("applications").getOrDefault({=> JsonObject()}))
                let apps = Applications.deserialize(model)
                return apps
            }

            let reader = StringReader(response.body)
            let errContent = reader.readToEnd()
            throw EurekaException(
                "Failure to query application by vipAddress ${vipAddress} from eureka, status: ${status}, message: ${errContent}"
            )
        } finally {
            client.close()
        }
    }

    public func getInstancesByVipAddress(vipAddress: String): ArrayList<InstanceInfo> {
        let app = getApplicationByVipAddress(vipAddress)
        let results = ArrayList<InstanceInfo>()
        for (app in app.applications) {
            results.add(all: app.instances)
        }
        return results
    }

    public func getInstancesBySecureVipAddress(vipAddress: String): ArrayList<InstanceInfo> {
        let app = getApplicationBySecureVipAddress(vipAddress)
        let results = ArrayList<InstanceInfo>()
        for (app in app.applications) {
            results.add(all: app.instances)
        }
        return results
    }

    private func getBaseUrl() {
        let builder = StringBuilder()
        var schema = "http://"
        if (secure) {
            schema = "https://"
        }
        builder.append(schema)
        builder.append(host)
        builder.append(":")
        builder.append(port)
        if (!serviceUrl.startsWith("/")) {
            builder.append("/")
        }
        builder.append(serviceUrl)
        if (!serviceUrl.endsWith("/")) {
            builder.append("/")
        }
        return builder.toString()
    }
}
