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

package zone_label_matching_lb_client

import std.reflect.TypeInfo
import std.convert.Parsable
import std.collection.ArrayList
import std.console.Console
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.*
import std.sync.AtomicBool
import std.math.MathExtension
import stdx.log.Logger
import stdx.log.LogLevel

main() {
    //LoggerFactory.setLevel(LogLevel.DEBUG)
    let serverInstances = ArrayList<ServerInstance>()
    serverInstances.add(ServerInstance("127.0.0.1", 9070, zone: "zone1"))
    serverInstances.add(ServerInstance("127.0.0.1", 9071, zone: "zone1"))
    serverInstances.add(ServerInstance("127.0.0.1", 9072, zone: "zone1"))
    serverInstances.add(ServerInstance("127.0.0.1", 9073, zone: "zone2"))
    serverInstances.add(ServerInstance("127.0.0.1", 9074, zone: "zone2"))
    serverInstances.add(ServerInstance("127.0.0.1", 9075, zone: "zone2"))
    serverInstances.add(ServerInstance("127.0.0.1", 9076, zone: "zone3"))
    serverInstances.add(ServerInstance("127.0.0.1", 9077, zone: "zone3"))
    serverInstances.add(ServerInstance("127.0.0.1", 9078, zone: "zone3"))
    serverInstances.add(ServerInstance("127.0.0.1", 9079, zone: "zone3"))
    let fixedServerList = FixedServerList(serverInstances)

    let loadBalancer = ZoneLabelMatchingLoadBalancer(fixedServerList, DummyServerListFilter(), DummyServerListUpdater())
    loadBalancer.rule = RandRibbonRule()
    let pingUrl = PingUrl()
    pingUrl.pingAppendString = "index"
    loadBalancer.pingStrategy = SerialPingStrategy()
    loadBalancer.pingServer = pingUrl
    loadBalancer.healthCheckDuration = Duration.second * 30
    loadBalancer.maxTotalPingDuration = Duration.second * 10
    loadBalancer.initialize()

    let client = LoadBalancerClient(loadBalancer)

    let running = AtomicBool(true)
    println("Start ZoneAware LoadBalancer client, press any key to stop.")
    spawn {
        Console.stdIn.read()
        running.store(false)
    }

    while (running.load()) {
        let request = DefaultHttpRequest("http", "127.0.0.1", 9070, "/index", "GET")
        let context = RequestContext()
        // 选择区域标签zone1的实例
        context.zoneLabelChooser = {reqCtx: RequestContext => "zone1"}
        request.context = context
        let response = client.apply(request)
        if (let Some(httpResponse) <- (response as DefaultHttpResponse)) {
            let content = httpResponse.getBodyContent()
            println(content)

            sleep(Duration.millisecond * 500)
        }
    }

    println("Stop ZoneAware LoadBalancer client.")

    return 0
}
