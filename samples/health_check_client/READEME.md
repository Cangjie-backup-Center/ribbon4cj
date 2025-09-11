### 该用例的用途：测试健康检查和故障隔离功能

该用例的运行步骤如下：

1. 编译ribbon4cj工程

2. 运行samples/multi_http_service工程，在该工程目录下启动命令行，并执行
   `cjpm run`

3. 运行本工程，在工程目录下启动命令行，并执行
   `cjpm run`

4. 在第2步中启动的服务中，停止某个端口的HTTP服务，查看健康检查是否能隔离相应实例
   `stop 9071`

   第3步中启动的程序会输入如下日志：
   `The backend server 127.0.0.1:9071 is broken. `

5. 在第2步中启动的服务中，重启某个第二步中停止的HTTP服务，查看健康检查是否能将相应实例加入负载均衡实例列表：
   `start 9071`

   第3步中启动的程序会输入如下日志：
   `The backend server 127.0.0.1:9071 became available.`
