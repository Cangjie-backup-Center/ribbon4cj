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

package health_check_client

import std.reflect.TypeInfo
import std.convert.Parsable
import std.collection.ArrayList
import std.console.Console
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.*
import std.sync.AtomicBool
import std.math.MathExtension

main() {
    let builder = LoadBalancerBuilder.builder()
    builder.addServerInstance(ServerInstance("127.0.0.1", 9070))
    builder.addServerInstance(ServerInstance("127.0.0.1", 9071))
    builder.addServerInstance(ServerInstance("127.0.0.1", 9072))
    builder.addServerInstance(ServerInstance("127.0.0.1", 9073))
    builder.addServerInstance(ServerInstance("127.0.0.1", 9074))
    builder.addServerInstance(ServerInstance("127.0.0.1", 9075))
    builder.addServerInstance(ServerInstance("127.0.0.1", 9076))
    builder.addServerInstance(ServerInstance("127.0.0.1", 9077))
    builder.addServerInstance(ServerInstance("127.0.0.1", 9078))
    builder.addServerInstance(ServerInstance("127.0.0.1", 9079))

    let pingUrl = PingUrl()
    pingUrl.pingAppendString = "index"
    builder.pingServer(pingUrl)
    builder.pingStrategy(ParallelPingStrategy())
    builder.healthCheckDuration(Duration.second * 6)
    let rule = RandomRule()
    builder.rule(rule)
    let loadBalancer = builder.build()
    let client = LoadBalancerClient(loadBalancer)

    let running = AtomicBool(true)
    println("Start Health Check client, press any key to stop.")
    spawn {
        Console.stdIn.read()
        running.store(false)
    }

    while (running.load()) {
        sleep(Duration.millisecond * 500)
    }

    println("Stop Health Check client.")

    return 0
}
