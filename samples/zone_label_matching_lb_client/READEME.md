### 该用例的用途：提供支持‘区域标签匹配的负载均衡器’ZoneLabelMatchingLoadBalancer的使用示例

该用例的运行步骤如下：

1. 编译ribbon4cj工程

2. 运行samples/multi_http_service工程，在该工程目录下启动命令行，并执行
   `cjpm run`

3. 运行本工程，在工程目录下启动命令行，并执行
   `cjpm run`

   查看请求是否只负载到zone1区域的实例上
