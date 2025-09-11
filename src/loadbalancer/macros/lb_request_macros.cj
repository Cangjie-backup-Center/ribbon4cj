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

macro package ribbon4cj.loadbalancer.macros

import std.ast.*
public import ribbon4cj.loadbalancer.api.*
public import ribbon4cj.loadbalancer.*

/**
 * 宏LbRequest的实现，在代码块中使用，会生成调用负载均衡客户端相关代码。
 *
 * 使用方式:
 *   let loadBalancerResponse = @LbRequest[lbProvider = "loadBalancerProvider", reqHandler = "requestHanlder"]()
 *
 *   其中loadBalancerProvider为签名为 "() -> LoadBalancer"的函数,
 *   例如：func loadBalancerProvider(): LoadBalancer
 *   其中loadBalancerProvider为签名为"(instance: ServerInstance) -> LoadBalancerResponse"的函数，
 *   例如：func reqHandler(instance: ServerInstance): LoadBalancerResponse
 *
 * @author yangfuping
 */
public macro LbRequest(attrs: Tokens, input: Tokens): Tokens {
    let configMap = TokenUtils.getConfigMap(attrs)
    if (TokenUtils.TRACE_MACROS) {
        println("@LbRequest's configs: " + configMap.toString())
    }

    let lbProvider = TokenUtils.getMandatoryConfig(configMap, TokenUtils.LB_PROVIVDER)
    let reqHandler = TokenUtils.getMandatoryConfig(configMap, TokenUtils.REQ_HANDLER)
    if (TokenUtils.TRACE_MACROS) {
        println("@LbRequest's lbProvider: " + lbProvider)
        println("@LbRequest's reqHandler: " + reqHandler)
    }

    /*
      宏表达式:
      let loadBalancerResponse = @LbRequest[lbProvider = "loadBalancerProvider", reqHandler = "requestHanlder"]()

      将上面的宏表达式转换为如下形式：

      let loadBalancerResponse = {=> let __loadBalancer = loadBalancerProvider()
          let __client = LoadBalancerClient(__loadBalancer)
          __client.apply(requestHanlder)
      }()
     */
    let lambaExpression = Tokens()
    // lamba表达式开始
    lambaExpression.append(Token(TokenKind.LCURL)) //{
    lambaExpression.append(Token(TokenKind.DOUBLE_ARROW)) //=>

    let applyRequestTokens = genApplyRequestTokens(lbProvider, reqHandler)
    lambaExpression.append(applyRequestTokens)
    lambaExpression.append(Token(TokenKind.NL)) // \n

    // lamba表达式结束
    lambaExpression.append(Token(TokenKind.RCURL)) //}

    // 调用lamba表达式
    lambaExpression.append(Token(TokenKind.LPAREN)) //(
    lambaExpression.append(Token(TokenKind.RPAREN)) //)

    if (TokenUtils.TRACE_MACROS) {
        println("The expression @LbRequest[${attrs.toString()}] expands as follows: \n" + lambaExpression.toString())
    }
    return lambaExpression
}

/**
 * 宏LbRequestFunc的实现， 标注在签名为"() -> LoadBalancerResponse"的函数上， 会将该函数展开为调用负载均衡客户端的函数。
 *
 * 使用方式：
 *   @LbRequestFunc[lbProvider = "loadBalancerProvider", reqHandler = "requestHanlder"]
 *   public func MyLbRequest(): LoadBalancerResponse {
 *      throw Exception()
 *   }
 *
 *   其中loadBalancerProvider为签名为 "() -> LoadBalancer"的函数,
 *   例如：func loadBalancerProvider(): LoadBalancer
 *   其中loadBalancerProvider为签名为"(instance: ServerInstance) -> LoadBalancerResponse"的函数，
 *   例如：func reqHandler(instance: ServerInstance): LoadBalancerResponse
 */
public macro LbRequestFunc(attrs: Tokens, input: Tokens): Tokens {
    let configMap = TokenUtils.getConfigMap(attrs)
    if (TokenUtils.TRACE_MACROS) {
        println("@LbRequestFunc's configs: " + configMap.toString())
    }

    let lbProvider = TokenUtils.getMandatoryConfig(configMap, TokenUtils.LB_PROVIVDER)
    let reqHandler = TokenUtils.getMandatoryConfig(configMap, TokenUtils.REQ_HANDLER)
    if (TokenUtils.TRACE_MACROS) {
        println("@LbRequestFunc's lbProvider: " + lbProvider)
        println("@LbRequestFunc's reqHandler: " + reqHandler)
    }

    try {
        /*
        宏表达式:
        @LbRequestFunc(lbProvider="loadBalancerProvider", reqHandler="requestHanlder")
        public func myLbRequest(): LoadBalancerResponse {
            throw Exception()
        }

        将上面的宏表达式转换为如下形式：
        public func myLbRequest(): LoadBalanceResponse {
            let __loadBalancer = loadBalancerProvider()
            let __client = LoadBalancerClient(__loadBalancer)
            __client.apply(requestHanlder)
        }
         */
        let funcDecl = FuncDecl(input)
        if (TokenUtils.TRACE_MACROS) {
            println("@LbRequestFunc's modifiers: " + funcDecl.modifiers.toTokens().toString())
            println("@LbRequestFunc's keyword: " + funcDecl.keyword.toTokens().toString())
            println("@LbRequestFunc's identifier: " + funcDecl.identifier.toTokens().toString())
            println("@LbRequestFunc's funcParams: " + funcDecl.funcParams.toTokens().toString())
            println("@LbRequestFunc's declType: " + funcDecl.declType.toTokens().toString())
        }

        let applyRequestTokens = genApplyRequestTokens(lbProvider, reqHandler)
        let expandFunc = quote(
            $(funcDecl.modifiers) func $(funcDecl.identifier) ($(funcDecl.funcParams)) : $(funcDecl.declType) {
                $applyRequestTokens
            }
        )

        if (TokenUtils.TRACE_MACROS) {
            println("The expression @LbRequestFunc[${attrs.toString()}] expands as follows: " + expandFunc.toString())
        }

        return expandFunc
    } catch (ex: ASTException) {
        println("Failure to expand expression @LbRequestFunc[${attrs.toString()}]")
        ex.printStackTrace()
    }

    return input
}

private func genApplyRequestTokens(lbProvider: String, reqHandler: String) {
    let tokens = Tokens()
    // let __loadBalancer = lbProvider()
    tokens.append(Token(TokenKind.LET)) //let 
    tokens.append(Token(TokenKind.IDENTIFIER, "__loadBalancer")) // __loadBalancer
    tokens.append(Token(TokenKind.ASSIGN)) //=
    tokens.append(Token(TokenKind.IDENTIFIER, lbProvider)) //lbProvider
    tokens.append(Token(TokenKind.LPAREN)) //(
    tokens.append(Token(TokenKind.RPAREN)) //)
    tokens.append(Token(TokenKind.NL)) // \n

    // let client  = LoadBalancerClient(loadBalancer)
    tokens.append(Token(TokenKind.LET)) //let 
    tokens.append(Token(TokenKind.IDENTIFIER, "__client")) // __client
    tokens.append(Token(TokenKind.ASSIGN)) //=
    tokens.append(Token(TokenKind.IDENTIFIER, "LoadBalancerClient")) //lbProvider
    tokens.append(Token(TokenKind.LPAREN)) //(
    tokens.append(Token(TokenKind.IDENTIFIER, "__loadBalancer")) //lbProvider
    tokens.append(Token(TokenKind.RPAREN)) //)
    tokens.append(Token(TokenKind.NL)) // \n

    // __client.apply(reqHandler)
    tokens.append(Token(TokenKind.IDENTIFIER, "__client")) // __client
    tokens.append(Token(TokenKind.DOT)) //.
    tokens.append(Token(TokenKind.IDENTIFIER, "apply")) // executeRequest
    tokens.append(Token(TokenKind.LPAREN)) //(
    tokens.append(Token(TokenKind.IDENTIFIER, reqHandler)) //lbProvider
    tokens.append(Token(TokenKind.RPAREN)) //)
    return tokens
}
