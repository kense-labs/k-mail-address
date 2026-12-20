# k-mail-address

K0524 · 邮件地址解析 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 5322 邮件地址解析（支持 "Display Name <local@domain>" 与裸地址）：校验本地部分、域名与 CRLF 注入防护。

## 架构与安装

根门面 [`mail_address.k`](mail_address.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import mail_address;`：

```sh
k add kense-labs/k-mail-address --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](mail_address.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：带显示名与裸地址、连续点/首尾点、缺失域名点、多 @ 及 CRLF 头部注入组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
