### 该用例的用途：提供基于Apollo配置中心的动态实例列表ApolloDiscoveryServerList的动态负载均衡器的使用示例

该用例的运行步骤如下：

1. 编译ribbon4cj工程

2. 运行samples/multi_http_service工程，在该工程目录下启动命令行，并执行
   `cjpm run`

3. 启动apollo配置中心，修改src/apollo_instances.json中的IP地址为samples/multi_http_service的监听地址，
   在apollo配置中心新建一个MyServerList的JSON格式的配置项，内容为src/apollo_instances.json文件的内容。

   演示用Apollo配置中心可以下载并编译：
   https://github.com/apolloconfig/apollo-quick-start

   然后运行 
   `demo.sh start`

   参考[apolloconfig快速开始](https://www.apolloconfig.com/#/zh/deployment/quick-start)

4. 修改src/apollo_dynamic_serverlist_client.cj中的ApolloClient的配置：
   configServerUrl： apollo配置中心的服务地址
   appId： apollo配置中心对应的APP
   cluster：apollo配置中心对应的集群
   namespace：apollo配置中心对应的命名空间
   label: 灰度发布配置对应的标签

5. 运行本工程，在工程目录下启动命令行，并执行
   `cjpm run`

6. 修改MyServerList中实例列表的中一部分实例enabled状态为false，并发布配置，查看负载均衡客户端是否将enabled为false的实例排除

7. 修改MyServerList中实例列表的中一部分实例enabled状态为false，并发布配置，查看负载均衡客户端是否将enabled为true的实例添加进列表
