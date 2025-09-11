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

package eureka_multi_http_service

public class MyServiceConfig {
    private var _appName = "SimpleService"
    private var _instanceId = ""
    private var _host = "localhost"
    private var _ipaddr = "127.0.0.1"
    private var _port: UInt16 = 7001
    private var _hearBeatDuration = Duration.second * 15
    private var _httpServiceLogger: ?Logger = None

    public mut prop appName: String {
        get() {
            return this._appName
        }
        set(v) {
            this._appName = v
        }
    }

    public mut prop instanceId: String {
        get() {
            return this._instanceId
        }
        set(v) {
            this._instanceId = v
        }
    }

    public mut prop host: String {
        get() {
            return this._host
        }
        set(v) {
            this._host = v
        }
    }

    public mut prop ipaddr: String {
        get() {
            return this._ipaddr
        }
        set(v) {
            this._ipaddr = v
        }
    }

    public mut prop port: UInt16 {
        get() {
            return this._port
        }
        set(v) {
            this._port = v
        }
    }

    public mut prop hearBeatDuration: Duration {
        get() {
            return this._hearBeatDuration
        }
        set(v) {
            this._hearBeatDuration = v
        }
    }

    public mut prop httpServiceLogger: ?Logger {
        get() {
            return this._httpServiceLogger
        }
        set(v) {
            this._httpServiceLogger = v
        }
    }
}
