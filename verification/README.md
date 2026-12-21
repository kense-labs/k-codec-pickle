# 有限域契约验证

- 实现提交 `36fa917edcdaa95da8ab30e6d14520bd36191401`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为受限安全 Python Pickle 协议 2..5 数据虚拟机，仅允许 PROTO/NONE/NEWTRUE/NEWFALSE/BININT1/SHORT_BINUNICODE/STOP，严格拒绝 GLOBAL/REDUCE 等代码执行操作码。
- [独立判据及枚举](model.k) 生成 40 个观察值，期望为真的有 8 个，为假的有 32 个。
- 输入边界为覆盖协议版本、安全标量操作码、危险 REDUCE/GLOBAL 操作码与缺失 STOP 字节共 32 组样本。
- 契约文件 SHA-256 为 `acb56888bf412fb4af701c6fb90132b18f92630736a63bb045068709c1067cd4`。

## 结果

```text
states: 79 generated, 40 distinct, 0 left on queue, depth 2
actions (times enabled): Done=39 Evaluate=39
VERDICT: PASS
states: 81 generated, 41 distinct, 0 left on queue, depth 2
actions (times enabled): Done=40 Evaluate=40
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if !codec_pickle_core::is_supported_proto(buf[1]) {` 改为 `if !codec_pickle_core::is_supported_proto(buf[1]) && false {` 后，第 1 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
