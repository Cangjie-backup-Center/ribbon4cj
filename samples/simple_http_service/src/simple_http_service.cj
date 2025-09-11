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

package simple_http_service

import std.argopt.ArgOpt
import std.convert.Parsable
import stdx.net.http.ServerBuilder

let DEFAULT_PORT: UInt16 = 9070
let DEFAULT_SERVICE_NAME = "SimpleHttpService"
let LONG_ARG_LIST: Array<String> = ["port=", "serviceName="]
let PORT_ARG = "--port"
let SERVICE_NAME_ARG = "--serviceName"

main(args: Array<String>): Int64 {
    if (args.size > 0) {
        println("Command line args: ${args}")
    }
    let argOpt = ArgOpt(args, "", LONG_ARG_LIST)

    var port = DEFAULT_PORT
    var serviceNameVal = DEFAULT_SERVICE_NAME
    if (let Some(argPort) <- argOpt.getArg(PORT_ARG)) {
        port = UInt16.parse(argPort)
    }

    if (let Some(argServiceName) <- argOpt.getArg(SERVICE_NAME_ARG)) {
        serviceNameVal = argServiceName
    }
    let serviceName = serviceNameVal

    println("Start SimpleHttpService ${serviceName}, listen on ${port}")
    let server = ServerBuilder().addr("127.0.0.1").port(port).build()
    server.distributor.register("/index", {httpContext => httpContext.responseBuilder.body(serviceName)})
    server.serve()

    return 0
}
