### 该用例的用途：提供基于Eureka配置中心客户端EurekaClient的使用示例

该用例的运行步骤如下：
1. 启动Eureka配置中心

   演示用Eureka配置中心可以下载：
   https://github.com/spring-cloud-samples/eureka

   编译：
   `.\gradlew clean build`

   启动Eureka配置中心：
   `.\gradlew bootRun`

2. 修改src/eureka_client_example.cj中的Eureka服务地址、端口和应用ID

3. 运行本工程，在工程目录下启动命令行，并执行
   `cjpm run`

   查看是否能向Eureka配置中心注册实例信息、解注册实例信息，是否能从Eureka配置中心获取配置