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

package multi_http_service

import std.argopt.ArgOpt
import std.collection.HashMap
import std.collection.HashSet
import std.console.Console
import std.convert.Parsable
import std.fs.*
import stdx.log.*
import stdx.logger.*
import stdx.net.http.ServerBuilder
import stdx.net.http.Server

let DEFAULT_START_PORT: UInt16 = 9070
let DEFAULT_SERVER_NUMBER: Int64 = 10
let DEFAULT_SERVICE_NAME = "SimpleService"
let LONG_ARG_LIST: Array<String> = ["startPort=", "serverNumber=", "serviceName="]
let START_PORT_ARG = "--startPort"
let SERVER_NUMBER_ARG = "--serverNumber"
let allServices = HashMap<UInt16, Server>()

main(args: Array<String>): Int64 {
    if (args.size > 0) {
        println("Command line args: ${args}")
    }
    let argOpt = ArgOpt(args, "", LONG_ARG_LIST)

    var startPort = DEFAULT_START_PORT
    if (let Some(argStartPort) <- argOpt.getArg(START_PORT_ARG)) {
        startPort = UInt16.parse(argStartPort)
    }

    var serverNumber = DEFAULT_SERVER_NUMBER
    if (let Some(argServerNumber) <- argOpt.getArg(SERVER_NUMBER_ARG)) {
        serverNumber = Int64.parse(argServerNumber)
    }

    let path = Path("httpserver.log")
    let logFile = File(path, OpenMode.ReadWrite)
    let logger = SimpleLogger(logFile)
    logger.level = LogLevel.INFO

    for (i in 0..serverNumber) {
        let port = startPort + UInt16(i)
        let serviceName = DEFAULT_SERVICE_NAME + port.toString()
        spawn {
            println("Start HttpService ${serviceName}, listen on ${port}")
            let server = ServerBuilder().logger(logger).addr("0.0.0.0").port(port).build()
            server
                .distributor
                .register(
                    "/index",
                    {
                        httpContext =>
                        sleep(Duration.millisecond * 50 * (i - 0 + 1))
                        httpContext.responseBuilder.body(serviceName)
                    }
                )
            allServices.add(port, server)
            server.serve()
        }

        sleep(Duration.millisecond * 50)
    }

    println("Start all SimpleHttpService.")
    var runing = true
    while (runing) {
        println(
            "Enter \"start port [sleepTimeInMills]\" command to start a httpservice, like \"start 9070\" or \"start 9070 100\", ")
        println(" enter \"stop port\" command to stop a httpservice, like \"stop 9070\": ")
        if (let Some(readLine) <- Console.stdIn.readln()) {
            var line = readLine.trimAscii()
            let commands = line.split(" ")
            if (commands.size >= 2) {
                let action = commands[0]
                let port = UInt16.parse(commands[1])
                let sleepDuration = getSleepTime(commands)

                match (action) {
                    case "start" =>
                        let serviceName = DEFAULT_SERVICE_NAME + port.toString()
                        if (allServices.get(port).isNone()) {
                            spawn {
                                println("Start HttpService ${serviceName}, listen on ${port}")
                                let server = ServerBuilder().logger(logger).addr("0.0.0.0").port(port).build()
                                server
                                    .distributor
                                    .register(
                                        "/index",
                                        {
                                            httpContext =>
                                            sleep(sleepDuration)
                                            httpContext.responseBuilder.body(serviceName)
                                        }
                                    )
                                allServices.add(port, server)
                                server.serve()
                            }

                            sleep(Duration.millisecond * 50)
                        } else {
                            println("The HttpService ${serviceName} is already started.")
                        }
                    case "stop" =>
                        let serviceName = DEFAULT_SERVICE_NAME + port.toString()
                        if (let Some(server) <- allServices.remove(port)) {
                            println("Stop HttpService ${serviceName}")
                            server.close()
                        } else {
                            println("The HttpService ${serviceName} is not started.")
                        }

                    case _ => {=>}
                }
            }
        }
    }

    return 0
}

func getSleepTime(commands: Array<String>): Duration {
    if (commands.size >= 3) {
        let sleepTime = Int64.parse(commands[2])
        if (sleepTime > 0) {
            return Duration.millisecond * sleepTime
        }
    }

    return Duration.millisecond * 50
}
