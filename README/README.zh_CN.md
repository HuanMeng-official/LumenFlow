![LumenFlow](./img/cover.png)

[English Version](../README.md) | [中文版本](./README.zh_CN.md)

![Flutter](https://img.shields.io/badge/Flutter-3.50+-02569B?logo=flutter&logoColor=white)
![Platforms](https://img.shields.io/badge/Android%20%7C%20iOS%20%7C%20Windows%20%7C%20Linux%20%7C%20macOS-555)
![License](https://img.shields.io/badge/License-MIT-green)

## 亮点

- **13 个 AI 平台、4 种协议**：支持 OpenAI、Claude、Gemini、DeepSeek、Kimi、MiniMax、智谱 AI、硅基流动、小米 MiMo、Grok、OpenRouter、LM Studio 及任意 OpenAI 兼容端点。
- **本地离线语音（ASR 与 TTS）**：内置 ONNX Runtime，按需下载 **Whisper Small**、**Matcha ZH/EN**、**Supertonic 3** 与 **Silero VAD**，100% 离线完成多语种语音转文字与消息朗读。
- **图像生成与 ComfyUI**：支持在对话中直接或自动调用 GPT Image、Gemini、Imagen、兼容中转站及本地/局域网 ComfyUI 生成与编辑图像。
- **Agent 工具与 MCP**：支持多工具并发执行、内置常用工具、可配置 13 引擎网页搜索、可导入技能包、桌面端终端与桌面控制，以及 MCP 服务器，统一配备交互式权限确认。
- **手机连接（局域网协同）**：同一 Wi-Fi 下端到端加密配对，支持电脑与手机实时续聊、全量同步及远程桌面工具执行。
- **长对话记忆与角色扮演**：自动滚动摘要、跨对话全局记忆、角色卡与世界书、角色成长阶段，并内置原生角色卡工作室。
- **本地优先与液态玻璃界面**：后台独立 SQLite 引擎与全文检索、系统级凭据加密、Mermaid 流程图与 SVG 富媒体渲染、全平台系统代理支持，以及 iOS 26 / macOS 26 风格界面。

## 功能

### AI 对话与网络

- **多平台独立配置**：各平台可分别设置端点、API 密钥、默认模型与启用状态，支持一键拉取最新模型列表。
- **深度思考与多模态**：流式输出回答与思考过程（默认折叠，可在设置中开启自动展开），支持图片、视频、音频、PDF 与文本附件输入。
- **Markdown 富媒体渲染**：除 LaTeX 公式与代码高亮外，原生渲染 **Mermaid 流程图 / 时序图**与安全净化后的 **SVG 矢量图**，支持预览/源码切换、浅深色画布切换、全屏缩放与一键导出 PNG。
- **全平台系统代理**：无需开启 TUN 模式，自动遵循 Windows、macOS、Linux、Android 与 iOS 系统代理设置，并自动绕过本机与局域网地址。
- **稳定流式体验**：支持 Claude 提示词缓存、自动生成标题、瞬时错误自动重试与即时停止。

| 协议 | 平台 |
| --- | --- |
| Responses API | OpenAI、Grok、OpenRouter、LM Studio |
| Claude Messages | Claude |
| Gemini Interactions | Google Gemini |
| Chat Completions | DeepSeek、Kimi、MiniMax、智谱 AI、硅基流动、小米 MiMo、其他 |

> 默认端点与模型 ID 仅作初始参考，可随时点击「刷新模型」或手动编辑平台配置。

### 本地离线语音（ASR 与 TTS）

- **内嵌跨平台运行时**：五端原生内嵌 sherpa-onnx 并运行于独立后台 Isolate；严格分配线程配额（VAD 固定 1 线程，ASR / TTS 限制 2–4 线程防止调度至能效小核）。
- **离线语音输入（ASR）**：录音端直采 16 kHz 单声道 PCM 实时转 Float32，配合常驻 Silero VAD 与 Whisper Small 分段转写拼接。
- **多语种离线朗读（TTS）**：自动按句路由——中文与中英混排走 **Matcha ZH/EN**（内置词典感知的英文复合词/缩写拆读），其余 31 门外语走 **Supertonic 3 (INT8)**；跨语种切换时先释放旧 Session 再加载新模型避免双模型占内存；严格单句推理，按标点切短句，播一句同时后台预合成下一句。
- **应用内模型管理**：提供国内加速镜像与官方源一键切换、多源自动回退、SHA-256 完整性校验、带 `If-Range` 保护的断点续传、离线导入压缩包/目录及快速试听/录音测试。

### 图像生成

- **云端与中转站模型**：支持 OpenAI GPT Image / DALL-E（可选宽松内容过滤）、Google Gemini 原生图像模型、Imagen 及兼容聚合中转站。
- **ComfyUI 接入**：支持连接本地或局域网 ComfyUI 服务，提供开箱即用的**标准模式**（自动获取模型、配置步数/CFG/尺寸/反向提示词）与**自定义工作流模式**（导入 ComfyUI API 格式 JSON，支持自动节点识别、占位符替换、参考图上传及停止中断）。
- **对话自动联动**：任意对话模型均可按需自动调用图像生成，结果以内联大图卡片展示并支持一键保存；同时自动回传给视觉模型审阅，确保回复描述与真实画面一致。

### 工具、网页搜索与 MCP

| 能力 | 说明 |
| --- | --- |
| **网页搜索与抓取** | 支持自由启停与配置 13 种引擎：6 种免密钥直连（Bing、百度、DuckDuckGo、Yahoo、搜狗、Wikipedia）与 7 种接口及自定义实例（Google Custom Search、Serper、Tavily、Brave Search、Exa、博查、SearXNG），并发检索融合并提取干净正文。 |
| **内置常用工具** | 当前时间、日期计算、农历换算、计算器、文本对比与统计、单位换算、三卡组织汇率换算、位置与地理编码（系统定位权限优先，支持直连 IP 兜底）、MET Norway 全球天气预报、用户资料与附件读取。 |
| **AI 技能（Skills）** | 支持导入独立 `SKILL.md` 或 `.zip` / `.skill` 技能包，模型按需加载指令与参考文档。 |
| **桌面终端命令** | 仅桌面端可用（Windows 支持 PowerShell 7+ 与 Git Bash；macOS / Linux 支持 bash / zsh / sh）。 |
| **桌面控制（Computer Use）** | 仅桌面端可用，支持屏幕观察与键鼠自动化（覆盖 Windows、macOS 及 Linux X11 / Wayland），聊天内实时展示桌面预览卡片，支持多步回放与一键接管。 |
| **MCP 服务器** | 支持接入 Streamable HTTP MCP 服务器，将外部工具开放给对话模型。 |

终端命令、桌面控制与外部 MCP 调用均需经用户交互确认（拒绝 / 仅本次允许 / 本对话允许），并清晰标注风险级别。彼此独立的只读工具支持并发执行（最多 5 路并行），显著提升多步检索与分析效率。

### 手机连接（局域网协同）

- **局域网加密配对**：仅限同一局域网直连，支持扫码或 6 位一次性配对码建立端到端加密连接。
- **跨设备实时续聊**：电脑与手机在同一对话内原地双向同步，断线重连后自动补齐最新记录。
- **远程桌面执行**：移动端可将对话交由已配对电脑执行，复用电脑端模型配置、终端、桌面控制与 MCP，权限确认弹窗实时转发至手机端处理。
- **局域网全量同步**：支持在配对设备间一键拉取或推送完整加密数据快照。

### 记忆与角色扮演

- **长对话滚动记忆**：自动将超出窗口的历史对话压缩为摘要、情绪状态与约定账本，支持按需检索与角色扮演专属状态页。
- **跨对话全局记忆**：在普通对话间记住您的长期偏好与事实（与角色扮演完全隔离），支持 AI 去重与分类管理。
- **角色卡与世界书**：内置多语言角色卡并支持导入 XML、TXT 与 `.lumenflow`，配备关键词世界书与角色成长阶段。详见[内置预设](./presets.zh_CN.md)。
- **角色卡工作室**：内置液态玻璃编辑器，支持结构化表单与原始文本双模式编辑、世界书触发测试、成长蓝图、多草稿自动保存与导出。

### 数据、安全与体验

- **流畅本地存储**：独立后台 SQLite 引擎与全文检索，支持长对话分页加载、历史编辑重生成及生成图/预览图本地管理。
- **加密凭据与整库备份**：平台密钥、搜索引擎密钥与 MCP 请求头统一存入系统级加密存储；支持导出 TXT、JSON、PDF 与 `.lumenflow`，以及口令加密的整库一键备份与恢复。参见[格式规范](./LumenFlow格式解析.md)。
- **液态玻璃与桌面端交互体验**：浅色 / 深色 / 跟随系统主题、8 种主题色、4 款动态头像框、桌面端自适应双栏布局、桌面快捷键（`Enter` 发送、`Shift+Enter` 换行、`Ctrl/Cmd+T` 新建对话、`Ctrl/Cmd+,` 设置）、剪贴板直接贴图/贴文件（`Ctrl/Cmd+V`）、文件拖拽上传、Markdown 数学公式与代码高亮、本地通知与 Android Live Update。
- **11 种界面语言**：简体中文、English、日本語、한국어、Deutsch、Español、Français、Português、Русский、العربية、文言文。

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

其他默认值：温度 `0.7`，最大 Token `8192`（Gemini 上限 `65536`），历史 30 轮（60 条消息），默认开启记忆压缩，默认平台 OpenAI。

## 项目结构

```text
lib/
├── main.dart              # 应用入口、系统代理与延后初始化
├── ai/                    # Agent 循环、平台适配器、图像/ComfyUI 客户端、MCP 与内置工具
├── controllers/           # 聊天界面与流式发送控制器
├── design_system/         # 液态玻璃 Token、表面、弹层、对话框与控件
├── l10n/                  # ARB 多语言资源与生成代码
├── models/                # 会话、消息、记忆、平台、预设与世界书模型
├── screens/               # 聊天、设置、本地语音、工具管理、手机连接、预设与工作室页面
├── services/              # AI 服务、SQLite 后台引擎、本地语音运行时与模型管理、记忆、归档、系统代理与手机连接
├── utils/                 # Markdown 公式、文件工具与主题配置
└── widgets/               # 消息气泡、预览卡片与设置弹层组件
assets/                    # 字体、内置预设与平台图标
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
flutter run                 # 在已连接设备或桌面端调试运行
```

发布打包：

```bash
chmod +x ./build.sh && ./build.sh   # Linux / macOS / iOS / Android
```

```powershell
./build.ps1                         # Windows
```

Android 发布签名读取自 `android/key.properties`。

### macOS 与 iOS 签名

仓库不包含任何分发证书。

- **macOS**：`./build.sh` 生成 ad-hoc 签名、未公证的 DMG。若被 Gatekeeper 拦截，可执行 `xattr -cr /Applications/LumenFlow.app`，或在「系统设置 → 隐私与安全性」中点击「仍要打开」。
- **iOS**：真机构建需自备签名团队。未签名 `.ipa`（`--no-codesign`）需使用 TrollStore、AppSync Unified、Sideloadly 或 AltStore 安装；上架 App Store / TestFlight 需付费开发者账号。

### 说明

- 内置 CJK 字体约增加 21 MB 源资源（发布包中会被压缩）。
- 全平台统一采用均衡流畅的标准液态玻璃渲染，并自动遵循系统的「降低透明度」辅助功能设置。

## 参与贡献

欢迎提交 Issue 与 Pull Request。请保持改动聚焦，提交前运行 `flutter analyze` 与 `flutter test`；涉及平台或协议改动时请附上官方 API 文档链接。

## 许可证

应用源码采用 [MIT](../LICENSE) 许可。内置思源黑体（Noto Sans SC）采用 SIL OFL 1.1（[assets/fonts/OFL.txt](../assets/fonts/OFL.txt)），仅适用于字体文件本身。

## 致谢

- [Flutter](https://flutter.dev/)、[cupertino_ui](https://pub.dev/packages/cupertino_ui)、[material_ui](https://pub.dev/packages/material_ui) 与 [liquid_glass_widgets](https://pub.dev/packages/liquid_glass_widgets)
- [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) 与 [ONNX Runtime](https://onnxruntime.ai/)
- AI 平台：[OpenAI](https://openai.com/)、[Anthropic](https://www.anthropic.com/)、[Google](https://ai.google.dev/)、[DeepSeek](https://www.deepseek.com/)、[月之暗面](https://www.moonshot.cn/)、[MiniMax](https://www.minimaxi.com/)、[智谱](https://open.bigmodel.cn/)、[硅基流动](https://siliconflow.cn/)、[小米 MiMo](https://xiaomimimo.com/)、[SpaceXSI](https://x.ai/)、[OpenRouter](https://openrouter.ai/)、[LM Studio](https://lmstudio.ai/)
- [Noto Sans SC](https://fonts.google.com/noto/specimen/Noto+Sans+SC)（OFL 1.1）、[Cupertino Icons](https://pub.dev/packages/cupertino_icons)
- [Model Context Protocol](https://modelcontextprotocol.io/)
- 天气与地理定位数据：[MET Norway](https://api.met.no/)（CC BY 4.0）、[Open-Meteo](https://open-meteo.com/)、[OpenStreetMap Nominatim](https://nominatim.openstreetmap.org/)、[BigDataCloud](https://www.bigdatacloud.com/)、[Photon](https://photon.komoot.io/)、[GeoJS](https://www.geojs.io/)、[ipwho.is](https://ipwho.is/) 与 [ipinfo.io](https://ipinfo.io/)
- 汇率数据：[daily-exchange-rates](https://github.com/cary17/daily-exchange-rates)（聚合自[银联](https://www.unionpayintl.com/)、[Visa](https://www.visa.com/) 与 [Mastercard](https://www.mastercard.com/) 官方每日汇率）

## 赞助

![赞助码](../assets/collection_code.png)

若本应用对您有所帮助，欢迎扫描上方二维码支持持续开发。
