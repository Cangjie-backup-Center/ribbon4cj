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

package macro_lb_client

import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.macros.*
import ribbon4cj.loadbalancer.*
import std.sync.AtomicOptionReference
import std.sync.Mutex
import std.collection.ArrayList
import std.console.Console
import stdx.net.http.Client
import stdx.net.http.ClientBuilder
import stdx.net.http.HttpHeaders
import stdx.net.http.HttpRequest
import stdx.net.http.HttpRequestBuilder
import stdx.net.http.HttpResponse
import stdx.net.http.HttpStatusCode
import stdx.net.http.Protocol

let loadBalancerRef = AtomicOptionReference<BaseLoadBalancer>()
let mutex = Mutex()

main(args: Array<String>): Int64 {
    let running = AtomicBool(true)
    println("Start RandRibbon LoadBalancer client, press any key to stop.")
    spawn {
        Console.stdIn.read()
        running.store(false)
    }

    let response = @LbRequest[lbProvider = "myLoadBalancerProvider", reqHandler = "myRequestHanlder"]()
    if (let Some(httpResponse) <- (response as DefaultHttpResponse)) {
        let content = httpResponse.getBodyContent()
        println(content)

        sleep(Duration.millisecond * 500)
    }

    while (running.load()) {
        let lbFuncResponse = myLbRequest()
        if (let Some(httpResponse) <- (lbFuncResponse as DefaultHttpResponse)) {
            let content = httpResponse.getBodyContent()
            println(content)

            sleep(Duration.millisecond * 500)
        }
    }

    println("Stop RandRibbon LoadBalancer client.")
    return 0
}

@LbRequestFunc[lbProvider = "myLoadBalancerProvider", reqHandler = "myRequestHanlder"]
public func myLbRequest(): LoadBalancerResponse {
    throw Exception()
}

public func myLoadBalancerProvider(): LoadBalancer {
    if (let Some(ref) <- loadBalancerRef.load()) {
        return ref
    }

    synchronized(mutex) {
        if (let Some(ref) <- loadBalancerRef.load()) {
            return ref
        } else {
            let loadBalancer = BaseLoadBalancer()
            loadBalancer.rule = RandRibbonRule()
            let pingUrl = PingUrl()
            pingUrl.pingAppendString = "index"
            loadBalancer.pingServer = pingUrl
            loadBalancer.healthCheckDuration = Duration.second * 30
            loadBalancer.maxTotalPingDuration = Duration.second * 10
            let serverInstances = ArrayList<ServerInstance>()
            serverInstances.add(ServerInstance("127.0.0.1", 9070))
            serverInstances.add(ServerInstance("127.0.0.1", 9071))
            serverInstances.add(ServerInstance("127.0.0.1", 9072))
            serverInstances.add(ServerInstance("127.0.0.1", 9073))
            serverInstances.add(ServerInstance("127.0.0.1", 9074))
            serverInstances.add(ServerInstance("127.0.0.1", 9075))
            serverInstances.add(ServerInstance("127.0.0.1", 9076))
            serverInstances.add(ServerInstance("127.0.0.1", 9077))
            serverInstances.add(ServerInstance("127.0.0.1", 9078))
            serverInstances.add(ServerInstance("127.0.0.1", 9079))
            loadBalancer.setServerList(serverInstances)
            loadBalancer.initialize()

            loadBalancerRef.store(loadBalancer)
            return loadBalancer
        }
    }
}

public func myRequestHanlder(instance: ServerInstance): LoadBalancerResponse {
    let builder = HttpRequestBuilder()
    builder.method("GET")

    builder.body("")
    builder.readTimeout(Duration.second * 30)
    builder.writeTimeout(Duration.second * 30)

    var hostAndPort = instance.getHost()
    if (let Some(port) <- instance.getPort()) {
        hostAndPort = hostAndPort + ":" + port.toString()
    }

    let url = "http://${hostAndPort}/index"
    builder.url(url)
    let httpRequest = builder.build()
    let client = ClientBuilder().build()
    let httpResponse = client.send(httpRequest)
    return DefaultHttpResponse(client, httpResponse)
}
