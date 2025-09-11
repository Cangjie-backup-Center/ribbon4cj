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
 * 动态实例列表的LoadBalancer实现
 * 
 * @author yangfuping
 *
 */
public open class DynamicServerListLoadBalancer <: BaseLoadBalancer {
    protected static let logger = LoggerFactory.getLogger("ribbon4cj")

    private var _serverList: ServerList

    private var _filter: ServerListFilter

    private var _serverListUpdater: ServerListUpdater

    public init(serverList: ServerList, filter: ServerListFilter, serverListUpdater: ServerListUpdater) {
        this._serverList = serverList
        this._filter = filter
        this._serverListUpdater = serverListUpdater
    }

    public prop serverList: ServerList {
        get() {
            return this._serverList
        }
    }

    public prop filter: ServerListFilter {
        get() {
            return this._filter
        }
    }

    public prop serverListUpdater: ServerListUpdater {
        get() {
            return this._serverListUpdater
        }
    }

    public func enableAndInitLearnNewServersFeature() {
        logger.info("Using serverListUpdater ${TypeInfo.of(serverListUpdater).name}")
        updateListOfServers()
        serverListUpdater.start(this.updateListOfServers)
    }

    public open override func initialize() {
        enableAndInitLearnNewServersFeature()
        super.initialize()
    }

    public func updateListOfServers(): Unit {
        let updateServers = _serverList.getUpdateListOfServers()
        if (logger.isLoggable(LogLevel.DEBUG)) {
            let updateServersVal = LoadBalancerUtils.stringifyOfServers(updateServers)
            logger.debug(
                "List of Servers for LoadBalancer[${name}] obtained from Discovery client: ${updateServersVal}")
        }

        let filterServers = _filter.getFilteredListOfServers(updateServers)
        if (logger.isLoggable(LogLevel.DEBUG)) {
            let filterServersVal = LoadBalancerUtils.stringifyOfServers(filterServers)
            logger.debug(
                "Filtered List of Servers for LoadBalancer[${name}] obtained from Discovery client: ${filterServersVal}")
        }

        updateAllServerList(filterServers);
    }

    protected func updateAllServerList(updateServers: ArrayList<ServerInstance>) {
        for (server in updateServers) {
            // set so that clients can start using these
            // servers right away instead
            // of having to wait out the ping cycle.
            server.setAlive(true)
        }

        let allServers = this.getAllServers()
        if (needUpdateServer(allServers, updateServers)) {
            this.setServerList(updateServers)
            logger.info("Update LoadBalancer[${name}]'s serverlist to: ${updateServers}")
        }

        this.forceQuickPing()
    }

    private func needUpdateServer(allServers: ArrayList<ServerInstance>, updateServers: ArrayList<ServerInstance>): Bool {
        if (allServers.size != updateServers.size) {
            return true
        }

        let oldServers = allServers.clone()
        oldServers.removeIf({item => updateServers.contains(item)})

        return !oldServers.isEmpty()
    }

    public open func doClose() {
        serverListUpdater.stop()
        super.doClose()
    }
}
