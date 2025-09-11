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
 * 请求统计接口API
 *
 * @author yangfuping
 */
public interface ILoadBalancerStats {
    mut prop loadBalancer: ?LoadBalancer

    func updateServerList(servers: ArrayList<ServerInstance>): Unit

    func recordPreInvoke(instance: ServerInstance): Unit

    func recordPostInvoke(instance: ServerInstance): Unit

    func recordPostInvoke(instance: ServerInstance, startTime: DateTime, endTime: DateTime): Unit

    func getServerStats(instance: ServerInstance): ?ServerStats

    func selectZone(): ?String
}

/**
 * DummyLoadBalancerStats实现，不统计数据
 *
 * @author yangfuping
 */
public class DummyLoadBalancerStats <: ILoadBalancerStats {
    public mut prop loadBalancer: ?LoadBalancer {
        get() {
            return None
        }
        set(v) {
            // ignore
        }
    }

    public func updateServerList(servers: ArrayList<ServerInstance>): Unit {
    }

    public func recordPreInvoke(instance: ServerInstance): Unit {
    }

    public func recordPostInvoke(instance: ServerInstance): Unit {
    }

    public func recordPostInvoke(instance: ServerInstance, startTime: DateTime, endTime: DateTime): Unit {
    }

    public func getServerStats(instance: ServerInstance): ?ServerStats {
        return None
    }

    public func selectZone(): ?String {
        return None
    }
}
