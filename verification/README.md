# 有限域契约验证

- 实现提交 `79671c24919cc79ab5307293e2ae04d8030d02ae`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为严格解析完整 JSON，按文档顺序返回数字的原始字节范围、符号、小数位数和指数位置。输入由调用者持有。支持 0–128 层容器，错误给出路径与解析偏移，拒绝重复键、未配对代理项和非法编码。未执行数值转换或高精度算术。
- [独立判据及枚举](model.k) 生成 300 个观察值，期望为真的有 90 个，为假的有 210 个。
- 输入边界为十二种合法及畸形数字、0–4 层数组及 0–4 深度限制，逐项检查原始范围、符号、精度、错误路径和失败保留。端到端另测 Unicode、重复键、极长指数、尾部错误、128 层边界和独立重放。
- 契约文件 SHA-256 为 `7c2ad20b07d5c0e90beca46cb6d5b3098d58d12b5c641fcbff62855c93b8eb84`。

## 结果

```text
states: 599 generated, 300 distinct, 0 left on queue, depth 2
actions (times enabled): Done=299 Evaluate=299
VERDICT: PASS
states: 601 generated, 301 distinct, 0 left on queue, depth 2
actions (times enabled): Done=300 Evaluate=300
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `exponent - dot - 1` 改为 `exponent - dot` 后，第 50 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
