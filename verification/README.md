# 有限域契约验证

- 实现提交 `f3d48d5672c70912c40c9db35224469f73ede90d`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为对已解析头之后的 HTTP/1.1 定长或分块正文限额，最大 64 MiB 和 4096 个非空块。严格 CRLF，拒绝双重分帧、扩展和尾字段。在完整消息确认前不提交正文或消费位置。上游须拒绝重复头和未知编码，网络读取与连接回收由调用方处理。
- [独立判据及枚举](model.k) 生成 900 个观察值，期望为真的有 125 个，为假的有 775 个。
- 输入边界为两个可选块各 0–4 字节，九档预算、完整、截断、非法长度和冲突头四种情况，核对下一条消息边界和失败状态。另测逐字节截断、二进制、整数溢出及定长消息。
- 契约文件 SHA-256 为 `8e3ea551959426476419614e34d92767b9b5599b9bf5344e34084c88d22f3ac3`。

## 结果

```text
states: 1799 generated, 900 distinct, 0 left on queue, depth 2
actions (times enabled): Done=899 Evaluate=899
VERDICT: PASS
states: 1801 generated, 901 distinct, 0 left on queue, depth 2
actions (times enabled): Done=900 Evaluate=900
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `size > limit - buf.len` 改为 `size >= limit - buf.len` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
