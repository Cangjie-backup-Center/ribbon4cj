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
 * 通用拦截器实现，抽象父类
 *
 * @author yangfuping
 */
public abstract class BaseLoadBalancerInterceptor <: LoadBalancerInterceptor {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")

    // 请求调用过程中出现异常时，是否跳过postInvoke的执行， 默认true
    private var _skipPostInvokeOnException = true

    public mut prop skipPostInvokeOnException: Bool {
        get() {
            return _skipPostInvokeOnException
        }
        set(v) {
            this._skipPostInvokeOnException = v
        }
    }

    public func preInvoke(interceptorContext: LoadBalancerInterceptorContext): Unit {
        try {
            doPreInvoke(interceptorContext)
        } catch (ex: Exception) {
            throw ex
        }
    }

    public func doPreInvoke(interceptorContext: LoadBalancerInterceptorContext): Unit

    public func postInvoke(interceptorContext: LoadBalancerInterceptorContext): Unit {
        if (skipPostInvokeOnException && interceptorContext.hasException()) {
            return
        }

        try {
            doPostInvoke(interceptorContext)
        } catch (ex: Exception) {
            logger.log(LogLevel.WARN, "Exception occured while invoke postInvoke", ex)
        }
    }

    public func doPostInvoke(interceptorContext: LoadBalancerInterceptorContext): Unit
}
