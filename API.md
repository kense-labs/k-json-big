# 无损大数读取接口草案

建议导入名为 `json_big`。以下为讨论用伪签名，未承诺 K ABI。

```text
decode_exact(src, limit, out, path, offset) -> i64
big_diagnostic(rc) -> const u8[:]
lexeme(src, num) -> const u8[:]
is_integer(num) -> bool
to_i64(src, num, out) -> bool
to_u64(src, num, out) -> bool
parse_exponent(src, num, out) -> bool
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文档节点与选项，首个夹具使用「为无损大数读取构造最小有效文档节点与选项，调用 decode_exact。对照组覆盖对象、数组、空值和 Unicode 键」 |
| 成功 | 返回节点或结构化错误，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。嵌套超限时终止并报告路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
