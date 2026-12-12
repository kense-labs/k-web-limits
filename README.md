# k-web-limits

K0449 · 请求体限额 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对已解析头之后的 HTTP/1.1 定长或分块正文限额，最大 64 MiB 和 4096 个非空块。严格 CRLF，拒绝双重分帧、扩展和尾字段。在完整消息确认前不提交正文或消费位置。上游须拒绝重复头和未知编码，网络读取与连接回收由调用方处理。

## 使用与验证

在消费项目运行 `k add kense-labs/k-web-limits` 和 `k lock`，然后在源码中使用 `import web_limits;`。

[实现](web_limits.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两个可选块各 0–4 字节，九档预算、完整、截断、非法长度和冲突头四种情况，核对下一条消息边界和失败状态。另测逐字节截断、二进制、整数溢出及定长消息。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
