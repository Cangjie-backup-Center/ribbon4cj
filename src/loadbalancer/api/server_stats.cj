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
 * 统计单个实例的状态
 *
 * @author yangfuping
 *
 */
public class ServerStats {
    private let server: ServerInstance

    private let totalRequests = AtomicInt64(0)

    private let activeRequests = AtomicInt64(0)

    private let responseTimeDistribution = StatisDataDistribution()

    private var _statisDuration = Duration.second * 30

    private var statisPeriodBeginTime: ?DateTime = None

    public init(server: ServerInstance) {
        this.server = server
    }

    public mut prop statisDuration: Duration {
        get() {
            return _statisDuration
        }
        set(v) {
            if (v > Duration.Zero) {
                this._statisDuration = v
            }
        }
    }

    public func incrementTotalRequest() {
        totalRequests.fetchAdd(1)
    }

    public func incrementActiveRequest() {
        activeRequests.fetchAdd(1)
    }

    public func decrementActiveRequest() {
        activeRequests.fetchSub(1)
    }

    public func recordResponseTime(startTime: DateTime, endTime: DateTime) {
        if (let Some(beginTime) <- statisPeriodBeginTime) {
            let duration = endTime - beginTime
            if (duration >= statisDuration) {
                statisPeriodBeginTime = endTime
                // 新的统计周期，清理历史数据
                responseTimeDistribution.clear()
            }
        } else {
            statisPeriodBeginTime = endTime
        }

        let responseTimeDuration = endTime - startTime
        responseTimeDistribution.noteValue(Float64(responseTimeDuration.toMilliseconds()))
    }

    public func getResponseTimeAvg(): Float64 {
        return responseTimeDistribution.getAverage()
    }
}
