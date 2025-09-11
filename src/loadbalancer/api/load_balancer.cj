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
 * 负载均衡器接口
 *
 * @author yangfuping
 *
 */
public interface LoadBalancer <: ToString {
    mut prop pingServer: PingServer

    mut prop pingStrategy: PingStrategy

    mut prop rule: Rule

    mut prop retryHandler: RetryHandler

    mut prop loadbalancerStats: ILoadBalancerStats

    mut prop healthCheckDuration: Duration

    mut prop maxTotalPingDuration: Duration

    mut prop statisDuration: Duration

    func chooseServer(): ?ServerInstance

    func chooseServer(key: ?RequestContext): ?ServerInstance

    func markServerDown(server: ServerInstance): Unit

    func markServerDown(servers: ArrayList<ServerInstance>): Unit

    func recoverAliveServer(server: ServerInstance): Unit

    func recoverAliveServer(servers: ArrayList<ServerInstance>): Unit

    func getAllServers(): ArrayList<ServerInstance>

    func getReachableServers(): ArrayList<ServerInstance>

    func addInterceptor(interceptor: LoadBalancerInterceptor): Unit

    func getInterceptors(): ArrayList<LoadBalancerInterceptor>
}
