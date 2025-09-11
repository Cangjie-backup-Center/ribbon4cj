### 该用例的用途：启动10个简单HTTP服务端，监听在9070-9079端口，并将服务信息注册到Eureka配置中心

该用例的运行步骤如下：
1. 启动Eureka配置中心

   演示用Eureka配置中心可以下载：
   https://github.com/spring-cloud-samples/eureka

   编译和启动需要使用JDK17+

   编译：
   `.\gradlew clean build`

   启动Eureka配置中心：
   `.\gradlew bootRun`

2. 修改src/eureka_client_example.cj中的Eureka服务地址、端口和应用ID,分别对应代码中的：
   `DEFAULT_SERVICE_NAME = "SimpleService"`
   `DEFAULT_EUREKA_HOST = "localhost"`
   `DEFAULT_SERVICE_NAME = "SimpleService"`

   也可以通过cjpm run 的--run-args传入运行参数指定：
   `--eurekaHost=Eureka服务地址`
   `--eurekaPort=Eureka服务端口`
   `--serviceName=Eureka的应用ID`

3. 运行本工程，在工程目录下启动命令行，并执行
   `cjpm run`

   `cjpm run --run-args="--eurekaHost localhost --eurekaPort 8761 --serviceName SimpleService"`

   查看是否启动了简单HTTP服务端，并将服务信息注册到了Eureka注册中心