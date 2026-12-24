# Contributing to LumenFlow / 参与 LumenFlow 贡献

> This document is bilingual (English / 中文). Scroll down for the Chinese version.  
> 本文件为中英双语版本，中文内容位于下方。

## English

Thank you for your interest in contributing to **LumenFlow** — a local-first AI chat and role-play client built with Flutter for Android, iOS, macOS, Windows, and Linux.

Please read this guide along with our Code of Conduct (`CODE_OF_CONDUCT.md`) and Security Policy (`SECURITY.md`) before submitting a contribution.

### Ways to Contribute

- **Report Bugs**: Search existing issues first to avoid duplicates. Use the templates in `.github/ISSUE_TEMPLATE/` and include your app version, OS/device model, reproduction steps, expected vs. actual behavior, and redacted logs or screenshots.
- **Suggest Features**: Describe the use case, the problem you want to solve, and the expected interaction.
- **Submit Code**: Fix bugs, improve stability or performance, add tests, or implement features aligned with the project's local-first design.
- **Improve Documentation & Localization**: Update READMEs, `LumenFlowFormatSpecification.md`, or ARB localization files under `lib/l10n/` (currently supporting 简体中文, English, 日本語, 한국어, Español, and 文言文).
- **Add or Update AI Providers & Protocols**: For changes to provider adapters, model parameters, or protocol behavior, link the relevant official API documentation in your PR description.

> Never post real API keys, MCP credentials, private keys, `android/key.properties` contents, or private conversations in issues, PRs, screenshots, or logs.

### Local Development Setup

#### Requirements

- **Flutter / Dart**: Flutter 3.50+ / Dart 3.14+
- **Android**: Android SDK 37, JDK 21 (`minSdk 29`)
- **Windows**: Visual Studio 2022 with Desktop development with C++ (including C++ ATL)
- **Linux**: GTK 3, `clang`, `cmake`, `ninja`, `pkg-config`, `libsecret-1-dev` (plus a runtime Secret Service keyring)
- **macOS / iOS**: Xcode on a macOS host

#### Clone and Run

```bash
git clone https://github.com/HuanMeng-official/LumenFlow.git
cd LumenFlow
flutter pub get
flutter run
```

Release packaging:

```bash
# Linux / macOS / iOS / Android
chmod +x ./build.sh && ./build.sh

# Windows
./build.ps1
```

> No distribution certificates or signing keys are included in this repository. Android release signing is read from a local `android/key.properties`, and macOS/iOS device builds require your own signing setup. Do not commit signing files or secrets.

### Project Structure

```text
lib/
├── main.dart          # Entry point, deferred service/window startup
├── ai/                # Agent loop, provider adapters, MCP client, built-in tools, transport
├── controllers/       # Chat screen and streaming send controllers
├── design_system/     # Liquid Glass tokens, surfaces, sheets, dialogs, controls, motion
├── l10n/              # ARB files and generated localizations
├── models/            # Conversations, messages, memory, platforms, presets, world info, growth
├── screens/           # Chat, settings, tools, profiles, presets, memory viewer, desktop shell
├── services/          # AI service, SQLite, memory, archives, world info, notifications, settings
├── utils/             # Helpers and code-highlight theme
└── widgets/           # Message bubbles, settings scaffolds, preset views
assets/                # Fonts, prompts/presets, platform icons
```

Platform-specific native code lives under `android/`, `ios/`, `macos/`, `windows/`, and `linux/`.

### Development Workflow

1. **Fork and Branch**: Branch off `main` with a descriptive name (e.g., `fix/android-notification-privacy` or `feat/new-provider-adapter`).
2. **Keep Changes Focused**: One logical fix or feature per PR; avoid mixing unrelated refactors or sweeping formatting changes.
3. **Follow Code & Security Conventions**:
   - Follow the lint rules in `analysis_options.yaml`.
   - Pay extra attention to validation and security boundaries for local storage, `.lumenflow` v2.0/v2.1 archives, path handling, encrypted credentials, `web_search` / `web_fetch`, MCP, and AI Skills.
   - Update ARB source files under `lib/l10n/` consistently across languages when changing UI strings.
   - Update `LumenFlowFormatSpecification.md` and preserve backward compatibility when modifying the `.lumenflow` archive format or character card schemas.
   - Verify license compatibility before adding third-party fonts, icons, or assets (application source is MIT; bundled Noto Sans SC fonts are SIL OFL 1.1 per `assets/fonts/OFL.txt`).
4. **Run Local Checks**: Before opening a PR, run:

```bash
flutter analyze
flutter test
```

### Commit Message Convention

This repository follows [Conventional Commits](https://www.conventionalcommits.org/). Use English for `<type>` and `<scope>`, and a concise Chinese or English summary:

```text
<type>(<scope>): <short description>
```

Common types: `feat`, `fix`, `security`, `docs`, `refactor`, `perf`, `test`, `chore`.

Examples:

- `feat(tools): add fallback endpoints for currency exchange lookup`
- `fix(android): fix foreground service race and lock-screen notification privacy`
- `security(macos): remove redundant network.server entitlement in Release builds`

### Pull Request Checklist

Please include in your PR description:

- What changed and why (link related issues if any)
- Affected platforms (Android / iOS / macOS / Windows / Linux)
- Official API documentation links for provider or protocol changes
- Local verification (`flutter analyze`, `flutter test`, and manual testing notes)
- Before/after screenshots or recordings for UI changes

For large features or architectural changes, consider opening an issue first to discuss the design.

### License

By submitting a contribution to LumenFlow, you agree that your contributions will be licensed under the project's [MIT License](./LICENSE). Bundled fonts remain under their original license (`assets/fonts/OFL.txt`).

## 中文

感谢你关注并愿意为 **LumenFlow（流光）** 贡献代码、文档、翻译或问题反馈！LumenFlow 是一款基于 Flutter 的本地优先 AI 对话与角色扮演客户端，支持 Android、iOS、macOS、Windows 和 Linux。

在提交贡献前，请先阅读本指南以及项目的行为准则（`CODE_OF_CONDUCT.md`）和安全策略（`SECURITY.md`）。

### 贡献方式

- **报告 Bug**：在提交前先搜索现有 Issue，避免重复报告。使用仓库 `.github/ISSUE_TEMPLATE/` 中的模板，尽量附上应用版本、操作系统/设备型号、复现步骤、预期行为、实际行为以及脱敏后的日志或截图。
- **提出功能建议**：说明使用场景、希望解决的问题及预期交互。
- **改进代码**：修复已知问题、优化性能或稳定性、补全测试，或新增与项目本地优先定位一致的功能。
- **完善文档与本地化**：改进 README、`LumenFlowFormatSpecification.md`，或在 `lib/l10n/` 下补全/校对多语言 ARB 文件（目前支持简体中文、English、日本語、한국어、Español、文言文）。
- **新增或更新 AI 平台与协议**：涉及平台适配器、模型参数或协议行为变更时，请在 PR 描述中附上对应的官方 API 文档链接。

> 请勿在 Issue、PR 描述、截图或日志中暴露真实的 API Key、MCP 凭据、私钥、`android/key.properties` 内容或个人隐私对话记录。

### 本地开发环境

#### 环境要求

- **Flutter / Dart**：Flutter 3.50+ / Dart 3.14+
- **Android**：Android SDK 37、JDK 21（`minSdk 29`）
- **Windows**：Visual Studio 2022（勾选「使用 C++ 的桌面开发」，包含 C++ ATL）
- **Linux**：GTK 3、`clang`、`cmake`、`ninja`、`pkg-config`、`libsecret-1-dev`（运行时需要 Secret Service 钥匙环服务）
- **macOS / iOS**：需在 macOS 主机上使用 Xcode

#### 获取代码与运行

```bash
git clone https://github.com/HuanMeng-official/LumenFlow.git
cd LumenFlow
flutter pub get
flutter run
```

如需本地打包发布产物：

```bash
# Linux / macOS / iOS / Android
chmod +x ./build.sh && ./build.sh

# Windows
./build.ps1
```

> 仓库不包含任何签名证书或分发凭据。Android 发布签名从本地 `android/key.properties` 读取；macOS / iOS 真机构建与签名需自行配置。请勿将任何签名文件或密钥提交到版本控制中。

### 开发与提交流程

1. **Fork 并创建分支**：基于 `main` 创建语义清晰的分支，例如 `fix/android-notification-privacy` 或 `feat/new-provider-adapter`。
2. **保持改动聚焦**：每个 PR 尽量只解决一个问题或完成一个独立功能，避免混入无关的重构或大面积格式化改动。
3. **遵循代码与安全规范**：
   - 遵循 `analysis_options.yaml` 中的 lint 规则。
   - 涉及本地存储、归档导入导出（`.lumenflow` v2.0/v2.1）、路径处理、加密凭据、`web_search` / `web_fetch`、MCP 或 AI Skills 的改动，请特别注意边界校验与安全影响。
   - 修改多语言文案时，请优先更新 `lib/l10n/` 下的 ARB 源文件并保持各语言键名一致。
   - 若修改了 `.lumenflow` 归档格式或角色卡数据结构，请同步更新 `LumenFlowFormatSpecification.md` 并注意向后兼容性。
   - 若引入第三方字体、图标或资源，请确认其许可证与项目兼容（应用源码为 MIT；内置思源黑体 Noto Sans SC 为 SIL OFL 1.1，详见 `assets/fonts/OFL.txt`）。
4. **运行本地检查**：提交 PR 前，请确保 `flutter analyze` 与 `flutter test` 通过。

### 提交信息规范

仓库采用 [Conventional Commits](https://www.conventionalcommits.org/) 风格，类型与作用域使用英文，摘要可使用简洁的中文或英文：

```text
<type>(<scope>): <简明描述>
```

常见类型：`feat`、`fix`、`security`、`docs`、`refactor`、`perf`、`test`、`chore`。

示例：

- `feat(tools): 为货币汇率查询新增多个兜底节点`
- `fix(android): 修复前台服务启停竞态与锁屏通知隐私暴露`
- `security(macos): 移除 Release 构建冗余的 network.server 沙盒权限`

### Pull Request 清单

提交 PR 时，请说明：

- 改动动机与具体内容（如关联 Issue，请一并标注）
- 受影响的平台（Android / iOS / macOS / Windows / Linux）
- 涉及 AI 平台或协议变更时的官方 API 文档链接
- 本地验证情况（`flutter analyze`、`flutter test` 及实际运行测试结果）
- UI 变更建议附上前后对比截图或录屏

对于较大的功能或架构调整，建议先开 Issue 讨论方案再开始编码。

### 许可证

通过向 LumenFlow 提交贡献，你同意你的代码按照本项目的 [MIT 许可证](./LICENSE) 进行授权与分发。内置字体文件仍遵循其原有许可（`assets/fonts/OFL.txt`）。
