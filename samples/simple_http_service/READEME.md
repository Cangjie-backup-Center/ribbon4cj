### 该用例的用途：启动1个简单HTTP服务端

该用例支持的操作如下：


该用例的运行步骤如下：

1. 运行本工程，在该工程目录下启动命令行，并执行
   `cjpm run`
   会启动一个监听在9070端口，返回响应内容为`SimpleHttpService`的HTTP服务

   也可以通过参数指定监听的端口和返回的响应内容：
   --port 指定监听的端口
   --serviceName 指定返回的响应内容

   例如：
   `cjpm run --run-args="--port 9072 --serviceName SimpleService9072"`

   然后在命令行执行：
   `curl http://localhost:9072/index`
   会返回
   `SimpleService9072`