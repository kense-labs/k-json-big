# k-json-big

K0231 · 无损大数读取 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

严格解析完整 JSON，按文档顺序返回数字的原始字节范围、符号、小数位数和指数位置。输入由调用者持有。支持 0–128 层容器，错误给出路径与解析偏移，拒绝重复键、未配对代理项和非法编码。未执行数值转换或高精度算术。

## 架构与安装

根门面 [`json_big.k`](json_big.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import json_big;`：

```sh
k add kense-labs/k-json-big --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](json_big.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：十二种合法及畸形数字、0–4 层数组及 0–4 深度限制，逐项检查原始范围、符号、精度、错误路径和失败保留。端到端另测 Unicode、重复键、极长指数、尾部错误、128 层边界和独立重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
