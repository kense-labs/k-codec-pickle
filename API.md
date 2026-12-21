# 受限数据子集接口草案

建议导入名为 `codec_pickle`。以下为讨论用伪签名，未承诺 K ABI。

```text
parse_data(buf: const u8[:], out: PickleVal&) -> i64
is_unsafe_opcode(op: u8) -> bool
encode_none(proto: i64, out: u8[>..]&) -> bool
encode_bool(proto: i64, val: bool, out: u8[>..]&) -> bool
encode_int(proto: i64, val: i64, out: u8[>..]&) -> bool
encode_str(proto: i64, s: const u8[:], out: u8[>..]&) -> bool
pickle_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为受限数据子集构造最小有效模式与二进制片段，调用 parse_data。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
