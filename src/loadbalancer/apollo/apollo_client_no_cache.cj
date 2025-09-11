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
 * 访问实时更新，服务端无缓存的Apollo的客户端
 *
 * 请求URL的格式为：
 *  {config_server_url}/configs/{appId}/{clusterName}/{namespaceName}?releaseKey={releaseKey}&messages={messages}&label={label}&ip={clientIp}
 * 
 * @author yangfuping
 */
public class ApolloClientNoCache <: ApolloConfigurationsProvider {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")

    private let _configServerUrl: String

    private let _appId: String

    private let _cluster: String

    private let _namespace: String

    private var _releaseKey: ?String = None

    private var _messages: ?String = None

    private var _label: ?String = None

    private var _clientIp: ?String = None

    private var _secret: ?String = None

    private var _trace = false

    public init(configServerUrl: String, appId: String, cluster!: String = "default", namespace!: String = "application") {
        this._configServerUrl = configServerUrl
        this._appId = appId
        this._cluster = cluster
        this._namespace = namespace
    }

    public prop configServerUrl: String {
        get() {
            return _configServerUrl
        }
    }

    public prop appId: String {
        get() {
            return _appId
        }
    }

    public prop cluster: String {
        get() {
            return _cluster
        }
    }

    public prop namespace: String {
        get() {
            return _namespace
        }
    }

    public mut prop releaseKey: ?String {
        get() {
            return _releaseKey
        }
        set(v) {
            this._releaseKey = v
        }
    }

    public mut prop messages: ?String {
        get() {
            return _messages
        }
        set(v) {
            this._messages = v
        }
    }

    public mut prop label: ?String {
        get() {
            return _label
        }
        set(v) {
            this._label = v
        }
    }

    public mut prop clientIp: ?String {
        get() {
            return _clientIp
        }
        set(v) {
            this._clientIp = v
        }
    }

    public mut prop secret: ?String {
        get() {
            return _secret
        }
        set(v) {
            this._secret = v
        }
    }

    public mut prop trace: Bool {
        get() {
            return this._trace
        }
        set(v) {
            this._trace = v
        }
    }

    public func getJsonConfigs(): JsonObject {
        let client = ClientBuilder().build()
        try {
            let reqBuilder = HttpRequestBuilder()
            reqBuilder.method("GET")
            reqBuilder.header("Content-Type", "application/json")
            let urlBuilder = StringBuilder()
            urlBuilder.append(configServerUrl)
            if (!configServerUrl.endsWith("/")) {
                urlBuilder.append("/")
            }
            urlBuilder.append("configs/")

            let configUrlBuilder = StringBuilder()
            configUrlBuilder.append("${appId}/${cluster}/${namespace}")
            appendQuerayParams(configUrlBuilder)

            let configUrl = configUrlBuilder.toString()
            urlBuilder.append(configUrl)
            let url = urlBuilder.toString()
            reqBuilder.url(url)

            let httpRequest = reqBuilder.build()
            let response = client.send(httpRequest)
            let status = response.status
            if (status == HttpStatusCode.STATUS_OK) {
                let reader = StringReader(response.body)
                let rawResponse = reader.readToEnd()
                if (trace) {
                    logger.info("Retrieve configurations for ${configUrl}:\n" + rawResponse)
                }
                let jsonValue = JsonValue.fromStr(rawResponse)
                return jsonValue.asObject()
            }

            let reader = StringReader(response.body)
            let errContent = reader.readToEnd()
            throw ApolloException(
                "Failure to retrieve configurations for ${configUrl} from apolloconfig, status: ${status}, message: ${errContent}")
        } finally {
            client.close()
        }
    }

    public func getConfigurations(): JsonObject {
        let allConfigs = getJsonConfigs()
        if (let Some(jsonValue) <- allConfigs.get("configurations")) {
            let jsonConfigurations = jsonValue.asObject()
            return jsonConfigurations
        }

        throw ApolloException("Failure to obtain configurations from ${_configServerUrl}!")
    }

    private func appendQuerayParams(configUrlBuilder: StringBuilder) {
        // Query param: releaseKey={releaseKey}&messages={messages}&label={label}&ip={clientIp}
        var firstParam = true;
        if (let Some(releaseKey) <- releaseKey) {
            if (firstParam) {
                configUrlBuilder.append("?");
                firstParam = false
            } else {
                configUrlBuilder.append("&");
            }
            configUrlBuilder.append("releaseKey=${releaseKey}")
        }
        if (let Some(messages) <- messages) {
            if (firstParam) {
                configUrlBuilder.append("?");
                firstParam = false
            } else {
                configUrlBuilder.append("&");
            }
            configUrlBuilder.append("messages=${messages}")
        }
        if (let Some(label) <- label) {
            if (firstParam) {
                configUrlBuilder.append("?");
                firstParam = false
            } else {
                configUrlBuilder.append("&");
            }
            configUrlBuilder.append("label=${label}")
        }
        if (let Some(clientIp) <- clientIp) {
            if (firstParam) {
                configUrlBuilder.append("?");
                firstParam = false
            } else {
                configUrlBuilder.append("&");
            }
            configUrlBuilder.append("ip=${clientIp}")
        }
    }
}
