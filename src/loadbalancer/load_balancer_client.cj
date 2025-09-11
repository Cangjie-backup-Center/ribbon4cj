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
 * LoadBalancerClient负载均衡客户端
 *
 * @author yangfuping
 *
 */
public open class LoadBalancerClient <: ILoadBalancerClient {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")

    private let loadBalancer: LoadBalancer

    public init(loadBalancer: LoadBalancer) {
        this.loadBalancer = loadBalancer
    }

    public open func apply(reqHandler: (instance: ServerInstance) -> LoadBalancerResponse): LoadBalancerResponse {
        let retryHandler = loadBalancer.retryHandler
        // 多个实例上的最大重试次数
        let maxRetries = retryHandler.getMaxRetriesOnNextServer() + 1
        var executeTimes = 0
        while (executeTimes < maxRetries) {
            executeTimes++
            if (let Some(response) <- executeRequest(reqHandler, retryHandler)) {
                return response
            }
        }

        throw LoadBalancerException("Could not execute request after ${maxRetries - 1} retries")
    }

    private func executeRequest(
        reqHandler: (instance: ServerInstance) -> LoadBalancerResponse,
        retryHandler: RetryHandler
    ): ?LoadBalancerResponse {
        if (let Some(choosed) <- loadBalancer.chooseServer()) {
            if (logger.isLoggable(LogLevel.DEBUG)) {
                logger.debug("LoadBalancer choose instance ${choosed} for executed request.")
            }

            // 单个实例上的最大重试次数
            let maxRetries = retryHandler.getMaxRetriesOnSameServer() + 1
            var executeTimes = 0
            var preEx: ?Exception = None
            let interceptors = loadBalancer.getInterceptors()
            let interceptorContext = LoadBalancerInterceptorContext(loadBalancer)
            interceptorContext.serverInstance = choosed
            loadBalancer.loadbalancerStats.recordPreInvoke(choosed)
            while (executeTimes < maxRetries) {
                executeTimes++
                try {
                    let startTime = DateTime.now()
                    // 调用拦截器链的preInvoke
                    preInvoke(interceptors, interceptorContext)

                    // 在选定的实例上执行请求
                    let response = reqHandler(choosed)

                    // 调用拦截器链的postInvoke
                    interceptorContext.response = LoadBalancerResponse(response)
                    postInvoke(interceptors, interceptorContext)
                    let endTime = DateTime.now()
                    loadBalancer.loadbalancerStats.recordPostInvoke(choosed, startTime, endTime)
                    return response
                } catch (ex: Exception) {
                    preEx = ex
                    if (retryHandler.isRetriableException(ex)) {
                        loadBalancer.markServerDown(choosed)
                        logger.warn(
                            "Failure to to execute request on choose instance ${choosed}, will retry on next instance!",
                            ex)
                    } else {
                        interceptorContext.exception = ex
                        // 调用拦截器链的postInvoke
                        postInvoke(interceptors, interceptorContext)
                        loadBalancer.loadbalancerStats.recordPostInvoke(choosed)
                        logger.warn("Failure to to execute request on choose instance ${choosed}!", ex)
                        throw ex
                    }
                }
            }

            if (let Some(ex) <- preEx) {
                logger.warn("Could not execute request on ${choosed}, retry on next server instance!", ex)
            }

            return None
        } else {
            throw LoadBalancerException("None server instance available")
        }
    }

    public open func apply(
        context: RequestContext,
        reqHandler: (key: RequestContext, instance: ServerInstance) -> LoadBalancerResponse
    ): LoadBalancerResponse {
        let retryHandler = loadBalancer.retryHandler
        // 多个实例上的最大重试次数
        let maxRetries = retryHandler.getMaxRetriesOnNextServer() + 1
        var executeTimes = 0
        while (executeTimes < maxRetries) {
            executeTimes++
            if (let Some(response) <- executeRequest(context, reqHandler, retryHandler)) {
                return response
            }
        }

        throw LoadBalancerException("Could not execute request after ${maxRetries - 1} retries")
    }

    private func executeRequest(
        context: RequestContext,
        reqHandler: (context: RequestContext, instance: ServerInstance) -> LoadBalancerResponse,
        retryHandler: RetryHandler
    ): ?LoadBalancerResponse {
        if (let Some(choosed) <- loadBalancer.chooseServer(context)) {
            if (logger.isLoggable(LogLevel.DEBUG)) {
                logger.debug("LoadBalancer choose instance ${choosed} for executed request.")
            }

            // 单个实例上的最大重试次数
            let maxRetries = retryHandler.getMaxRetriesOnSameServer() + 1
            var executeTimes = 0
            var preEx: ?Exception = None
            let interceptors = loadBalancer.getInterceptors()
            let interceptorContext = LoadBalancerInterceptorContext(loadBalancer)
            interceptorContext.serverInstance = choosed
            interceptorContext.requestContext = context
            loadBalancer.loadbalancerStats.recordPreInvoke(choosed)
            while (executeTimes < maxRetries) {
                executeTimes++
                try {
                    let startTime = DateTime.now()
                    // 调用拦截器链的preInvoke
                    preInvoke(interceptors, interceptorContext)

                    // 在选定的实例上执行请求
                    let response = reqHandler(context, choosed)

                    // 调用拦截器链的postInvoke
                    interceptorContext.response = LoadBalancerResponse(response)
                    postInvoke(interceptors, interceptorContext)
                    let endTime = DateTime.now()
                    loadBalancer.loadbalancerStats.recordPostInvoke(choosed, startTime, endTime)
                    return response
                } catch (ex: Exception) {
                    preEx = ex
                    if (retryHandler.isRetriableException(ex)) {
                        loadBalancer.markServerDown(choosed)
                        logger.warn(
                            "Failure to to execute request on choose instance ${choosed}, will retry on next instance!",
                            ex)
                    } else {
                        interceptorContext.exception = ex
                        // 调用拦截器链的postInvoke
                        postInvoke(interceptors, interceptorContext)
                        loadBalancer.loadbalancerStats.recordPostInvoke(choosed)
                        logger.warn("Failure to to execute request on choose instance ${choosed}!", ex)
                        throw ex
                    }
                }
            }

            if (let Some(ex) <- preEx) {
                logger.warn("Could not execute request on ${choosed}, retry on next server instance!", ex)
            }

            return None
        } else {
            throw LoadBalancerException("None server instance available")
        }
    }

    public func genericApply<T>(reqHandler: (instance: ServerInstance) -> T): T {
        let retryHandler = loadBalancer.retryHandler
        // 多个实例上的最大重试次数
        let maxRetries = retryHandler.getMaxRetriesOnNextServer() + 1
        var executeTimes = 0
        while (executeTimes < maxRetries) {
            executeTimes++
            if (let Some(response) <- genericExecuteRequest(reqHandler, retryHandler)) {
                return response
            }
        }

        throw LoadBalancerException("Could not execute request after ${maxRetries - 1} retries")
    }

    private func genericExecuteRequest<T>(
        reqHandler: (instance: ServerInstance) -> T,
        retryHandler: RetryHandler
    ): ?T {
        if (let Some(choosed) <- loadBalancer.chooseServer()) {
            if (logger.isLoggable(LogLevel.DEBUG)) {
                logger.debug("LoadBalancer choose instance ${choosed} for executed request.")
            }

            // 单个实例上的最大重试次数
            let maxRetries = retryHandler.getMaxRetriesOnSameServer() + 1
            var executeTimes = 0
            var preEx: ?Exception = None
            let interceptors = loadBalancer.getInterceptors()
            let interceptorContext = LoadBalancerInterceptorContext(loadBalancer)
            interceptorContext.serverInstance = choosed
            loadBalancer.loadbalancerStats.recordPreInvoke(choosed)
            while (executeTimes < maxRetries) {
                executeTimes++
                try {
                    let startTime = DateTime.now()
                    // 调用拦截器链的preInvoke
                    preInvoke(interceptors, interceptorContext)

                    // 在选定的实例上执行请求
                    let response = reqHandler(choosed)

                    // 调用拦截器链的postInvoke
                    interceptorContext.response = LoadBalancerResponse(response)
                    postInvoke(interceptors, interceptorContext)
                    let endTime = DateTime.now()
                    loadBalancer.loadbalancerStats.recordPostInvoke(choosed, startTime, endTime)
                    return response
                } catch (ex: Exception) {
                    preEx = ex
                    if (retryHandler.isRetriableException(ex)) {
                        loadBalancer.markServerDown(choosed)
                        logger.warn(
                            "Failure to to execute request on choose instance ${choosed}, will retry on next instance!",
                            ex)
                    } else {
                        interceptorContext.exception = ex
                        // 调用拦截器链的postInvoke
                        postInvoke(interceptors, interceptorContext)
                        loadBalancer.loadbalancerStats.recordPostInvoke(choosed)
                        logger.warn("Failure to to execute request on choose instance ${choosed}!", ex)
                        throw ex
                    }
                }
            }

            if (let Some(ex) <- preEx) {
                logger.warn("Could not execute request on ${choosed}, retry on next server instance!", ex)
            }

            return None
        } else {
            throw LoadBalancerException("None server instance available")
        }
    }

    public func genericApply<T>(
        context: RequestContext,
        reqHandler: (context: RequestContext, instance: ServerInstance) -> T
    ): T {
        let retryHandler = loadBalancer.retryHandler
        // 多个实例上的最大重试次数
        let maxRetries = retryHandler.getMaxRetriesOnNextServer() + 1
        var executeTimes = 0
        while (executeTimes < maxRetries) {
            executeTimes++
            if (let Some(response) <- genericExecuteRequest(context, reqHandler, retryHandler)) {
                return response
            }
        }

        throw LoadBalancerException("Could not execute request after ${maxRetries - 1} retries")
    }

    private func genericExecuteRequest<T>(
        context: RequestContext,
        reqHandler: (context: RequestContext, instance: ServerInstance) -> T,
        retryHandler: RetryHandler
    ): ?T {
        if (let Some(choosed) <- loadBalancer.chooseServer()) {
            if (logger.isLoggable(LogLevel.DEBUG)) {
                logger.debug("LoadBalancer choose instance ${choosed} for executed request.")
            }

            // 单个实例上的最大重试次数
            let maxRetries = retryHandler.getMaxRetriesOnSameServer() + 1
            var executeTimes = 0
            var preEx: ?Exception = None
            let interceptors = loadBalancer.getInterceptors()
            let interceptorContext = LoadBalancerInterceptorContext(loadBalancer)
            interceptorContext.serverInstance = choosed
            interceptorContext.requestContext = context
            loadBalancer.loadbalancerStats.recordPreInvoke(choosed)
            while (executeTimes < maxRetries) {
                executeTimes++
                try {
                    let startTime = DateTime.now()
                    // 调用拦截器链的preInvoke
                    preInvoke(interceptors, interceptorContext)

                    // 在选定的实例上执行请求
                    let response = reqHandler(context, choosed);

                    // 调用拦截器链的postInvoke
                    interceptorContext.response = LoadBalancerResponse(response)
                    postInvoke(interceptors, interceptorContext)
                    let endTime = DateTime.now()
                    loadBalancer.loadbalancerStats.recordPostInvoke(choosed, startTime, endTime)
                    return response
                } catch (ex: Exception) {
                    preEx = ex
                    if (retryHandler.isRetriableException(ex)) {
                        loadBalancer.markServerDown(choosed)
                        logger.warn(
                            "Failure to to execute request on choose instance ${choosed}, will retry on next instance!",
                            ex)
                    } else {
                        interceptorContext.exception = ex
                        // 调用拦截器链的postInvoke
                        postInvoke(interceptors, interceptorContext)
                        loadBalancer.loadbalancerStats.recordPostInvoke(choosed)
                        logger.warn("Failure to to execute request on choose instance ${choosed}!", ex)
                        throw ex
                    }
                }
            }

            if (let Some(ex) <- preEx) {
                logger.warn("Could not execute request on ${choosed}, retry on next server instance!", ex)
            }

            return None
        } else {
            throw LoadBalancerException("None server instance available")
        }
    }

    public open func apply(request: LoadBalancerRequest): LoadBalancerResponse {
        let retryHandler = loadBalancer.retryHandler
        // 多个实例上的最大重试次数
        let maxRetries = retryHandler.getMaxRetriesOnNextServer() + 1
        var executeTimes = 0
        while (executeTimes < maxRetries) {
            executeTimes++
            if (let Some(response) <- executeRequest(request, retryHandler)) {
                return response
            }
        }

        throw LoadBalancerException("Could not execute request after ${maxRetries - 1} retries")
    }

    private func executeRequest(request: LoadBalancerRequest, retryHandler: RetryHandler): ?LoadBalancerResponse {
        if (let Some(choosed) <- loadBalancer.chooseServer(request.context)) {
            if (logger.isLoggable(LogLevel.DEBUG)) {
                logger.debug("LoadBalancer choose instance ${choosed} for executed request.")
            }

            // 单个实例上的最大重试次数
            let maxRetries = retryHandler.getMaxRetriesOnSameServer() + 1
            var executeTimes = 0
            var preEx: ?Exception = None
            let interceptors = loadBalancer.getInterceptors()
            let interceptorContext = LoadBalancerInterceptorContext(loadBalancer)
            interceptorContext.serverInstance = choosed
            loadBalancer.loadbalancerStats.recordPreInvoke(choosed)
            while (executeTimes < maxRetries) {
                executeTimes++
                try {
                    let startTime = DateTime.now()
                    // 调用拦截器链的preInvoke
                    preInvoke(interceptors, interceptorContext)

                    // 在选定的实例上执行请求
                    let response = request.apply(choosed)

                    // 调用拦截器链的postInvoke
                    interceptorContext.response = response
                    postInvoke(interceptors, interceptorContext)
                    let endTime = DateTime.now()
                    loadBalancer.loadbalancerStats.recordPostInvoke(choosed, startTime, endTime)
                    return response
                } catch (ex: Exception) {
                    preEx = ex
                    if (retryHandler.isRetriableException(ex)) {
                        loadBalancer.markServerDown(choosed)
                        logger.warn(
                            "Failure to to execute request on choose instance ${choosed}, will retry on next instance!",
                            ex)
                    } else {
                        interceptorContext.exception = ex
                        // 调用拦截器链的postInvoke
                        postInvoke(interceptors, interceptorContext)
                        loadBalancer.loadbalancerStats.recordPostInvoke(choosed)
                        logger.warn("Failure to to execute request on choose instance ${choosed}!", ex)
                        throw ex
                    }
                }
            }

            if (let Some(ex) <- preEx) {
                logger.warn("Could not execute request on ${choosed}, retry on next server instance!", ex)
            }

            return None
        } else {
            throw LoadBalancerException("None server instance available")
        }
    }

    protected func preInvoke(interceptors: ArrayList<LoadBalancerInterceptor>,
        interceptorContext: LoadBalancerInterceptorContext) {
        if (interceptors.isEmpty()) {
            return
        }

        for (i in 0..interceptors.size) {
            let interceptor = interceptors[i]
            interceptor.preInvoke(interceptorContext)
        }
    }

    protected func postInvoke(interceptors: ArrayList<LoadBalancerInterceptor>,
        interceptorContext: LoadBalancerInterceptorContext) {
        if (interceptors.isEmpty()) {
            return
        }

        // 倒序方式
        for (i in (interceptors.size - 1)..=0 : -1) {
            let interceptor = interceptors[i]
            interceptor.postInvoke(interceptorContext)
        }
    }
}
