### 该用例的用途：提供轮询负载均衡算法RandRibbonRule的使用示例

该用例的运行步骤如下：

1. 编译ribbon4cj工程

2. 运行samples/multi_http_service工程，在该工程目录下启动命令行，并执行
   `cjpm run`

3. 运行本工程，在工程目录下启动命令行，并执行
   `cjpm run`
  
    观察一段时间，查看负载均衡请求分配的实例规则是否符合轮询算法
