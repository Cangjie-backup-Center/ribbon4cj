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

package ribbon4cj.loadbalancer

/**
 * 通过Ping url检查Server实例是否存活
 *
 * @author yangfuping
 *
 */
public class PingUrl <: PingServer {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")

    private var _pingAppendString: ?String = None

    private var _expectedContent: ?String = None

    private var _pingTimeout = Duration.second * 2

    private var pingClientBuilder: ?ClientBuilder = None

    private let mutex = Mutex()

    public mut prop pingAppendString: ?String {
        get() {
            return this._pingAppendString
        }
        set(v) {
            this._pingAppendString = v
        }
    }

    public mut prop expectedContent: ?String {
        get() {
            return this._expectedContent
        }
        set(v) {
            this._expectedContent = v
        }
    }

    public mut prop pingTimeout: Duration {
        get() {
            return this._pingTimeout
        }
        set(v) {
            this._pingTimeout = v
        }
    }

    public override func isAlive(instance: ServerInstance, policy: PingServerPolicy): Bool {
        var urlBuilder = StringBuilder()

        var protocol = "http://"

        if (instance.getSchema() == "https") {
            protocol = "https://"
        }

        urlBuilder.append(protocol)
        urlBuilder.append(instance.getHost())
        if (let Some(port) <- instance.getPort()) {
            urlBuilder.append(":")
            urlBuilder.append(port)
        }

        if (let Some(pingAppendString) <- this.pingAppendString) {
            if (!pingAppendString.startsWith("/")) {
                urlBuilder.append("/")
            }
            urlBuilder.append(pingAppendString)
        }

        let url = urlBuilder.toString()
        try {
            let builder = HttpRequestBuilder()
            builder.method("GET")
            builder.url(url)

            let httpRequest = builder.build()
            var client = None<Client>
            try {
                let pingClient = getPingClientBuilder().build()
                client = pingClient
                let httpResponse = pingClient.send(httpRequest)
                if (httpResponse.status != 200) {
                    if (policy.logPingResult) {
                        logger.warn("Failure to ping server instance: ${url}, status code: ${httpResponse.status}")
                    }
                    return false
                }

                if (let Some(expectedContent) <- this.expectedContent) {
                    if (!matchContent(expectedContent, httpResponse)) {
                        if (policy.logPingResult) {
                            logger.warn(
                                "Failure to ping server instance: ${url}, cloud not find the expected content: ${expectedContent}"
                            )
                        }
                        return false
                    }
                }
            } finally {
                if (let Some(client) <- client) {
                    client.close()
                }
            }

            return true
        } catch (ex: Exception) {
            if (policy.logPingResult) {
                logger.warn("Failure to ping server instance: ${url}, error: ${ex.message}")
            }
        }

        return false
    }

    private func matchContent(expectedContent: String, httpResponse: HttpResponse) {
        let inputStream = httpResponse.body
        let size = httpResponse.bodySize
        if (let Some(size) <- httpResponse.bodySize) {
            let bodyData = Array<Byte>(size, repeat: 0)
            inputStream.read(bodyData)

            let content = String.fromUtf8(bodyData)
            if (expectedContent == content) {
                return true
            }
        }

        return false
    }

    private func getPingClientBuilder(): ClientBuilder {
        if (let Some(clientBuilder) <- pingClientBuilder) {
            return clientBuilder
        }

        synchronized(mutex) {
            if (let Some(clientBuilder) <- pingClientBuilder) {
                return clientBuilder
            }

            let clientBuilder = ClientBuilder()
            clientBuilder.readTimeout(pingTimeout)
            clientBuilder.writeTimeout(pingTimeout)
            pingClientBuilder = clientBuilder
            return clientBuilder
        }
    }
}
