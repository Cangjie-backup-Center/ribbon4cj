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
 * 默认的HTTP请求实现
 *
 * @author yangfuping
 *
 */
public class DefaultHttpRequest <: HttpLoadBalancerRequest {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")

    private var _context: ?RequestContext = None

    private let headers = HttpHeaders()

    private let trailers = HttpHeaders()

    private let queryParams = HashMap<String, String>()

    private let scheme: String

    private let host: String

    private let port: ?UInt16

    private let path: String

    private let secure: Bool

    private let method: String

    private var _body: ?Any = None

    private var _readTimeout = Duration.second * 60

    private var _writeTimeout = Duration.second * 30

    public init(scheme: String, host: String, path: String, method: String) {
        this.scheme = scheme
        this.host = host
        this.port = None
        this.path = path
        this.secure = if (scheme.toAsciiLower() == "https") {
            true
        } else {
            false
        }
        this.method = method
    }

    public init(scheme: String, host: String, port: UInt16, path: String, method: String) {
        this.scheme = scheme
        this.host = host
        this.port = port
        this.path = path
        this.secure = if (scheme.toAsciiLower() == "https") {
            true
        } else {
            false
        }
        this.method = method
    }

    public mut prop context: ?RequestContext {
        get() {
            return this._context
        }
        set(v) {
            this._context = v
        }
    }

    public mut prop readTimeout: Duration {
        get() {
            return this._readTimeout
        }
        set(v) {
            this._readTimeout = v
        }
    }

    public mut prop writeTimeout: Duration {
        get() {
            return this._readTimeout
        }
        set(v) {
            this._readTimeout = v
        }
    }

    public func getHeaders(): HttpHeaders {
        return headers
    }

    public func addHeader(name: String, value: String): Unit {
        headers.add(name, value)
    }

    public func getParameters(): HashMap<String, String> {
        return queryParams
    }

    public func getHttpMethod(): String {
        return method
    }

    public func body(body: Array<Byte>) {
        this._body = _body
    }

    public func body(body: String) {
        this._body = _body
    }

    public func body(body: InputStream) {
        this._body = _body
    }

    public func getURL(instance: ServerInstance): String {
        let builder = StringBuilder()

        var protocol = "http://"
        if (scheme == "https") {
            protocol = "https://"
        }
        builder.append(protocol)

        builder.append(instance.getHost())
        if (let Some(port) <- instance.getPort()) {
            builder.append(":")
            builder.append(port)
        }

        builder.append(path)
        if (queryParams.size > 0) {
            builder.append("?")
            var paramCount = 0
            for ((k, v) in queryParams) {
                builder.append("${k}=${v}")
                paramCount++
                if (paramCount < queryParams.size - 1) {
                    builder.append("&")
                }
            }
        }

        return builder.toString()
    }

    /**
     * 在指定的实例上执行请求
     */
    public func apply(instance: ServerInstance): LoadBalancerResponse {
        var client: ?Client = None
        try {
            let builder = HttpRequestBuilder()
            builder.readTimeout(readTimeout)
            builder.writeTimeout(writeTimeout)
            builder.method(method)
            let url = getURL(instance)
            builder.url(url)
            if (!this.headers.isEmpty()) {
                builder.setHeaders(this.headers)
            }
            if (!this.trailers.isEmpty()) {
                builder.setTrailers(this.trailers)
            }

            if (let body: Array<Byte> <- _body) {
                builder.body(body)
            } else if (let body: InputStream <- _body) {
                builder.body(body)
            } else if (let body: String <- _body) {
                builder.body(body)
            }

            if (logger.isLoggable(LogLevel.DEBUG)) {
                logger.debug("Send ${method} request to: " + getSimpleUrl(instance))
            }

            let httpRequest = builder.build()
            let _client = ClientBuilder().build()
            client = _client
            let httpResponse = _client.send(httpRequest)
            let response = DefaultHttpResponse(_client, httpResponse)
            return response
        } catch (ex: Exception) {
            logger.log(LogLevel.FATAL, "Failue to send ${method} request to: " + getSimpleUrl(instance), ex)

            let response = DefaultHttpResponse(ex)
            response.client = client
            return response
        }
    }

    private func getSimpleUrl(instance: ServerInstance): String {
        let builder = StringBuilder()

        var protocol = "http://"
        if (scheme == "https") {
            protocol = "https://"
        }
        builder.append(protocol)

        builder.append(instance.getHost())
        if (let Some(port) <- instance.getPort()) {
            builder.append(":")
            builder.append(port)
        }

        builder.append(path)
        return builder.toString()
    }
}
