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

package ribbon4cj.loadbalancer

/**
 * 通过连接Socket检查Server实例是否存活
 *
 * @author yangfuping
 */
public class PingSocket <: PingServer {
    private static let logger = LoggerFactory.getLogger("ribbon4cj")

    private var _pingTimeout = Duration.second * 2

    // 探活请求报文
    private var _pingMsg: ?Array<Byte> = None

    // 探活响应报文
    private var _expectedContent: ?Array<Byte> = None

    public mut prop pingTimeout: Duration {
        get() {
            return this._pingTimeout
        }
        set(v) {
            this._pingTimeout = v
        }
    }

    public mut prop pingMsg: ?Array<Byte> {
        get() {
            return this._pingMsg
        }
        set(v) {
            this._pingMsg = v
        }
    }

    public mut prop expectedContent: ?Array<Byte> {
        get() {
            return this._expectedContent
        }
        set(v) {
            this._expectedContent = v
        }
    }

    public func isAlive(instance: ServerInstance, policy: PingServerPolicy): Bool {
        var port: UInt16 = 80
        if (let Some(instancePort) <- instance.getPort()) {
            port = instancePort
        }

        let socketAddress = IPSocketAddress(instance.getHost(), port)
        try (socket = TcpSocket(socketAddress)) {
            socket.readTimeout = _pingTimeout
            socket.writeTimeout = _pingTimeout
            socket.connect(timeout: _pingTimeout)

            if (let Some(pingMsg) <- _pingMsg) {
                socket.write(pingMsg)
                socket.flush()
            }

            if (let Some(expectedContent) <- expectedContent) {
                let content = readResponse(socket, expectedContent.size)
                return arrayEquals(expectedContent, content)
            }

            return true
        } catch (ex: Exception) {
            if (policy.logPingResult) {
                logger.warn("Failure to ping server instance: ${instance}, error: ${ex.message}")
            }
        }

        return false
    }

    private func readResponse(socket: TcpSocket, size: Int64): Array<Byte> {
        let buffer = Array<Byte>(size, repeat: 0)
        var totalRedCount = 0
        // 循环多次，直到读取到需要的数据
        while (totalRedCount < size) {
            let slice = buffer[totalRedCount..size]
            let readCount = socket.read(slice)

            if (readCount == -1) {
                throw IOException("EOF encounted")
            }
            totalRedCount = totalRedCount + readCount
        }

        return buffer
    }

    private func arrayEquals(expectedContent: Array<Byte>, content: Array<Byte>): Bool {
        if (expectedContent.size != content.size) {
            return false
        }

        for (i in 0..expectedContent.size) {
            if (expectedContent[i] != content[i]) {
                return false
            }
        }

        return true
    }
}
