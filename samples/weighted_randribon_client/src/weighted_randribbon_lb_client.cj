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

package weighted_randribon_client

import std.reflect.TypeInfo
import std.convert.Parsable
import std.collection.ArrayList
import std.console.Console
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.*
import std.sync.AtomicBool
import std.math.MathExtension
import stdx.net.http.Client
import stdx.net.http.ClientBuilder
import stdx.net.http.HttpHeaders
import stdx.net.http.HttpRequest
import stdx.net.http.HttpRequestBuilder
import stdx.net.http.HttpResponse
import stdx.net.http.HttpStatusCode
import stdx.net.http.Protocol
import stdx.log.Logger
import stdx.log.LogLevel

main() {
    //LoggerFactory.setLevel(LogLevel.DEBUG)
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
    builder.pingStrategy(SerialPingStrategy())
    builder.healthCheckDuration(Duration.second * 30)
    builder.statisDuration(Duration.second * 10)

    let rule = WeightedResponseTimeRule()
    // 每间隔5秒重新计算权重
    rule.maintainWeightDuration = Duration.second * 5
    builder.rule(rule)

    let loadBalancer = builder.build()
    let client = LoadBalancerClient(loadBalancer)

    let running = AtomicBool(true)
    println("Start RandRibbon LoadBalancer client, press any key to stop.")
    spawn {
        Console.stdIn.read()
        running.store(false)
    }

    while (running.load()) {
        let requestHint = RequestContext()
        let response = client.apply(requestHint, httpClientHanlder)
        if (let Some(httpResponse) <- (response as DefaultHttpResponse)) {
            let content = httpResponse.getBodyContent()
            println(content)

            sleep(Duration.millisecond * 500)
        }
    }

    println("Stop Weighted RandRibbon LoadBalancer client.")

    return 0
}

func httpClientHanlder(requestHint: RequestContext, instance: ServerInstance) {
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
