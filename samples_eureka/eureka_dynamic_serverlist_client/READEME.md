### 该用例的用途：提供基于Eureka配置中心的动态实例列表EurekaDiscoveryServerList的动态负载均衡器的使用示例

该用例的运行步骤如下：

1. 编译ribbon4cj工程

2. 启动Eureka配置中心

   演示用Eureka配置中心可以下载：
   https://github.com/spring-cloud-samples/eureka

   编译和启动需要使用JDK17+

   编译：
   `.\gradlew clean build`

   启动Eureka配置中心：
   `.\gradlew bootRun`

3. 运行samples/eureka_multi_http_service工程，在该工程目录下启动命令行，并执行
   `cjpm run`

4. 修改src/eureka_dynamic_randribbon_client.cj的EurekaClient的配置：
    eurekaHost: Eureka服务监听地址
    eurekaPort：Eureka服务端口
    appName： 应用ID

5. 运行本工程，在工程目录下启动命令行，并执行
   `cjpm run`


