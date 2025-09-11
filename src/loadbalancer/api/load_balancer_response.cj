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
 * 支持负载均衡的请求对应的响应
 *
 * @author yangfuping
 *
 */
public open class LoadBalancerResponse <: Resource {
    private var exception: ?Exception = None

    private var result: ?Any = None

    private let closed = AtomicBool(false)

    public init(result: Any) {
        this.result = result
    }

    public init(exception: Exception) {
        this.exception = exception
    }

    public open func setException() {
        this.exception = exception
    }

    public open func setResult(result: Any) {
        this.result = result
    }

    public open func hasException(): Bool {
        return !exception.isNone()
    }

    public open func getException(): ?Exception {
        return exception
    }

    public open func hasResult(): Bool {
        return !result.isNone()
    }

    public open func getResult(): ?Any {
        if (let Some(ex) <- exception) {
            throw ex
        }

        return result
    }

    public func getResultAsType<T>(): ?T {
        if (let Some(ex) <- exception) {
            throw ex
        }

        if (let Some(result) <- result) {
            if (let Some(res) <- (result as T)) {
                return res
            }

            let tyepInfo = TypeInfo.of(result)
            throw LoadBalancerException("Could not covert to expect type, the result type is ${tyepInfo}")
        } else {
            return None
        }
    }

    public func isClosed(): Bool {
        return closed.load()
    }

    public func close() {
        if (closed.compareAndSwap(false, true)) {
            doClose()
        }
    }

    public open func doClose() {
    }
}
