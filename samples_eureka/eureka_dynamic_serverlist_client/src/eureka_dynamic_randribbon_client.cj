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

package eureka_dynamic_serverlist_client

import std.reflect.TypeInfo
import std.convert.Parsable
import std.collection.ArrayList
import std.console.Console
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.eureka.*
import ribbon4cj.loadbalancer.*
import std.sync.AtomicBool
import std.math.MathExtension

main() {
    let eurekaHost = "localhost"
    let eurekaPort = 8761
    let appName = "SimpleService"
    let eurekaClient = EurekaClient(eurekaHost, 8761)
    // eurekaClient.trace = true
    let serverList = EurekaDiscoveryServerList(eurekaClient, appName)
    let serverListUpdater = PollingServerListUpdater(Duration.second * 3, Duration.second * 5)
    let dynamicBalancer = DynamicServerListLoadBalancer(serverList, DummyServerListFilter(), serverListUpdater)

    let pingUrl = PingUrl()
    pingUrl.pingAppendString = "index"
    dynamicBalancer.pingServer = pingUrl
    dynamicBalancer.pingStrategy = SerialPingStrategy()
    dynamicBalancer.healthCheckDuration = Duration.second * 30
    dynamicBalancer.rule = RandRibbonRule()
    dynamicBalancer.initialize()

    let client = LoadBalancerClient(dynamicBalancer)

    let running = AtomicBool(true)
    println("Start RandRibbon LoadBalancer client, press any key to stop.")
    spawn {
        Console.stdIn.read()
        running.store(false)
    }

    while (running.load()) {
        try {
            let request = DefaultHttpRequest("http", "127.0.0.1", 9070, "/index", "GET")
            let response = client.apply(request)
            if (let Some(httpResponse) <- (response as DefaultHttpResponse)) {
                let content = httpResponse.getBodyContent()
                println(content)

                sleep(Duration.millisecond * 500)
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
        }
    }

    println("Stop RandRibbon LoadBalancer client.")

    return 0
}
