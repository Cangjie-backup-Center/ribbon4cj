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

package ribbon4cj.loadbalancer.api

/**
 * 拦截器上下文，用于在拦截器链表中传递请求处理数据
 *
 * @author yangfuping
 */
public class LoadBalancerInterceptorContext {
    private let loadBalancer: LoadBalancer

    private var _serverInstance: ?ServerInstance = None

    private var _requestContext: ?RequestContext = None

    private var _exception: ?Exception = None

    private var _response: ?LoadBalancerResponse = None

    private let attributes = HashMap<String, Any>()

    public init(loadBalancer: LoadBalancer) {
        this.loadBalancer = loadBalancer
    }

    public func getLoadBalancer() {
        return this.loadBalancer
    }

    public mut prop serverInstance: ?ServerInstance {
        get() {
            return _serverInstance
        }
        set(v) {
            this._serverInstance = v
        }
    }

    public mut prop requestContext: ?RequestContext {
        get() {
            return _requestContext
        }
        set(v) {
            this._requestContext = v
        }
    }

    public func hasException(): Bool {
        return _exception.isSome()
    }

    public mut prop exception: ?Exception {
        get() {
            return _exception
        }
        set(v) {
            this._exception = v
        }
    }

    public func hasResponse(): Bool {
        return _response.isSome()
    }

    public mut prop response: ?LoadBalancerResponse {
        get() {
            return _response
        }
        set(v) {
            this._response = v
        }
    }

    public open func setAttribute(key: String, value: Any): Unit {
        attributes.add(key, value)
    }

    public open func getAttribute(key: String): ?Any {
        return attributes.get(key)
    }
}
