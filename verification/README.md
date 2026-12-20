# 有限域契约验证

- 实现提交 `94f6f1a3c0dc4f522aa16e29dcc49c2687d75f66`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为令牌桶流量配额器，按单调时钟补充令牌并封顶于突发上限，单次扣减要么全额放行要么不消费任何令牌。
- [独立判据及枚举](model.k) 生成 216 个观察值，期望为真的有 86 个，为假的有 130 个。
- 输入边界为突发上限 2..6、速率 1..2、时间增量 -1..3 与请求字节 0..7 的组合，验证回退时钟拒绝、封顶补充与原子扣减。
- 契约文件 SHA-256 为 `ce936d347b25573cc93b38cd43aecf396106379d7071f18a351658770c3bccbd`。

## 结果

```text
states: 431 generated, 216 distinct, 0 left on queue, depth 2
actions (times enabled): Done=215 Evaluate=215
VERDICT: PASS
states: 433 generated, 217 distinct, 0 left on queue, depth 2
actions (times enabled): Done=216 Evaluate=216
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if bytes > lim.tokens` 改为 `if bytes >= lim.tokens` 后，第 6 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
