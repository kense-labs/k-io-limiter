# 流量配额接口草案

建议导入名为 `io_limiter`。以下为讨论用伪签名，未承诺 K ABI。

```text
take_quota(lim&, now_tick, bytes, granted&) -> i64
take_up_to(lim&, now_tick, max_bytes, granted&) -> i64
available(lim, now_tick) -> i64
wait_ticks_for(lim, bytes) -> i64
refund(lim&, bytes) -> i64
reset(lim&, now_tick) -> i64
limiter_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 流分片，首个夹具使用「为流量配额构造最小有效流分片，调用 take_quota。对照组覆盖空分片、逐字节分片与整段输入」 |
| 成功 | 返回已消费长度与剩余字节，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。容量不足时不覆盖未消费字节 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
