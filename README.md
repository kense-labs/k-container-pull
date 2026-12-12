# k-container-pull

K0977 · 镜像拉取进度 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按已选定的 OCI 层顺序逐次消费新连接，每次验证已完成前缀、清单指纹、预算及当前层 SHA-256 和字节数。失败关闭连接并保留进度，调用方可重试该层。最多 64 层且合计不超过 64 MiB。只支持明文 HTTP 固定长度响应，不含仓库认证、TLS、单层内断点、并行下载和持久化缓存。

## 使用与验证

在消费项目运行 `k add kense-labs/k-container-pull` 和 `k lock`，然后在源码中使用 `import container_pull;`。

[实现](container_pull.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三个起点、五种进度或清单状态、三个预算、五类候选正文。检查字节、顺序、上限、完整性和失败后状态保留。回环服务测试正确层、错误摘要、超时、重试及完成后无请求。未穷尽网络时序与真实仓库协议。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
