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
public class DefaultHttpResponse <: LoadBalancerResponse //& HttpLoadBalancerResponse
{
    private var _client: ?Client = None

    private var response: ?HttpResponse = None

    private let closed = AtomicBool(false)

    public init(response: HttpResponse) {
        super(response)
        this.response = response
    }

    public init(exception: Exception) {
        super(exception)
    }

    public init(_client: Client, response: HttpResponse) {
        super(response)
        this.response = response
        this.client = client
    }

    public init(_client: Client, exception: Exception) {
        super(exception)
        this.client = client
    }

    public mut prop client: ?Client {
        get() {
            return _client
        }
        set(v) {
            this._client = v
        }
    }

    public func getBodyContent(): String {
        if (let Some(ex) <- getException()) {
            throw ex
        }

        if (let Some(response) <- response) {
            if (let Some(contentLength) <- response.bodySize) {
                let stream = response.body
                let buffer = Array<Byte>(contentLength, repeat: 0)
                let size = stream.read(buffer)
                if (size > 0) {
                    let content = String.fromUtf8(buffer)
                    return content
                }
            } else {
                let stream = response.body
                let data = ArrayList<Byte>()
                let buffer = Array<Byte>(512, repeat: 0)
                var size = 0
                do {
                    size = stream.read(buffer)
                    if (size > 0) {
                        data.add(all: buffer.slice(0, size))
                    }
                } while (size > 0)

                let content = String.fromUtf8(data.toArray())
                return content
            }
        }

        return ""
    }

    public func doClose() {
        if (let Some(client) <- _client) {
            client.close()
        }
    }
}
