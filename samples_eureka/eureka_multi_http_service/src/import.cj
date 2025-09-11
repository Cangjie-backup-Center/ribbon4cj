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

internal import std.argopt.ArgOpt
internal import std.collection.HashMap
internal import std.collection.HashSet
internal import std.console.Console
internal import std.convert.Parsable
internal import std.fs.*
internal import std.sync.Monitor
internal import std.sync.Timer
internal import ribbon4cj.loadbalancer.api.*
internal import ribbon4cj.loadbalancer.eureka.*
internal import ribbon4cj.loadbalancer.*
internal import stdx.log.*
internal import stdx.logger.*
internal import stdx.net.http.ServerBuilder
internal import stdx.net.http.Server
