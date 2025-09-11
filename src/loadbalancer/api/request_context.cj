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
 * 请求处理上下文接口API，可用于向请求处理逻辑传输数据
 *
 * @author yangfuping
 */
public interface IRequestContext {
    mut prop request: ?Any

    /**
     * 根据请求上下文信息，选出处理请求的区域标签
     *
     */
    mut prop zoneLabelChooser: ?(RequestContext) -> String

    func setAttribute(key: String, value: Any): Unit

    func getAttribute(key: String): ?Any

    /**
     * 是否接受负载均衡筛选出的当前实例
     *
     */
    func accept(instance: ServerInstance): Bool
}

/**
 * 请求处理上下文实现
 *
 * @author yangfuping
 */
public open class RequestContext <: IRequestContext {
    private var _request: ?Any = None

    /**
     * 根据请求上下文信息，选出处理请求的区域标签
     *
     */
    private var _zoneLabelChooser: ?(RequestContext) -> String = None

    let attributes = HashMap<String, Any>()

    public mut prop request: ?Any {
        get() {
            return _request
        }
        set(v) {
            this._request = v
        }
    }

    public mut prop zoneLabelChooser: ?(RequestContext) -> String {
        get() {
            return _zoneLabelChooser
        }
        set(v) {
            this._zoneLabelChooser = v
        }
    }

    public open func setAttribute(key: String, value: Any): Unit {
        attributes.add(key, value)
    }

    public open func getAttribute(key: String): ?Any {
        return attributes.get(key)
    }

    public open func accept(instance: ServerInstance): Bool {
        return true
    }
}
