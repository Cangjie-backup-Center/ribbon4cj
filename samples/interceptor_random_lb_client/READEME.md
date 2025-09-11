### 该用例的用途：提供拦截器LoadBalancerInterceptor和随机规则RandomRule的使用示例

该用例的运行步骤如下：

1. 编译ribbon4cj工程

2. 运行samples/multi_http_service工程，在该工程目录下启动命令行，并执行
   `cjpm run`

3. 运行本工程，在工程目录下启动命令行，并执行
   `cjpm run`
  
   观察拦截器是否起生效，并在请求调用前后输出了拦截器相关的日志
   `Apply request on instance: 127.0.0.1:9073`
   `End request on instance: 127.0.0.1:9073, request time: 231ms`

   观察一段时间，查看负载均衡请求分配的实例规则是否符合随机算法