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
 * 用于统计请求响应的平均时间
 *
 * @author yangfuping
 */
public class StatisDataDistribution <: ToString {
    private var numValues: Int64 = 0
    private var sumValues: Float64 = 0.0
    private var sumSquareValues: Float64 = 0.0
    private var minValue: Float64 = 0.0
    private var maxValue: Float64 = 0.0
    private var lastAverage: Float64 = -1.0

    public func noteValue(value: Float64) {
        numValues++
        sumValues += value
        sumSquareValues += value * value
        if (numValues == 1) {
            minValue = value
            maxValue = value
        } else if (value < minValue) {
            minValue = value
        } else if (value > maxValue) {
            maxValue = value
        }
    }

    public func getNumValues() {
        return numValues
    }

    public func getAverage() {
        if (numValues < 1) {
            if (lastAverage > 0.0) {
                return lastAverage
            }

            return 0.0;
        } else {
            return sumValues / Float64(numValues)
        }
    }

    public func getMin() {
        return minValue
    }

    public func getMax() {
        return maxValue
    }

    public func clear() {
        lastAverage = getAverage()

        numValues = 0
        sumValues = 0.0
        sumSquareValues = 0.0
        minValue = 0.0
        maxValue = 0.0
    }

    public func toString() {
        let buidler = StringBuilder()
        buidler.append("{Distribution: ")
        buidler.append("numValues: ${numValues}, ")
        buidler.append("minValue: ${minValue}, ")
        buidler.append("maxValue: ${maxValue}, ")
        buidler.append("averageValue: ${getAverage()}")
        return buidler.toString()
    }
}
