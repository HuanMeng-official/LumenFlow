![LumenFlow](./img/cover.png)

<div align="center">

# 流光

**基于 Flutter 的本地优先 AI 对话与角色扮演客户端**

[English Version](../README.md) | [中文版本](./README.zh_CN.md)

![Flutter](https://img.shields.io/badge/Flutter-3.50+-02569B?logo=flutter&logoColor=white)
![Platforms](https://img.shields.io/badge/Android%20%7C%20iOS%20%7C%20Windows%20%7C%20Linux%20%7C%20macOS-555)
![License](https://img.shields.io/badge/License-MIT-green)

</div>

## 亮点

- **13 个 AI 平台、4 种协议**：OpenAI、Claude、Gemini、DeepSeek、Kimi、MiniMax、智谱、硅基流动、小米 MiMo、Grok、OpenRouter、LM Studio，以及任意 OpenAI 兼容端点。
- **Agent 工具循环**：内置工具、网页搜索/抓取、分平台桌面端终端命令与桌面控制（Computer Use）、可导入的 Skills 与 MCP 服务器，配备统一的权限确认机制，工具调用过程可见并随消息持久化。
- **手机连接（局域网协同）**：基于同一局域网（Wi-Fi）的端到端加密直连（`X25519` + `AES-256-GCM`），支持二维码与 6 位一次性配对码、跨设备实时双向同步对话、局域网全量同步，以及由桌面端远程执行并在移动端确认授权。
- **长对话记忆**：滚动摘要、主动笔记、按需回忆、跨对话全局记忆，以及角色扮演专用状态页。
- **角色卡与世界书**：支持 XML/TXT/`.lumenflow` 角色卡、关键词触发世界书、角色成长阶段、头像与立绘，并内置原生角色卡工作室。
- **液态玻璃界面**：对齐 iOS 26 / macOS 26 风格，并针对各平台校准渲染（Android/iOS/macOS 使用 3D 折射；Windows/Linux 使用调校过的 2D 效果，可选开启高级 3D），并提供 8 种主题色与动态头像框。
- **本地优先**：SQLite 存储，API Key 与 MCP 凭据经系统级安全存储加密（Android Keystore、iOS/macOS Keychain、Windows DPAPI、Linux libsecret），支持 `.lumenflow` 归档备份与分享。

## 功能

### AI 与平台

- 每个平台独立配置端点、API Key（LM Studio / 其他 可留空）、模型列表、默认模型与启用状态；可从平台 API 刷新模型列表。
- 流式输出回答与思考内容，并按平台适配思考参数（OpenAI reasoning effort、Claude 自适应思考、Gemini `thinking_level`、Grok `reasoning_effort`，以及 DeepSeek / 智谱 / Kimi / MiMo / MiniMax / 硅基流动的思考开关）。
- 多模态输入：图片、视频、音频、PDF、文本附件统一编码（总计 50 MB / 二进制 25 MB / 文本 10 MB）。
- Claude 提示词缓存、自动生成标题、对 429/5xx/529、网络故障及输出前 SSE 错误的指数退避重试，并可通过 `CancellationToken` 即时取消。

| 协议 | 平台 |
| --- | --- |
| Responses API | OpenAI、Grok、OpenRouter、LM Studio |
| Claude Messages | Claude |
| Gemini Interactions | Google Gemini |
| Chat Completions | DeepSeek、Kimi、MiniMax、智谱 AI、硅基流动、小米 MiMo、其他 |

> 默认端点与模型 ID 仅作起点。各平台模型更新频繁，可使用「刷新模型」或手动编辑平台配置。

### 工具与 MCP

- **内置工具**：当前时间、日期计算、农历转换、计算器、文本对比/统计、单位换算、货币汇率换算（聚合银联 / Visa / Mastercard）、用户资料查询、附件读取、记忆笔记与回忆。
- **网页搜索与抓取**：全平台纯 Dart 本地实现。`web_search` 并发查询必应与百度并为每个引擎设置硬超时，本地解码必应跳转链，去重后按加权 RRF 融合排序（知乎、小红书、微信公众号、抖音、快手等需登录平台会被降权）。`web_fetch` 携带现代浏览器请求头、自动跟随重定向，限制体积/超时/内容类型，在后台 Isolate 中清洗噪声并提取正文，必要时回退到 JSON-LD、Meta 标签以及 SSR/SPA 注水数据（`__NEXT_DATA__`、`__NUXT__` 等）。
- **AI 技能（Skills）**：支持导入单个 `SKILL.md` 或带参考文档的 `.zip` / `.skill` 技能包。已启用的技能会列给模型，模型按需调用 `load_skill` 读取完整指令、`read_skill_resource` 读取只读资源文件。技能可启用/停用、覆盖更新或删除，并包含在整库备份中。
- **分平台桌面端终端命令**：桌面端默认启用（Windows 仅允许 `PowerShell 7+` 与 `Git Bash`；macOS / Linux 支持 `bash` / `zsh` / `sh`），Android 与 iOS 移动端不加载终端工具。
- **桌面控制（Computer Use）**：仅面向桌面端开放的屏幕观察与键鼠 GUI 自动化（支持 `Windows Win32 FFI`、`macOS CoreGraphics + AppKit`（完整支持中文与 Unicode 输入）、`Linux X11 xdotool / scrot` 与 `Linux Wayland ydotool + wtype / grim`），桌面端默认启用，Android 与 iOS 移动端不加载。截屏自动进行 DPI 坐标映射与压缩，以多模态工具输出无缝兼容全部 4 套协议（Claude、OpenAI Responses、Gemini Interactions、Chat Completions），并在聊天界面实时内嵌桌面预览画面，支持光标/点击热区标注、多步回放、液态玻璃放大浮窗与一键「接管控制」（通过手机连接在移动端远程执行时同样可实时观看桌面画面）。
- **MCP**：连接 Streamable HTTP MCP 服务器，并将其工具提供给模型。
- **统一工具权限确认**：终端命令、桌面控制与外部 MCP 工具调用均须经用户交互确认（支持「拒绝」「仅本次允许」「本对话允许此工具」），展示风险标识（高危操作 / 只读 / 外部调用 / 桌面操控）；声明 `destructiveHint` 的破坏性工具每次调用均强制逐次确认，连续执行期间可随时点击「停止」中止。
- `AgentRunner` 在有限迭代预算内交替执行模型回合与工具调用；工具失败会以错误形式回传模型，每次调用的参数与结果都会随消息保存。

### 手机连接（局域网协同）

- **局域网直连与端到端加密**：仅接受私有局域网连接；桌面端与移动端可通过扫描配对二维码或输入 6 位一次性配对码（有效期 5 分钟，配对成功或多次失败后自动轮换）完成配对，全程采用 `X25519` 密钥交换、`HKDF-SHA256` 与 `AES-256-GCM` 端到端加密。
- **跨设备实时同步对话**：通过加密 WebSocket 对同一对话进行原地实时双向同步，支持桌面端与移动端无缝切换续聊；断线重连后自动基于同步清单补齐最新记录，并在两端平台配置不同时自动规范会话模型绑定。
- **由桌面端远程执行**：移动端可选择将对话交由已配对的桌面端执行，复用桌面端的模型配置、终端命令、桌面控制与 MCP 工具；触发权限确认时，授权弹窗将实时转发至移动端由您确认。
- **局域网全量同步与对话接力**：支持在局域网内一键拉取或推送完整加密数据快照（对话、记忆、角色卡、附件与设置），亦支持将当前对话主动接力至对端设备。

### 记忆

- 超出原始历史窗口的对话会被压缩为记忆账本：故事摘要、情绪状态、约定、已被取代与被拒绝的条目。
- 模型可调用 `remember_note` 立即记录事实，调用 `recall` 搜索旧消息与完整账本。
- 编辑、重新生成或删除被覆盖的消息会使记忆失效并自动重建。
- 提供只读记忆查看器；角色扮演对话另有专属页面（心情、关系阶段、场景、故事时间、未解决线索等）。
- 记忆会随 JSON 与 `.lumenflow` 对话导出一并迁移。
- **全局记忆**（仅普通对话）：跨对话保存关于您的长期事实与偏好，并注入每个新对话；支持手动添加、AI 去重整理、按分类浏览与清空。模型可通过工具保存或遗忘记忆，并用 `recall_other_chats` 检索过往对话。角色扮演对话与其完全隔离。

### 角色扮演与角色卡

- 内置本地化角色卡，并支持导入 XML、TXT、`.lumenflow`；提供标签与语言筛选、Token 估算、重复检测。详见[内置预设](./presets.zh_CN.md)。
- 世界书：背景与关键词触发条目，支持位置/深度、递归、互斥分组、概率、粘性/冷却、Token 预算及触发预览。
- 角色成长蓝图：阶段、指标、转换条件与阶段图。
- **角色卡工作室**：原生内置于应用的液态玻璃编辑器，支持结构化表单与原始 XML/TXT 双向编辑、世界书（导入/合并/导出、批量操作、支持成长模拟的触发测试）、成长系统与阶段图、头像/立绘自动转码、多草稿自动保存（复制/重命名/删除）、一键保存到本地预设库，以及 `.lumenflow` / `.xml` 导出。

### 数据与导出

- SQLite 存储，含外键、索引与事务；支持历史、搜索、编辑、重新生成、重新提交与会话级设置。
- 导出 TXT、JSON、PDF（内嵌思源黑体，按文档子集化）与 `.lumenflow` 归档；导入 `.lumenflow` v2.0/v2.1 与原始 JSON。参见[格式规范](./LumenFlow格式解析.md)。
- 支持通过口令加密的 `.lumenflow` v2.1 归档（PBKDF2-HMAC-SHA256 + AES-256-GCM，兼容导入旧版 v2.0）进行**整库一键备份与恢复**（SQLite 快照、全局记忆、附件、自定义角色卡、工作室草稿、用户资料及设置与凭据），以及仅设置的备份与恢复。

### 体验

- 全面使用液态玻璃组件：弹层、对话框（iOS 26 风格上下排列按钮）、分段控件、弹出菜单、输入框与导航栏。
- 浅色 / 深色 / 跟随系统，提供 8 种预设主题色，以及 4 款动态矢量头像框，在所有显示头像的位置即时生效。
- 桌面端自适应双栏布局，窄窗口自动折叠；Markdown 支持 Night Owl 代码高亮、数学公式与可点击链接。
- 本地通知、Android Live Update；Windows/Linux 专属选项仅在对应系统显示。
- 界面语言（11 种）：简体中文、English、日本語、한국어、Deutsch、Español、Français、Português、Русский、العربية、文言文。

## 默认平台

| 平台 | 默认端点 | 默认模型 |
| --- | --- | --- |
| OpenAI | `https://api.openai.com/v1` | `gpt-6.1-sol` |
| Claude | `https://api.anthropic.com/v1` | `claude-opus-5-5` |
| Google Gemini | `https://generativelanguage.googleapis.com/v1beta` | `gemini-3.8-flash` |
| DeepSeek | `https://api.deepseek.com` | `deepseek-flash` |
| Kimi | `https://api.moonshot.cn/v1` | `kimi-k3.1-pro` |
| MiniMax | `https://api.minimax.cn/v1` | `MiniMax-M3.1-Flash` |
| 智谱 AI | `https://open.bigmodel.cn/api/paas/v4` | `glm-5.3` |
| 硅基流动 | `https://api.siliconflow.cn/v1` | 用户自选 |
| 小米 MiMo | `https://api.xiaomimimo.com/v1` | `mimo-v2.6-pro` |
| Grok | `https://api.x.ai/v1` | `grok-4.7` |
| OpenRouter | `https://openrouter.ai/api/v1` | 用户自选 |
| LM Studio | `http://YOUR_LM-STUDIO_ADDRESS:PORT/v1` | 用户自选 |
| 其他 | `https://YOUR_LLM_ADDRESS/v1` | 用户自选 |

其他默认值：温度 `0.7`，最大 Token `8192`（Gemini 上限 65,536），历史 30 轮（最多 60 条消息），默认开启记忆压缩，默认平台 OpenAI。

## 项目结构

```text
lib/
├── main.dart              # 入口，延后初始化服务与窗口
├── ai/                    # Agent 循环、平台适配器、MCP 客户端、内置工具、传输层
├── controllers/           # 聊天界面与流式发送控制器
├── design_system/         # 液态玻璃 Token、表面、弹层、对话框、控件、动效
├── l10n/                  # ARB 文件与生成的本地化代码
├── models/                # 会话、消息、记忆、平台、预设、世界书、成长模型
├── screens/               # 聊天、设置、工具、手机连接、二维码扫描页、预设、记忆查看器、桌面外壳
├── services/              # AI 服务、SQLite、记忆、归档、世界书、局域网手机连接、设置
├── utils/                 # 工具函数与代码高亮主题
└── widgets/               # 消息气泡、设置页脚手架、预设视图
assets/                    # 字体、提示词/预设、平台图标
```

## 构建

环境要求：

- Flutter 3.50+ / Dart 3.14+
- Android：Android SDK 37、JDK 21（minSdk 29）
- Windows：Visual Studio 2022（使用 C++ 的桌面开发，含 C++ ATL）
- Linux：GTK 3、clang、cmake、ninja、pkg-config、`libsecret-1-dev`（运行时需 Secret Service 钥匙环服务）
- macOS / iOS：需在 macOS 主机上使用 Xcode

```bash
flutter pub get
flutter run                 # 在已连接设备/桌面上以调试模式运行
```

发布打包（会注入关于页显示的构建日期）：

```bash
chmod +x ./build.sh && ./build.sh   # Linux / macOS / iOS / Android
```

```powershell
./build.ps1                         # Windows
```

Android 发布签名读取自 `android/key.properties`。

### macOS 与 iOS 签名

仓库不包含任何分发证书。

- **macOS**：`./build.sh` 生成 ad-hoc 签名、**未公证**的 DMG。若被 Gatekeeper 拦截，执行 `xattr -cr /Applications/LumenFlow.app`，或在「系统设置 → 隐私与安全性」中点击「仍要打开」。
- **iOS**：真机构建需自备签名团队。未签名 `.ipa`（`--no-codesign`）无法在普通设备上安装，需使用 TrollStore、AppSync Unified、Sideloadly 或 AltStore。上架 App Store / TestFlight 需付费开发者账号。

### 说明

- 内置 CJK 字体约增加 21 MB 源资源（APK 中会被压缩）。
- Windows/Linux 上 Flutter 通过 Impeller 的 OpenGL ES 后端渲染，因此默认使用调校后的 2D 玻璃；在性能足够的 GPU 上可于「外观」设置中开启「高级 3D 液态玻璃」。

## 错误处理

- 网络、超时、TLS 及 HTTP 429/5xx/529 等瞬时错误会在输出开始前按指数退避重试。
- 工具失败会作为结果回传给模型，而不是中止整个回合。
- 平台错误会映射为本地化提示；预设加载问题会列在预设管理中，不会阻塞启动。
- `.lumenflow` 导入会拒绝不安全路径、错误格式及大小/SHA-256 不匹配；损坏的世界书、成长配置或图片只会被跳过并给出警告。

## 参与贡献

欢迎提交 Issue 与 Pull Request。请保持改动聚焦，提交前运行 `flutter analyze` 与 `flutter test`；涉及平台或协议的改动请附上相关 API 文档链接。

## 许可证

应用源码采用 [MIT](../LICENSE) 许可。内置思源黑体（Noto Sans SC）采用 SIL OFL 1.1（[assets/fonts/OFL.txt](../assets/fonts/OFL.txt)），仅适用于字体文件本身。

## 致谢

- [Flutter](https://flutter.dev/)、`cupertino_ui`、`material_ui` 与 [`liquid_glass_widgets`](https://pub.dev/packages/liquid_glass_widgets)
- AI 平台：OpenAI、Anthropic、Google、DeepSeek、月之暗面、MiniMax、智谱、硅基流动、小米、xAI、OpenRouter、LM Studio
- [Noto Sans SC](https://fonts.google.com/noto/specimen/Noto+Sans+SC)（OFL 1.1）、[Cupertino Icons](https://pub.dev/packages/cupertino_icons)
- [Model Context Protocol](https://modelcontextprotocol.io/)

## 赞助

![赞助码](../assets/collection_code.png)

若本应用对您有所帮助，欢迎扫描上方二维码支持持续开发。
