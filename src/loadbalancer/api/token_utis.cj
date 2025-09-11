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

import std.ast.*
import std.collection.ArrayList
import std.collection.HashMap

/**
 * 操作宏的辅助工具
 *
 * @author yangfuping
 */
public class TokenUtils {
    public static let LB_PROVIVDER = "lbProvider"
    public static let REQ_HANDLER = "reqHandler"

    public static let TRACE_MACROS = false

    /**
     * 将宏的属性转换成key=value形式存储到Map中
     *
     * 示例： 从宏表达式@LbRequest[lbProvider="MyLoadBalancer", reqHandler="MyRequestHanlder"]中提取出
     * lbProvider="MyLoadBalancer"和reqHandler="MyRequestHanlder" 放入到返回的Map中
     */
    public static func getConfigMap(attrs: Tokens): HashMap<String, String> {
        let tokenGroups: ArrayList<Tokens> = ArrayList<Tokens>()
        var current = Tokens()
        for (i in 0..attrs.size) {
            let token = attrs[i]
            match (token.kind) {
                // Split by COMMA
                case TokenKind.COMMA =>
                    tokenGroups.add(current)
                    current = Tokens()
                case _ => current.append(token)
            }
        }
        // The last group
        tokenGroups.add(current)

        let configMap = HashMap<String, String>()
        for (tokens in tokenGroups) {
            if (tokens.size == 3
                && TokenKind.IDENTIFIER == tokens[0].kind
                && TokenKind.ASSIGN == tokens[1].kind) {
                var key = tokens[0].value
                var value = tokens[2].value
                configMap.add(key, value)
            }
        }

        return configMap
    }

    public static func getMandatoryConfig(configMap: HashMap<String, String>, attribute: String): String {
        if (let Some(attrValue) <- configMap.get(attribute)) {
            return attrValue
        }

        throw Exception("The attribute ${attribute} for @LbRequest/@LbRequestFunc must be provided!")
    }
}
