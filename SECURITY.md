# Security Policy / 安全策略

> This document is bilingual (English / 中文). Scroll down for the Chinese version.  
> 本文件为中英双语版本，中文内容位于下方。

## English

LumenFlow is a local-first AI chat and role-play client. We take the security of user data, API credentials, and cross-platform builds seriously.

### Supported Versions

Security fixes are currently provided only for the latest stable release.

| Version | Supported |
| --- | --- |
| Latest Release | Yes |
| Older releases | No, please upgrade |

### Reporting a Vulnerability

**Please do not report unpatched security vulnerabilities via public GitHub Issues, Pull Requests, or Discussions.**

Report vulnerabilities privately through one of the following channels:

1. **Preferred — GitHub Private Vulnerability Reporting**: Go to **Security → Advisories → Report a vulnerability** in this repository.

To help us triage and fix the issue quickly, please include:

- Vulnerability type and potential impact (e.g., credential leak, path traversal, arbitrary code execution, permission bypass, local data exposure)
- Affected version, OS/platform, and build configuration
- Clear reproduction steps, a minimal proof of concept (PoC), or relevant file paths
- Suggested remediation, if you have one

> Use dummy or temporary API keys and test data when reproducing vulnerabilities. Do not share real user credentials or private conversations.

### Response & Disclosure Process

- We aim to acknowledge receipt of your report within **72 hours**.
- We will assess severity and impact, and may follow up for reproduction details.
- Once a fix is released, we will publish details in the Release notes or a GitHub Security Advisory (crediting you if you wish).
- Please keep vulnerability details confidential until a fix is publicly available.

### Areas in Scope

- **Credentials & OS Secure Storage**: Encryption, retrieval, and isolation of API keys and MCP credentials in Android Keystore, iOS/macOS Keychain, Windows DPAPI, and Linux `libsecret`.
- **Archives & Backups**: `.lumenflow` v2.0/v2.1 passphrase encryption (PBKDF2-HMAC-SHA256 + AES-256-GCM), size/SHA-256 verification, path traversal prevention, and handling of malformed archives.
- **Local Storage & Privacy**: SQLite isolation, attachment handling, exports, lock-screen notification privacy, and sensitive data leakage in logs.
- **Networking & External Tools**: Redirect, timeout, size, and content-type limits in `web_search` / `web_fetch`, and Streamable HTTP MCP connection safety.
- **AI Skills & Character Card Imports**: Path safety, resource access boundaries, and input validation for `SKILL.md`, `.zip` / `.skill` bundles, and XML/TXT/character cards.
- **Platform Permissions & Sandboxing**: Android foreground service/permissions, macOS/iOS sandbox entitlements, and Windows/Linux native memory/encoding safety.

### Out of Scope

- Security issues, output behavior, or outages on third-party AI providers' servers.
- Malicious behavior from user-configured remote MCP servers, custom OpenAI-compatible endpoints, or third-party skill packs.
- Risks from installing unsigned or tampered third-party builds on untrusted devices.
- Attacks that require local administrator/root access or prior compromise of the OS keyring.

### Security Best Practices for Users

- Download builds only from official GitHub Releases or build from source.
- Enable passphrase encryption for `.lumenflow` v2.1 backups containing API keys or sensitive credentials, and store your passphrase securely.
- Connect only to trusted MCP servers and custom endpoints, and import character cards and AI Skills only from trusted sources.

## 中文

LumenFlow（流光）是一款本地优先的 AI 对话与角色扮演客户端，高度重视用户数据、API 凭据与多平台运行环境的安全。

### 支持的版本

目前项目仅对最新的稳定发布版本安全修复。

| 版本 | 是否提供安全更新 |
| --- | --- |
| 最新 Release | 是 |
| 旧版本 | 否，请升级至最新版本 |

### 报告安全漏洞

**请勿通过公开的 GitHub Issue、Pull Request 或 Discussion 披露尚未修复的安全漏洞。**

如果你发现了安全问题，请通过以下私密渠道之一报告：

1. **首选方式 — GitHub 私密漏洞报告**：前往仓库页面的 **Security → Advisories → Report a vulnerability** 提交私密报告。

为帮助我们快速评估与修复，请在报告中尽量提供：

- 漏洞类型与潜在影响（例如凭据泄露、路径遍历、任意代码执行、权限越界、本地数据暴露等）
- 受影响的版本、操作系统/平台以及构建方式
- 清晰的复现步骤、最小化概念验证（PoC）或相关文件位置
- 如已有修复建议，欢迎一并附上

> 测试与提交 PoC 时，请使用虚构或临时的 API Key 与测试数据，不要上传真实用户凭据或个人隐私内容。

### 响应与披露流程

- 收到报告后，维护者会尽快确认收悉（通常在 **72 小时内**）。
- 我们会评估漏洞严重程度与影响范围，并在必要时与你确认复现细节。
- 漏洞修复并发布新版本后，我们会通过 Release 说明或 GitHub Security Advisory 同步修复信息；如你愿意，也可以在致谢中署名。
- 请在补丁发布前保持信息保密，配合负责任的披露流程。

### 重点关注的安全范围

- **凭据与系统安全存储**：API Key、MCP 凭据在 Android Keystore、iOS/macOS Keychain、Windows DPAPI、Linux `libsecret` 中的加密、读取与隔离。
- **备份与归档安全**：`.lumenflow` v2.0/v2.1 归档的口令加密（PBKDF2-HMAC-SHA256 + AES-256-GCM）、大小/SHA-256 校验、解压与路径遍历防护、畸形数据解析。
- **本地存储与隐私**：SQLite 数据隔离、附件处理、导出内容、锁屏通知与日志中的敏感信息保护。
- **网络与外部工具**：`web_search` / `web_fetch` 的重定向、超时、体积与内容类型限制，以及 Streamable HTTP MCP 连接的安全性。
- **AI 技能（Skills）与角色卡导入**：`SKILL.md`、`.zip` / `.skill` 技能包与 XML/TXT/角色卡导入过程中的路径安全、资源访问边界与输入校验。
- **平台权限与沙盒**：Android 前台服务与权限、macOS/iOS 沙盒 entitlements、Windows/Linux 原生代码内存与编码安全。

### 非安全范围说明

- 第三方 AI 平台服务端自身的安全事件、模型输出内容或可用性问题。
- 用户自行配置的远程 MCP 服务器、自定义 OpenAI 兼容端点或外部技能包本身的恶意行为。
- 用户在未受信任设备上运行未签名/被篡改的第三方构建包导致的风险。
- 仅在已取得用户本地管理员/root 权限或已完全控制操作系统密钥环前提下才能利用的攻击。

### 用户安全建议

- 仅从官方 GitHub Releases 下载安装，或自行从源码构建。
- 启用口令加密来备份包含 API Key 或敏感凭据的 `.lumenflow` v2.1 归档，并妥善保管口令。
- 仅连接你信任的 MCP 服务器与自定义 API 端点，导入来源可信的角色卡与 AI 技能包。