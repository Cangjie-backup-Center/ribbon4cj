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

package ribbon4cj.loadbalancer.api

/**
 * 服务端实例
 *
 * @author yangfuping
 *
 */
public open class ServerInstance <: Equatable<ServerInstance> & Hashable & ToString {
    // 默认区域
    public static let UNKNOWN_ZONE = "UNKNOWN"

    private let schema: ?String

    private let host: String

    private let port: ?UInt16

    private var secure = false

    //区域
    private let zone: String

    private var alive = true

    public init(schema: String, host: String, port: UInt16, zone!: String = UNKNOWN_ZONE) {
        this.schema = schema
        this.host = host
        this.port = port
        this.secure = false
        this.zone = zone
    }

    public init(host: String, port: UInt16, secure!: Bool = false, zone!: String = UNKNOWN_ZONE) {
        this.schema = None
        this.host = host
        this.port = port
        this.secure = secure
        this.zone = zone
    }

    public init(host: String, secure!: Bool = false, zone!: String = UNKNOWN_ZONE) {
        this.schema = None
        this.host = host
        this.port = None
        this.secure = secure
        this.zone = zone
    }

    public func getSchema(): ?String {
        return schema
    }

    public func getHost(): String {
        return host
    }

    public func getPort(): ?UInt16 {
        return port
    }

    public func isSecure(): Bool {
        return secure
    }

    public func getZone(): String {
        return zone
    }

    public func isAlive(): Bool {
        return alive
    }

    public func setAlive(alive: Bool): Unit {
        this.alive = alive
    }

    @OverflowWrapping
    public open func hashCode(): Int64 {
        let prime: Int64 = 37
        var hashCode = prime * if (let Some(schema) <- schema) {
            schema.hashCode()
        } else {
            1
        }

        hashCode += prime * host.hashCode()
        hashCode += prime * if (let Some(port) <- port) {
            port.hashCode()
        } else {
            1
        }

        hashCode += prime * zone.hashCode()
        return hashCode
    }

    public open operator func ==(other: ServerInstance): Bool {
        let tyepInfo = TypeInfo.of(other)
        if (tyepInfo.qualifiedName != "ribbon4cj.loadbalancer.api.ServerInstance") {
            return false
        }

        if (schema != other.schema) {
            return false
        }

        if (host != other.host) {
            return false
        }

        if (port != other.port) {
            return false
        }

        if (zone != other.zone) {
            return false
        }

        return true
    }

    public open operator func !=(other: ServerInstance): Bool {
        let tyepInfo = TypeInfo.of(other)
        if (tyepInfo.qualifiedName != "ribbon4cj.loadbalancer.api.ServerInstance") {
            return true
        }

        if (schema != other.schema) {
            return true
        }

        if (host != other.host) {
            return true
        }

        if (port != other.port) {
            return true
        }

        return false
    }

    public func toString(): String {
        let builder = StringBuilder()
        if (let Some(schema) <- schema) {
            builder.append(schema)
            builder.append("://")
        }
        builder.append(host)
        if (let Some(port) <- port) {
            builder.append(":")
            builder.append(port)
        }

        if (zone != UNKNOWN_ZONE) {
            builder.append("@")
            builder.append(zone)
        }
        return builder.toString()
    }
}
