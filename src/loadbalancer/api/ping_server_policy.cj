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
 * 辅助PingServer和PingStrategy的配置
 *
 * @author yangfuping
 *
 */
public class PingServerPolicy {
    private var _logPingResult = false

    private var _maxTotalPingDuration: Duration = Duration.second * 10

    /**
     * 是否记录每次探活实例的结果，默认false
     *
     */
    public mut prop logPingResult: Bool {
        get() {
            return this._logPingResult
        }
        set(v) {
            this._logPingResult = v
        }
    }

    /**
     * 等待探活任务完成的最长时间，用于并行探活策略ParallelPingStrategy
     *
     */
    public mut prop maxTotalPingDuration: Duration {
        get() {
            return this._maxTotalPingDuration
        }
        set(v) {
            this._maxTotalPingDuration = v
        }
    }
}
