# Ribbon4cj：仓颉语言实现的微服务客户端负载均衡器

<p align="center">
<img alt="" src="./docs/images/build-pass-brightgreen.svg" style="display: inline-block;" />
<img alt="" src="./docs/images/cjcov-NA-brightgreen.svg" style="display: inline-block;" />
<img alt="" src="./docs/images/project-open-brightgreen.svg" style="display: inline-block;" />
</p>

## <img alt="" src="./docs/images/readme-icon-introduction.png" style="display: inline-block;" width=3%/> 1 介绍

仓颉原生微服务客户端负载均衡器。已适配仓颉1.0.0 LTS版本 <br>

API设计参考如下项目： <br>
https://github.com/Netflix/ribbon

### 1.1 特性

1. 支持随机/轮询/基于响应时间为权重的轮询算法
2. 支持编程式客户端和基于宏的声明式客户端
3. 支持健康检查和故障隔离
4. 支持动态负载均衡列表，支持Apollo/Eureka注册中心
5. 内置区域感知的负载均衡器实现
6. 内置拦截器支持，易于接入熔断限流等拦截器
7. 内置HTTP请求负载均衡支持，易于接入其他RPC框架
8. 丰富的示例程序

### 1.2 工程目录结构

工程目录结构<br>

```shell
|---samples         通用负载均衡算法的示例程序
|---samples_apollo  接入Apollo配置中心的示例程序
|---samples_eureka  接入Eureka配置中心的示例程序
|---src             客户端负载均衡器的源码目录
    |---loadbalancer      负载均衡算法和负载均衡器实现
          |---api         API接口定义
          |---apollo      基于Apollo配置中心的动态负载均衡列表实现
          |---eureka      基于Eureka配置中心的动态负载均衡列表实现
          |---macros      宏定义，声明式客户端实现
|---README.md
```

### 1.3 编译

因‘Ribbon4cj客户端负载均衡器’依赖了cangjie-stdx扩展库，需要配置环境变量CANGJIE_STDX_PATH来指定stdx扩展包的路径。

 Windows X64平台环境变量设置示例：

```shell
SET CANGJIE_STDX_PATH=D:\cangjie-stdx-windows-x64-1.0.0.1\windows_x86_64_llvm\dynamic\stdx
SET PATH=%CANGJIE_STDX_PATH%;%PATH%
```

 Linux X64平台环境变量设置示例：

```shell
export CANGJIE_STDX_PATH= /opt/cangjie-stdx-windows-x64-1.0.0.1/linux_x86_64_llvm/dynamic/stdx
export LD_LIBRARY_PATH=$CANGJIE_STDX_PATH:$LD_LIBRARY_PATH
```

清理工程，在工程根目录下运行：<br>
`$> cjpm clean`

编译工程，在工程根目录下运行：<br>
`$> cjpm build`

编译的库位于如下目录：<br>
`target/release/ribbon4cj/`<br>

### 1.4 引入‘Ribbon4cj客户端负载均衡器’作为依赖库

通过源码方式引入依赖和通过动态库方式引入依赖，根据需要任选一种即可。

#### 1.4.1 通过源码方式引入‘Ribbon4cj客户端负载均衡器’依赖

在项目的cjpm.toml中添加dependencies引入ribbon4cj依赖：

```
[dependencies]
  ribbon4cj = {git = "https://gitcode.com/Cangjie-TPC/ribbon4cj.git", branch = "master", version = "1.0.0"}
```

#### 1.4.2 通过动态库的方式引入‘Ribbon4cj客户端负载均衡器’依赖

在工程的cjpm.toml中添加平台对应的二进制依赖：

```
[target]
    [target.x86_64-unknown-linux-gnu]
        [target.x86_64-unknown-linux-gnu.bin-dependencies]
            path-option = ["${CANGJIE_STDX_PATH}", "${path_to_ribbon4cj}/target/release/ribbon4cj/"]
    [target.aarch64-unknown-linux-gnu]
        [target.aarch64-unknown-linux-gnu.bin-dependencies]
            path-option = ["${CANGJIE_STDX_PATH}", "${path_to_ribbon4cj}/target/release/ribbon4cj/"]
    [target.x86_64-apple-darwin]
        [target.x86_64-apple-darwin.bin-dependencies]
            path-option = ["${CANGJIE_STDX_PATH}", "${path_to_ribbon4cj}/target/release/ribbon4cj/"]
    [target.target.aarch64-apple-darwin]
        [target.aarch64-apple-darwin.bin-dependencies]
            path-option = ["${CANGJIE_STDX_PATH}", "${path_to_ribbon4cj}/target/release/ribbon4cj/"]
    [target.x86_64-w64-mingw32]
        [target.x86_64-w64-mingw32.bin-dependencies]
            path-option = ["${CANGJIE_STDX_PATH}", "${path_to_ribbon4cj}/target/release/ribbon4cj/"]
```

### 1.5 运行示例程序

运行通用负载均衡算法的示例程序， 参考samples目录下各个子工程的README

运行支持Apollo配置中心的负载均衡器，参考samples_apollo目录下各个子工程的README

运行支持Eureka配置中心的负载均衡器，参考samples_erureka目录下各个子工程的README

## <img alt="" src="./docs/images/readme-icon-framework.png" style="display: inline-block;" width=3%/> 2 架构
Ribbon4cj客户端负载均衡器的架构图如下：<br>
![Local Image](./docs/images/ribbon4cj_lb_arch.png)

Ribbon4cj客户端负载均衡器的关键组件：<br>
![Local Image](./docs/images/ribbon4cj_lb_component.png)


## <img alt="" src="./docs/images/readme-icon-compile.png" style="display: inline-block;" width=3%/> 3 使用说明

### 3.1 BaseLoadBalancer——常规负载均衡器

可以通过如下方式来创建BaseLoadBalancer：

```cangjie
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.*
import std.collection.*

func getLoadBalancer(): LoadBalancer {
    let loadBalancer = BaseLoadBalancer()
    // 设置负载均衡地址列表
    let serverInstances = ArrayList<ServerInstance>()
    serverInstances.add(ServerInstance("127.0.0.1", 9070))
    serverInstances.add(ServerInstance("127.0.0.1", 9071))
    serverInstances.add(ServerInstance("127.0.0.1", 9072))
    loadBalancer.setServerList(serverInstances)

    // 设置探活的方式，Ping URL地址
    let pingUrl = PingUrl()
    pingUrl.pingAppendString = "index"
    loadBalancer.pingServer = pingUrl
    // 设置探活策略，串行方式
    loadBalancer.pingStrategy = SerialPingStrategy()
    // 设置健康检查周期
    loadBalancer.healthCheckDuration = Duration.second * 30
    // 设置负载均衡规则
    let rule = RandRibbonRule()
    loadBalancer.rule = rule

    // 初始化
    loadBalancer.initialize()
    return loadBalancer
}
```

也可以通过LoadBalancerBuilder来创建BaseLoadBalancer，示例代码如下：

```cangjie
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.*

func getLoadBalancer(): LoadBalancer {
    let builder = LoadBalancerBuilder.builder()
    // 设置负载均衡地址列表
    builder.addServerInstance(ServerInstance("127.0.0.1", 9070))
    builder.addServerInstance(ServerInstance("127.0.0.1", 9071))
    builder.addServerInstance(ServerInstance("127.0.0.1", 9072))

    // 设置探活的方式，探测URL地址
    let pingUrl = PingUrl()
    pingUrl.pingAppendString = "index"
    builder.pingServer(pingUrl)
    // 设置探活策略，串行方式
    builder.pingStrategy(SerialPingStrategy())
    // 设置健康检查周期
    builder.healthCheckDuration(Duration.second * 30)
    // 设置负载均衡规则
    let rule = RandRibbonRule()
    builder.rule(rule)

    let loadBalancer = builder.build()
    return loadBalancer
}
```

### 3.2 DynamicServerListLoadBalancer——动态实例列表负载均衡器

#### 3.2.1 从Apollo配置中心获取实例列表的动态实例列表负载均衡器

创建从Apollo配置中心获取实例列表的DynamicServerListLoadBalancer的示例代码如下：

```cangjie
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.apollo.*
import ribbon4cj.loadbalancer.*

func getApolloDynamicLoadBalancer(): LoadBalancer {
    // Apollo相关配置
    let configServerUrl = "http://localhost:8080" //服务地址
    let appId = "MyGroupService" // APP ID
    let cluster = "default" // 集群
    let namespace = "application" // 命名空间

    // 创建Apollo客户端
    let apolloClient = ApolloClientNoCache(configServerUrl, appId, cluster: cluster, namespace: namespace)
    // 灰度标签，不使用灰度可以不设置
    apolloClient.label = "grayLabel"

    // 基于Apollo配置中心的动态实例列表，实例列表配置的key为MyServerList，配置需要为JSON格式
    let serverList = ApolloDiscoveryServerList(apolloClient, "MyServerList")
    // 定期拉取并更新实例列表的更新器，延迟3秒执行，每间隔5秒拉取一次新的实例列表
    let serverListUpdater = PollingServerListUpdater(Duration.second * 3, Duration.second * 5)

    // 创建并初始化动态实例列表的负载均衡器
    let dynamicBalancer = DynamicServerListLoadBalancer(serverList, DummyServerListFilter(), serverListUpdater)
    let pingUrl = PingUrl()
    pingUrl.pingAppendString = "index"
    dynamicBalancer.pingServer = pingUrl
    dynamicBalancer.pingStrategy = SerialPingStrategy()
    dynamicBalancer.healthCheckDuration = Duration.second * 30
    dynamicBalancer.rule = RandomRule()
    dynamicBalancer.initialize()

    return dynamicBalancer
}
```

也可以通过DynamicLoadBalancerBuilder来创建从Apollo配置中心获取实例列表的DynamicServerListLoadBalancer，示例代码如下：

```cangjie
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.apollo.*
import ribbon4cj.loadbalancer.*

func getApolloDynamicLoadBalancer(): LoadBalancer {
    // Apollo相关配置
    let configServerUrl = "http://localhost:8080" //服务地址
    let appId = "MyGroupService" // APP ID
    let cluster = "default" // 集群
    let namespace = "application" // 命名空间

    // 创建Apollo客户端
    let apolloClient = ApolloClientNoCache(configServerUrl, appId, cluster: cluster, namespace: namespace)
    // 灰度标签，不使用灰度可以不设置
    apolloClient.label = "grayLabel"

    let builder = DynamicLoadBalancerBuilder.builder()

    // 基于Apollo配置中心的动态实例列表，实例列表配置的key为MyServerList，配置需要为JSON格式
    let serverList = ApolloDiscoveryServerList(apolloClient, "MyServerList")
    builder.serverList(serverList)

    // 定期拉取并更新实例列表的更新器，延迟3秒执行，每间隔5秒拉取一次新的实例列表
    let serverListUpdater = PollingServerListUpdater(Duration.second * 3, Duration.second * 5)
    builder.serverListUpdater(serverListUpdater)

    // 实例列表过滤器
    builder.serverListFilter(DummyServerListFilter())

    // 设置探活的方式，Ping URL地址
    let pingUrl = PingUrl()
    pingUrl.pingAppendString = "index"
    builder.pingServer(pingUrl)
    builder.pingStrategy(SerialPingStrategy())
    builder.healthCheckDuration(Duration.second * 30)
    let rule = RandomRule()
    builder.rule(rule)

    let loadBalancer = builder.build()
    return loadBalancer
}
```

#### 3.2.2 从Eureka配置中心获取实例列表的动态实例列表负载均衡器

创建从Eureka配置中心获取实例列表的动态实例列表DynamicServerListLoadBalancer的示例代码如下：

```cangjie
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.eureka.*
import ribbon4cj.loadbalancer.*

func getEurekaDynamicLoadBalancer(): LoadBalancer {
    // 基于Eureka配置中心的动态实例列表
    let eurekaClient = EurekaClient("localhost", 8761)
    let serverList = EurekaDiscoveryServerList(eurekaClient, "SimpleService")

    // 定期拉取并更新实例列表的更新器，延迟3秒执行，每间隔5秒拉取一次新的实例列表
    let serverListUpdater = PollingServerListUpdater(Duration.second * 3, Duration.second * 5)

    // 创建并初始化动态实例列表的负载均衡器
    let dynamicBalancer = DynamicServerListLoadBalancer(serverList, DummyServerListFilter(), serverListUpdater)
    let pingUrl = PingUrl()
    pingUrl.pingAppendString = "index"
    dynamicBalancer.pingServer = pingUrl
    dynamicBalancer.pingStrategy = SerialPingStrategy()
    dynamicBalancer.healthCheckDuration = Duration.second * 30
    dynamicBalancer.rule = WeightedResponseTimeRule()
    dynamicBalancer.initialize()
    return dynamicBalancer
}
```

也可以通过DynamicLoadBalancerBuilder来创建从Eureka配置中心获取实例列表的DynamicServerListLoadBalancer。

#### 3.2.3 自行扩展实现动态实例列表

对于非Apollo/Eureka的注册中心，可以自行扩展实现ribbon4cj.loadbalancer.api.ServerList接口来完成动态负载均衡实例列表的获取，需要实现如下两个方法：

```cangjie
    // 获取初始的负载均衡实例列表
    func getInitialListOfServers(): ArrayList<ServerInstance>

    // 获取更新的负载均衡实例列表
    func getUpdateListOfServers(): ArrayList<ServerInstance>
```

### 3.3 ZoneAwareLoadBalancer——区域感知负载均衡器

ZoneAwareLoadBalancer继承DynamicLoadBalancerBuilder，支持动态的实例列表，也支持静态的实例列表（FixedServerList）。

创建ZoneAwareLoadBalancerBuilder的示例代码如下：

```cangjie
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.*
import std.collection.*

func getZoneAwareLoadBalancer(): LoadBalancer {
    // 设置负载均衡地址列表
    let serverInstances = ArrayList<ServerInstance>()
    serverInstances.add(ServerInstance("127.0.0.1", 9070, zone: "zone1"))
    serverInstances.add(ServerInstance("127.0.0.1", 9071, zone: "zone1"))
    serverInstances.add(ServerInstance("127.0.0.1", 9072, zone: "zone1"))
    serverInstances.add(ServerInstance("127.0.0.1", 9073, zone: "zone2"))
    serverInstances.add(ServerInstance("127.0.0.1", 9074, zone: "zone2"))
    serverInstances.add(ServerInstance("127.0.0.1", 9075, zone: "zone2"))
    serverInstances.add(ServerInstance("127.0.0.1", 9076, zone: "zone3"))
    serverInstances.add(ServerInstance("127.0.0.1", 9077, zone: "zone3"))
    serverInstances.add(ServerInstance("127.0.0.1", 9078, zone: "zone3"))
    let fixedServerList = FixedServerList(serverInstances)

    // 创建并初始化支持区域感知的负载均衡器
    let loadBalancer = ZoneAwareLoadBalancer(fixedServerList, DummyServerListFilter(), DummyServerListUpdater())
    loadBalancer.rule = RandRibbonRule()
    let pingUrl = PingUrl()
    pingUrl.pingAppendString = "index"
    loadBalancer.pingStrategy = SerialPingStrategy()
    loadBalancer.pingServer = pingUrl
    loadBalancer.healthCheckDuration = Duration.second * 30
    loadBalancer.maxTotalPingDuration = Duration.second * 10
    loadBalancer.initialize()

    return loadBalancer
}
```

也可以通过ZoneAwareLoadBalancerBuilder来创建ZoneAwareLoadBalancer。

### 3.4 编程式负载均衡客户端的使用

负载均衡客户端LoadBalancerClient提供了如下API：

```cangjie
    // 从负载均衡实例列表中选出健康的实例，并执行请求处理逻辑: (ServerInstance)->LoadBalancerResponse
    func apply(reqHandler: (instance: ServerInstance) -> LoadBalancerResponse): LoadBalancerResponse

    // 从负载均衡实例列表中选出健康的实例，并执行请求处理逻辑: (RequestContext, ServerInstance)->LoadBalancerResponse
    func apply(
        context: RequestContext,
        reqHandler: (context: RequestContext, instance: ServerInstance) -> LoadBalancerResponse
    ): LoadBalancerResponse

    // 从负载均衡实例列表中选出健康的实例，并执行请求处理逻辑: (ServerInstance)->T
    func genericApply<T>(reqHandler: (instance: ServerInstance) -> T): T

    // 从负载均衡实例列表中选出健康的实例，并执行请求处理逻辑: (RequestContext, ServerInstance)->T
    func genericApply<T>(
        context: RequestContext,
        reqHandler: (context: RequestContext, instance: ServerInstance) -> T
    ): T

    // 从负载均衡实例列表中选出健康的实例，并执行请求处理逻辑: LoadBalancerRequest.apply(ServerInstance)
    func apply(request: LoadBalancerRequest): LoadBalancerResponse
```

下面为负载均衡客户端LoadBalancerClient的使用示例：

```cangjie
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.*
import std.collection.*
import stdx.net.http.*

main() {
    // 请求处理逻辑
    func myRequestHanlder(instance: ServerInstance): LoadBalancerResponse {
        let builder = HttpRequestBuilder()
        builder.method("GET")

        builder.body("")
        builder.readTimeout(Duration.second * 30)
        builder.writeTimeout(Duration.second * 30)

        var hostAndPort = instance.getHost()
        if (let Some(port) <- instance.getPort()) {
            hostAndPort = hostAndPort + ":" + port.toString()
        }

        let url = "http://${hostAndPort}/index"
        builder.url(url)
        let httpRequest = builder.build()
        let client = ClientBuilder().build()
        let httpResponse = client.send(httpRequest)
        return DefaultHttpResponse(client, httpResponse)
    }

    let loadBalancer = getLoadBalancer()
    // 负债均衡客户端
    let loadBalancerClient = LoadBalancerClient(loadBalancer)
    // 执行负载均衡请求
    let response = loadBalancerClient.apply(myRequestHanlder)
    if (let Some(httpResponse) <- (response as DefaultHttpResponse)) {
        let content = httpResponse.getBodyContent()
        println(content)
    }
}
```

### 3.5 声明式负载均衡客户端的使用

可以使用宏@LbRequest和@LbRequestFunc来完成LoadBalancerClient相关功能。

#### 3.5.1 @LbRequest宏

@LbRequest宏用于在代码块中创建负载均衡客户端，其使用方式如下：

```cangjie
// lbProvider指定创建LoadBalancer的函数，reqHandler指定请求处理的函数
let loadBalancerResponse = @LbRequest[lbProvider = "loadBalancerProvider", reqHandler = "requestHanlder"]()
```

编译后会将上面的宏表达式转换为如下形式：

```cangjie
let loadBalancerResponse = {=> let __loadBalancer = loadBalancerProvider()
    let __client = LoadBalancerClient(__loadBalancer)
    __client.apply(requestHanlder)
}()
```

下面为负载均衡客户端@LbRequest宏的使用示例：

```cangjie
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.macros.*
import ribbon4cj.loadbalancer.*
import std.collection.ArrayList
import std.sync.AtomicOptionReference
import std.sync.Mutex
import stdx.net.http.*

let loadBalancerRef = AtomicOptionReference<BaseLoadBalancer>()
let mutex = Mutex()

main() {
    let response = @LbRequest[lbProvider = "myLoadBalancerProvider", reqHandler = "myRequestHanlder"]()
    if (let Some(httpResponse) <- (response as DefaultHttpResponse)) {
        let content = httpResponse.getBodyContent()
        println(content)
    }
}

// 构建负债均衡器
public func myLoadBalancerProvider(): LoadBalancer {
    if (let Some(ref) <- loadBalancerRef.load()) {
        return ref
    }

    synchronized(mutex) {
        if (let Some(ref) <- loadBalancerRef.load()) {
            return ref
        } else {
            let loadBalancer = BaseLoadBalancer()
            loadBalancer.rule = RandRibbonRule()
            let pingUrl = PingUrl()
            pingUrl.pingAppendString = "index"
            loadBalancer.pingServer = pingUrl
            loadBalancer.healthCheckDuration = Duration.second * 30
            loadBalancer.maxTotalPingDuration = Duration.second * 10
            let serverInstances = ArrayList<ServerInstance>()
            serverInstances.add(ServerInstance("127.0.0.1", 9070))
            serverInstances.add(ServerInstance("127.0.0.1", 9071))
            serverInstances.add(ServerInstance("127.0.0.1", 9072))
            loadBalancer.setServerList(serverInstances)
            loadBalancer.initialize()

            loadBalancerRef.store(loadBalancer)
            return loadBalancer
        }
    }
}

// 请求处理逻辑
public func myRequestHanlder(instance: ServerInstance): LoadBalancerResponse {
    let builder = HttpRequestBuilder()
    builder.method("GET")

    builder.body("")
    builder.readTimeout(Duration.second * 30)
    builder.writeTimeout(Duration.second * 30)

    var hostAndPort = instance.getHost()
    if (let Some(port) <- instance.getPort()) {
        hostAndPort = hostAndPort + ":" + port.toString()
    }

    let url = "http://${hostAndPort}/index"
    builder.url(url)
    let httpRequest = builder.build()
    let client = ClientBuilder().build()
    let httpResponse = client.send(httpRequest)
    return DefaultHttpResponse(client, httpResponse)
}
```

#### 3.5.2 @LbRequestFunc宏

@LbRequestFunc宏标注在函数签名上，用于将函数的执行逻辑转换为调用负载均衡客户端的相关逻辑，其使用方式如下：

```cangjie
// lbProvider指定创建LoadBalancer的函数，reqHandler指定请求处理的函数
@LbRequestFunc[lbProvider = "myLoadBalancerProvider", reqHandler = "myRequestHanlder"]
public func myLbRequest(): LoadBalancerResponse {
    throw Exception()
}
```

编译后会将上面的宏表达式转换为如下形式：

```cangjie
public func myLbRequest(): LoadBalanceResponse {
    let __loadBalancer = loadBalancerProvider()
    let __client = LoadBalancerClient(__loadBalancer)
    __client.apply(requestHanlder)
}
```

下面为负载均衡客户端@LbRequestFunc宏的使用示例：

```cangjie
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.macros.*
import ribbon4cj.loadbalancer.*
import std.collection.ArrayList
import std.sync.AtomicOptionReference
import std.sync.Mutex
import stdx.net.http.*

main() {
    let lbFuncResponse = myLbRequest()
    if (let Some(httpResponse) <- (lbFuncResponse as DefaultHttpResponse)) {
        let content = httpResponse.getBodyContent()
        println(content)
    }
}

@LbRequestFunc[lbProvider = "myLoadBalancerProvider", reqHandler = "myRequestHanlder"]
public func myLbRequest(): LoadBalancerResponse {
    throw Exception()
}

// myLoadBalancerProvider函数和myRequestHanlder函数省略，参考 3.5.1
```

### 3.6 支持的负载均衡算法

- 随机负载均衡算法：RandomRule

- 轮询负载均衡算法：RandRibbonRule
  RandRibbonRule支持以下配置参数：

| 参数           | 说明          |
| ------------ | ----------- |
| maxRetryNums | 选择实例的最大重试次数 |

- 基于响应时间作为权重的轮询负载均衡算法： WeightedResponseTimeRule
  WeightedResponseTimeRule支持以下配置参数：

| 参数                     | 说明          |
| ---------------------- | ----------- |
| maxRetryNums           | 选择实例的最大重试次数 |
| maintainWeightDuration | 维护权重的时间间隔   |

### 3.7 请求重试

ribbon4cj.loadbalancer.api.RetryHandler接口定义了与请求重试相关的处理逻辑, 该接口的默认实现为DefaultRetryHandler。

| 接口/函数                     | 说明             | DefaultRetryHandler默认实现 |
| ------------------------- | -------------- | ----------------------- |
| isRetriableException      | 是否为可重试的异常      |                         |
| getMaxRetriesOnSameServer | 在同一个实例上的最大重试次数 | 0                       |
| getMaxRetriesOnNextServer | 在多个实例上的最大重试次数  | 10                      |

可以自行实现RetryHandler接口，定义请求重试相关逻辑。

### 3.8 支持的探活策略

目前内置了如下两种探活策略：

- 串行探活策略：SerialPingStrategy
  单线程，传销方式探活负载均衡的实例列表
- 并行探活策略：ParallelPingStrategy
  多线程，并行方式探活负载均衡的实例列表

可以自行扩展实现ribbon4cj.loadbalancer.api.PingStrategy接口，实现其他方式的探活策略

### 3.9 支持的探活方式

目前内置了如下两种探活方式：

- 探测URL：PingUrl
- 探测Socket端口：PingSocket

可以自行扩展实现ribbon4cj.loadbalancer.api.PingServer接口，实现探活相关逻辑

### 3.10 拦截器的使用

需要在请求处理前后添加拦截器相关逻辑，可以实现ribbon4cj.loadbalancer.api.LoadBalancerInterceptor接口，并调用LoadBalancer的addInterceptor方法将拦截器添加到负载均衡客户端中。

处理请求之前会依次调用拦截器列表中LoadBalancerInterceptor的preInvoke方法，请求处理结束之后会按照倒序方式依次调用拦截器列表中LoadBalancerInterceptor的postInvoke方法。可以在LoadBalancerInterceptorContext记录请求相关的数据，负载均衡客户端会为每个请求创建一个LoadBalancerInterceptorContext。

LoadBalancerInterceptor接口的定义如下：

```cangjie
public interface LoadBalancerInterceptor {

    func preInvoke(interceptorContext: LoadBalancerInterceptorContext): Unit

    func postInvoke(interceptorContext: LoadBalancerInterceptorContext): Unit
}
```

### 3.11 HTTP请求的负载均衡

可以使用内置的DefaultHttpReqeust类来完成HTTP请求的负载均衡，返回的请求响应封装在DefaultHttpResponse中。也可以参考"3.13 接入其他RPC框架"中的方式。

下面为使用DefaultHttpReqeust执行HTTP请求的负载均衡的示例：

```cangjie
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.*
import std.collection.*

main() {
    let loadBalancer = getLoadBalancer()
    // 负债均衡客户端
    let loadBalancerClient = LoadBalancerClient(loadBalancer)
    // 执行负载均衡请求, IP地址和端口会替换成负载均规则选出的对应实例的
    let request = DefaultHttpRequest("http", "127.0.0.1", 9070, "/index", "GET")
    let response = loadBalancerClient.apply(request)
    if (let Some(httpResponse) <- (response as DefaultHttpResponse)) {
        let content = httpResponse.getBodyContent()
        println(content)
    }
}
```

### 3.12 Silo框架REST请求的负载均衡

可以通过在(ServerInstance)->LoadBalancerResponse函数中修改RestfulOptions的地址和端口，来对Silo框架的REST请求进行客户端负载均衡。

下面为对Silo框架的REST请求进行负载均衡的示例：

```cangjie
import ribbon4cj.loadbalancer.api.*
import ribbon4cj.loadbalancer.*
import std.collection.*
import stdx.net.http.*
import stdx.encoding.url.Form
import rest_client.rest.client.model.RestfulOptions
import rest_client.rest.client.http.HttpRest
import rest_client.rest.client.model.RestfulParameters
import rest_client.rest.client.model.RestfulResponse

func siloRestRequest(instance: ServerInstance): LoadBalancerResponse {
    // 设置访问的服务端地址和端口
    let restOptions = RestfulOptions()
    restOptions.setHost(instance.getHost())
    restOptions.setPort(instance.getPort().toString())

    // 初始化http客户端
    var restClient = HttpRest(restOptions)
    // 配置请求参数
    var restParam = RestfulParameters()
    var s = Form("isValid=true&str=testStr&totalMoney=1&id=13234&count=10000")
    restParam.setParamForm(s)

    // 添加Cookie或其他header
    var header = HttpHeaders()
    header.set("Cookie", "cookie1=555;cookie2=ss;cookie3=false")
    restParam.setHeaderMap(header)

    // 发起get请求并接收响应体
    let res = restClient.get("/siloexample/controller/myRestService", restParam)
    let restResponse = RestfulResponse(res)
    return LoadBalancerResponse(restResponse)
}

main() {
    let loadBalancer = getLoadBalancer()
    // 负债均衡客户端
    let loadBalancerClient = LoadBalancerClient(loadBalancer)
    // 执行负载均衡请求
    let response = loadBalancerClient.apply(siloRestRequest)
    // 解析响应
    if (let Some(result) <- response.getResult()) {
        if (let Some(restResponse) <- (result as RestfulResponse)) {
            let content = restResponse.getResponseContent()
            println(content)
        }
    }
}
```

### 3.13 接入其他RPC框架

接入其他RPC框架，可以实现如下函数，并在函数中编写根据ServerInstance地址/端口等参数来发送RPC请求和接收RPC响应的相关逻辑，详细请参考"3.4 ILoadBalancerClient接口的定义"：

- (ServerInstance) -> LoadBalancerResponse
- (RequestContext, ServerInstance)->LoadBalancerResponse
- (ServerInstance)->T
- (RequestContext, ServerInstance)->T

下面为使用这些函数进行负载均衡请求的示例：

```cangjie
func executeLbRequest<T>() {
    let loadBalancer = getLoadBalancer()
    let loadBalancerClient = LoadBalancerClient(loadBalancer)
    let reqHandler: (ServerInstance) -> LoadBalancerResponse = {
        instance => // 函数定义省略
    }
    let response = loadBalancerClient.apply(reqHandler)

    let ctx = RequestContext()
    let reqHandlerWithContext: (RequestContext, ServerInstance) -> LoadBalancerResponse = {
        ctx, instance => // 函数定义省略
    }
    let applyCtxResponse = loadBalancerClient.apply(ctx, reqHandlerWithContext)

    let genericReqHandler: (ServerInstance) -> T = {
        instance => // 函数定义省略
    }
    let genericResponse = loadBalancerClient.genericApply(genericReqHandler)

    let genericCtx = RequestContext()
    let genericReqHandlerWithContext: (RequestContext, ServerInstance) -> T = {
        ctx, instance => // 函数定义省略
    }
    let genericApplyCtxResponse = loadBalancerClient.genericApply(genericCtx, genericReqHandlerWithContext)
}
```

也可以实现ribbon4cj.loadbalancer.api.LoadBalancerRequest即可来实现发送RPC请求和接收RPC响应的相关逻辑，参考DefaultHttpRequest类：

```cangjie
public interface LoadBalancerRequest {
    mut prop context: ?RequestContext

    /**
     * 在指定的实例上执行请求
     */
    func apply(instance: ServerInstance): LoadBalancerResponse
}
```

## <img alt="" src="./docs/images/readme-icon-contribute.png" style="display: inline-block;" width=3%/> 4 参与贡献

Ribbon4cj项目由[北京宝兰德软件股份有限公司](https://www.bessystem.com)中间件团队实现并维护。 技术支持和意见反馈请提[Issue](https://gitcode.com/Cangjie-TPC/ribbon4cj/issues)。<br>
本项目基于 [Apache License 2.0](./LICENSE)，欢迎给我们提交PR，欢迎参与任何形式的贡献。<br>
本项目commiter：[@hapinwater](https://gitcode.com/hapinwater)
