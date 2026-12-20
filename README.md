# k-mail-address

English | [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![Version](https://img.shields.io/badge/version-v0.1.2-1d4ed8.svg)](CHANGELOG.md) [![E2E Coverage](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![TLC Verified](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md)

**K0524** · Pure-K **邮件地址解析** library (`网络服务 / 邮件与消息`) for the [Kense K Language Ecosystem](https://github.com/kense-labs/kense/tree/main/ecosystem).

## Overview

RFC 5322 邮件地址解析（支持 "Display Name <local@domain>" 与裸地址）：校验本地部分、域名与 CRLF 注入防护。

## Architecture

- **Public Facade**: [`mail_address.k`](mail_address.k) (`namespace mail_address;`) exposes stable domain types, diagnostics, and primary APIs.
- **Isolated Internals**: [`internal/`](internal/) (`mail_address_core.k`) encapsulates core algorithms and invariants in package-scoped namespaces for collision-free multi-package imports.
- **Zero Native/FFI Dependencies**: 100% pure K (`>=0.8.5`), offline-lockable via `k.kcl` + `k.lock`.

## Installation & Usage

Install via the K package manager (`k >= 0.8.5`) with SemVer range resolution:

```sh
k add kense-labs/k-mail-address --version "^0.1.2"
k lock
k audit
```

Import the root module in your K source file:

```k
import mail_address;
```

See [`tests/e2e.k`](tests/e2e.k) for complete runnable end-to-end examples covering normal flows, error diagnostics, and isolated replay.

## Verification & Quality Gates

| Gate | Status | Evidence |
| --- | --- | --- |
| Pure-K Purity | **PASS** (zero FFI / foreign code) | [`mail_address.k`](mail_address.k) |
| End-to-End Tests | **PASS** (**100.00%** `.k` line coverage via `clang --coverage` + `llvm-cov`) | [`tests/e2e.k`](tests/e2e.k) |
| Formal Verification | **PASS x2** (12 bounded observations, TLC 1.7.4 `Prefix` & `Full`, `able-to-fail`, `escape-hatches: 0`) | [`verification/README.md`](verification/README.md) |
| Mutation Testing | **KILLED** (single-site source mutant caught with recorded counterexample) | [`verification/contract.json`](verification/contract.json) |
| Package & SemVer | **PASS** (`k lock`, `k audit`, `k build`, `k publish --dry-run`, consumer install verified) | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |

Run all checks locally:

```sh
k task ci
```

Verification domain: 带显示名与裸地址、连续点/首尾点、缺失域名点、多 @ 及 CRLF 头部注入组合。

## Versioning & Documentation

This package follows [SemVer 2.0.0](https://semver.org/) and the [K Ecosystem Versioning Policy](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md).

- [CHANGELOG](CHANGELOG.md) · [Architecture & Design](DESIGN.md) · [API Specification](API.md) · [Acceptance Criteria](ACCEPTANCE.md)

## License

Licensed under the [MIT License](LICENSE).
