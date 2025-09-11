package apollo_client

import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.apollo.*
import ribbon4cj.loadbalancer.*
import std.convert.*
import std.collection.*
import std.reflect.*
import std.time.*
import std.sync.*

main() {
    // apollo配置中心的服务地址 
    let configServerUrl = "http://localhost:8080"
    // appId： apollo配置中心对应的APP
    let appId = "MyGroupService"
    // cluster：apollo配置中心对应的集群
    let cluster = "default"
    // namespace：apollo配置中心对应的命名空间
    let namespace = "application"
    // label: 灰度发布配置对应的标签
    let label = "gray-label"
    let appolloClient = ApolloClient(configServerUrl, appId, cluster: cluster, namespace: namespace)
    appolloClient.trace = true

    var jsonObject = appolloClient.getJsonConfigs()

    let map = appolloClient.getPropertiesConfigs()

    let noCacheClient = ApolloClientNoCache(configServerUrl, appId, cluster: cluster, namespace: namespace)
    noCacheClient.trace = true

    jsonObject = noCacheClient.getJsonConfigs()

    let noCacheClient2 = ApolloClientNoCache(configServerUrl, appId, cluster: cluster, namespace: namespace)
    noCacheClient2.label = label
    noCacheClient2.trace = true

    jsonObject = noCacheClient2.getJsonConfigs()
    return
}
