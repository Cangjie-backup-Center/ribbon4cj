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

let DEFAULT_START_PORT: UInt16 = 9070
let DEFAULT_SERVER_NUMBER: Int64 = 10
let DEFAULT_SERVICE_NAME = "SimpleService"
let DEFAULT_EUREKA_HOST = "localhost"
let DEFAULT_EUREKA_PORT: UInt16 = 8761
let LONG_ARG_LIST: Array<String> = 
    ["startPort=", "serverNumber=", "serviceName=", "eurekaHost=", "eurekaPort="]
let START_PORT_ARG = "--startPort"
let SERVER_NUMBER_ARG = "--serverNumber"
let SERVICE_NAME_ARG = "--serviceName"
let EUREKA_HOST = "--eurekaHost"
let EUREKA_PORT = "--eurekaPort"
let allServices = HashMap<UInt16, MyHttpService>()
var _eurekaClient: ?EurekaClient = None
let monitor = Monitor()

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

    var serviceName = DEFAULT_SERVICE_NAME
    if (let Some(argServiceName) <- argOpt.getArg(SERVICE_NAME_ARG)) {
        serviceName = argServiceName
    }

    var eurekaHost = DEFAULT_EUREKA_HOST
    if (let Some(argEurekaHost) <- argOpt.getArg(EUREKA_HOST)) {
        eurekaHost = argEurekaHost
    }

    var eurekaPort = DEFAULT_EUREKA_PORT
    if (let Some(argEurekaPort) <- argOpt.getArg(EUREKA_PORT)) {
        eurekaPort = UInt16.parse(argEurekaPort)
    }

    let eurekaClient = getEurekaClient(eurekaHost, eurekaPort)
    let path = Path("httpserver.log")
    let logFile = File(path, OpenMode.ReadWrite)
    let httpServiceLogger = SimpleLogger(logFile)
    httpServiceLogger.level = LogLevel.INFO

    for (i in 0..serverNumber) {
        let appName = serviceName
        let port = startPort + UInt16(i)
        spawn {
            let config = MyServiceConfig()
            config.appName = appName
            config.instanceId = "${config.host}:${appName}:${port}"
            config.ipaddr = "127.0.0.1"
            config.port = port
            config.httpServiceLogger = httpServiceLogger
            let service = MyHttpService(eurekaClient, config)
            allServices.add(port, service)
            service.start()
        }

        sleep(Duration.millisecond * 50)
    }

    println("Start all SimpleHttpService.")
    var runing = true
    while (runing) {
        println("Enter \"stop/start port\" command to stop/start a httpservice, like \"stop 9070\": ")
        if (let Some(readLine) <- Console.stdIn.readln()) {
            var line = readLine.trimAscii()
            let commands = line.split(" ")
            if (commands.size == 2) {
                let action = commands[0]
                let port = UInt16.parse(commands[1])
                let appName = serviceName
                match (action) {
                    case "start" =>
                        if (allServices.get(port).isNone()) {
                            spawn {
                                let config = MyServiceConfig()
                                config.appName = appName
                                config.instanceId = "${config.host}:${appName}:${port}"
                                config.ipaddr = "127.0.0.1"
                                config.port = port
                                config.httpServiceLogger = httpServiceLogger
                                let service = MyHttpService(eurekaClient, config)
                                allServices.add(port, service)
                                service.start()
                            }

                            sleep(Duration.millisecond * 50)
                        } else {
                            println("The HttpService ${serviceName} is already started.")
                        }
                    case "stop" =>
                        let serviceName = DEFAULT_SERVICE_NAME + port.toString()
                        if (let Some(server) <- allServices.remove(port)) {
                            println("Stop HttpService ${serviceName}")
                            server.stop()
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

func getEurekaClient(eurekaHost: String, eurekaPort: UInt16): EurekaClient {
    if (let Some(eurekaClient) <- _eurekaClient) {
        return eurekaClient
    } else {
        synchronized(monitor) {
            return getOrCreateEurekaClient(eurekaHost, eurekaPort)
        }
    }
}

func getOrCreateEurekaClient(eurekaHost: String, eurekaPort: UInt16) {
    if (let Some(eurekaClient) <- _eurekaClient) {
        return eurekaClient
    } else {
        let created = EurekaClient(eurekaHost, Int64(eurekaPort))
        _eurekaClient = created
        return created
    }
}
