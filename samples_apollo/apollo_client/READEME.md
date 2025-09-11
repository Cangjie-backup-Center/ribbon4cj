### 该用例的用途：提供Apollo配置中心客户端ApolloClient和ApolloClientNoCache的使用示例

该用例的运行步骤如下：
1. 启动apollo配置中心，并在apollo配置中心新建一个一些配置项。

   演示用Apollo配置中心可以下载并编译：
   https://github.com/apolloconfig/apollo-quick-start

   然后运行 
   `demo.sh start`

   参考[apolloconfig快速开始](https://www.apolloconfig.com/#/zh/deployment/quick-start)

2. 修改src/apollo_client_example.cj中的ApolloClient的配置：
   configServerUrl： apollo配置中心的服务地址
   appId： apollo配置中心对应的APP
   cluster：apollo配置中心对应的集群
   namespace：apollo配置中心对应的命名空间
   label: 灰度发布配置对应的标签

3. 运行本工程，在工程目录下启动命令行，并执行
   `cjpm run`
