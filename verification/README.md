# 有限域契约验证

- 实现提交 `bd5583c2519a4fee6173b52264cdc2d4e419b44e`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按已选定的 OCI 层顺序逐次消费新连接，每次验证已完成前缀、清单指纹、预算及当前层 SHA-256 和字节数。失败关闭连接并保留进度，调用方可重试该层。最多 64 层且合计不超过 64 MiB。只支持明文 HTTP 固定长度响应，不含仓库认证、TLS、单层内断点、并行下载和持久化缓存。
- [独立判据及枚举](model.k) 生成 225 个观察值，期望为真的有 9 个，为假的有 216 个。
- 输入边界为三个起点、五种进度或清单状态、三个预算、五类候选正文。检查字节、顺序、上限、完整性和失败后状态保留。回环服务测试正确层、错误摘要、超时、重试及完成后无请求。未穷尽网络时序与真实仓库协议。
- 契约文件 SHA-256 为 `d5a2f4d9c94951891c2ba9cca5a9bf99c3b73ff198af1386ac106a25adfdc7c6`。

## 结果

```text
states: 449 generated, 225 distinct, 0 left on queue, depth 2
actions (times enabled): Done=224 Evaluate=224
VERDICT: PASS
states: 451 generated, 226 distinct, 0 left on queue, depth 2
actions (times enabled): Done=225 Evaluate=225
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `layer.size > budget - total` 改为 `layer.size >= budget - total` 后，第 5 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
