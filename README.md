# k-json-big

K0231 · 无损大数读取 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

严格解析完整 JSON，按文档顺序返回数字的原始字节范围、符号、小数位数和指数位置。输入由调用者持有。支持 0–128 层容器，错误给出路径与解析偏移，拒绝重复键、未配对代理项和非法编码。未执行数值转换或高精度算术。

## 使用与验证

在消费项目运行 `k add kense-labs/k-json-big` 和 `k lock`，然后在源码中使用 `import json_big;`。

[实现](json_big.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

十二种合法及畸形数字、0–4 层数组及 0–4 深度限制，逐项检查原始范围、符号、精度、错误路径和失败保留。端到端另测 Unicode、重复键、极长指数、尾部错误、128 层边界和独立重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
