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

private let LINE_SEPARATOR = '\n'
private let INDENT_STEP = "    "
private let MAX_CAUSE_DEPTH = 3

/**
 * Logger接口扩展
 *
 * @author yangfuping
 */
public interface LoggerExtendsions {
    func isLoggable(level: LogLevel): Bool

    func trace(message: String, exception: Exception): Unit

    func debug(message: String, exception: Exception): Unit

    func info(message: String, exception: Exception): Unit

    func warn(message: String, exception: Exception): Unit

    func error(message: String, exception: Exception): Unit

    func log(level: LogLevel, message: String, exception: Exception): Unit
}

/**
 * SimpleLogger扩展
 *
 * @author yangfuping
 */
extend SimpleLogger <: LoggerExtendsions {
    public func isLoggable(level: LogLevel): Bool {
        return level >= this.level
    }

    public func trace(message: String, exception: Exception): Unit {
        this.trace(formatException(message, exception))
    }

    public func debug(message: String, exception: Exception): Unit {
        this.debug(formatException(message, exception))
    }

    public func info(message: String, exception: Exception): Unit {
        this.info(formatException(message, exception))
    }

    public func warn(message: String, exception: Exception): Unit {
        this.warn(formatException(message, exception))
    }

    public func error(message: String, exception: Exception): Unit {
        this.error(formatException(message, exception))
    }

    public func log(level: LogLevel, message: String, exception: Exception): Unit {
        this.log(level, formatException(message, exception))
    }
}

public func formatException(message: String, exception: Exception): String {
    let builder = StringBuilder()
    formatException(builder, message, exception)
    return builder.toString()
}

public func formatException(builder: StringBuilder, message: String, exception: Exception) {
    builder.append(message)
    builder.append(LINE_SEPARATOR)
    builder.append(exception.toString())
    builder.append(LINE_SEPARATOR)
    builder.append("Detail stack traces:")
    builder.append(LINE_SEPARATOR)
    let traces = exception.getStackTrace()
    for (trace in traces) {
        builder.append(
            "${INDENT_STEP}at " + trace.declaringClass + "." + trace.methodName + "(" + trace.fileName + ":" +
                "${trace.lineNumber}" + ")")
        builder.append(LINE_SEPARATOR)
    }

    if (let Some(causeEmbbed) <- (exception as CauseEmbedded)) {
        if (let Some(innerCause) <- causeEmbbed.getCause()) {
            if (refEq(innerCause, exception)) {
                return
            }

            let depth = AtomicInt64(0)
            appendCause(builder, INDENT_STEP, depth, causeEmbbed)
        }
    }
}

private func appendCause(
    builder: StringBuilder,
    indent: String,
    depth: AtomicInt64,
    causeEmbbed: CauseEmbedded
): Unit {
    if (let Some(cause) <- causeEmbbed.getCause()) {
        depth.fetchAdd(1)
        if (depth.load() > MAX_CAUSE_DEPTH) {
            // 避免无限循环
            return
        }

        builder.append(LINE_SEPARATOR)
        builder.append(indent + "Cause: " + cause.toString())
        builder.append(LINE_SEPARATOR)
        builder.append("${indent}Detail stack traces:")
        builder.append(LINE_SEPARATOR)

        let traces = cause.getStackTrace()
        for (trace in traces) {
            builder.append(indent + INDENT_STEP)
            builder.append(
                "at " + trace.declaringClass + "." + trace.methodName + "(" + trace.fileName + ":" +
                    "${trace.lineNumber}" + ")")
            builder.append(LINE_SEPARATOR)
        }

        if (let Some(causeEmbbed) <- (cause as CauseEmbedded)) {
            if (let Some(innerCause) <- causeEmbbed.getCause()) {
                if (refEq(innerCause, cause)) {
                    return
                }

                appendCause(builder, indent + INDENT_STEP, depth, causeEmbbed)
            }
        }
    }
}
