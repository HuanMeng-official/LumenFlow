![LumenFlow](./img/cover.png)

> 基于 Flutter 构建的本地优先跨平台 AI 聊天客户端。支持 13 种平台类型、流式对话、有界工具调用循环、MCP 工具、长会话记忆、带世界书与头像的角色卡、带数学公式和语法高亮的 Markdown、SQLite 本地存储，以及使用内置中文字体的 PDF 导出。

[English Version](../README.md) | [中文版本](./README.zh_CN.md)

## 概述

LumenFlow（中文名：流光）是一款使用 Flutter 构建的 AI 聊天应用，支持 Android、iOS、Windows、Linux 和 macOS。它把多平台模型接入、有界工具调用循环、本地 SQLite 存储、带世界书的角色卡和 Cupertino 风格界面整合在一起。

- **许可证**：MIT（内置 Noto Sans SC 字体为 OFL-1.1）
- **UI 技术栈**：Flutter 3.47.8 / Dart 3.13.7，`material_ui`、`cupertino_ui`
- **Android 基线**：compileSdk 37.2、targetSdk 37、minSdk 29（Android 10+）

## 功能特性

### AI 与平台

- **13 种平台类型统一收口于 4 套协议栈**：OpenAI、Claude、Google Gemini、DeepSeek、Kimi、MiniMax、智谱 AI、硅基流动、小米 MiMo、Grok、OpenRouter、LM Studio、其他（OpenAI 兼容）全部共用同一套协议层，统一承接流式对话、多模态输入、工具调用、记忆更新与自动标题生成。
- **多平台管理**：每个平台独立保存端点、API Key（本地 `LM Studio` 与 `其他` 端点允许空 Key）、模型列表、默认模型和启用状态。
- **模型列表刷新**：从支持的平台 API 拉取模型（Gemini 使用 `x-goog-api-key` 请求头，小米 MiMo 附加 `api-key` 请求头）并选择默认模型。
- **流式响应**：全平台逐步输出正文和思考内容。
- **思考模式**：按平台协议适配推理参数并展示推理摘要（如 OpenAI 推理强度、Claude 自适应思考 + `output_config.effort`、Gemini `thinking_level`、Grok `reasoning_effort` 以及 DeepSeek/智谱/Kimi/MiMo/MiniMax/硅基流动思考开关）。
- **Claude 提示词缓存**：稳定的系统提示词以 content block 形式发送，并带 `cache_control: ephemeral`。
- **自动标题**：经统一协议层根据最近消息自动生成对话标题。
- **重试与取消**：对瞬时 HTTP 429/5xx/529、网络/超时异常，以及尚未输出内容前的 SSE 内联错误帧（如 503/529/429）做指数退避重试；取消流订阅会联动 `CancellationToken` 立即中断退避等待、SSE 读取与工具执行。

### 工具调用与 MCP

- **内置工具**：当前时间、日期计算、农历换算、计算器、文本对比、文本统计、单位换算、用户资料查询。
- **用户资料工具**：模型需要称呼、性别或生日时，按需调用 `builtin__get_user_profile`；内置系统提示词不写入这些个人信息。
- **MCP 工具**：连接 Streamable HTTP MCP 服务器，发现并暴露其工具。
- **统一工具循环**：`AgentRunner` 在模型回合和工具执行之间交替，并限制最大迭代次数。
- **多模态与工具调用协同**：文本附件以请求级 ID 列入紧凑清单，由 `builtin__read_attachment` 按需分页读取；图片、PDF、音视频等二进制附件在同一请求中直接编码为各协议原生多模态块，支持混合附件与工具调用在同一轮内协同工作。
- **顺序工具调用**：同一轮模型返回多个工具调用时，按顺序执行并统一回传结果。
- **工具过程可见**：每轮 AI 回复会把工具调用记录在可展开的思考区里，包含参数和结果；记录随消息持久化，切换对话后仍可查看。
- **按协议适配**：
  - Chat Completions：DeepSeek、Kimi、MiniMax、智谱、硅基流动、小米 MiMo、其他
  - Responses API：OpenAI、Grok、OpenRouter、LM Studio
  - Claude Messages：Claude
  - Gemini Interactions：Gemini
- **工具错误回传**：工具执行失败会作为错误结果返回给模型，而不是直接中断整个回合。

### 记忆与长对话

- **滚动记忆**：超过原文历史窗口的对话会压缩成前情梗概、当前关系/情绪，以及约定、事实和结论账本。
- **硬记忆**：约定、规则和结论尽量保留原话；已废止条目保留但不注入。被否方案和理由单独记录，避免重复提出。
- **自动维护**：回复完成后在后台更新记忆；发送前如果旧消息即将滑出窗口，会短暂等待整理完成。
- **主动便签**：对话模型可以调用 `remember_note`，在事件发生的当下记录新约定、关键事实、情绪转折或被否方案；下一次维护时会优先合并进账本，而不是等后台窗口。
- **按需检索**：旧消息滑出原文窗口后，模型可以调用 `recall`，用简短关键词搜索旧消息和完整记忆账本（包括已废止、已否决条目）。只有存在可检索的旧内容时才会暴露这个工具。
- **自动失效**：编辑、重新生成或删除被记忆覆盖的消息会让记忆失效并触发重建。
- **只读查看器**：聊天页 `⋯` 菜单 → **查看记忆**，展示前情、情绪、约定、已废止条目、被否方案和待合并便签，不提供编辑。
- **角色扮演记忆页**：使用角色卡的对话会显示专属页面，包含角色资料、心情、关系阶段、当前场景、故事时间、角色自身状态（伤势、衣着、姿势与当前目的）、亲密度变化、本次新增记忆和未完成的事，方便确认剧情状态。
- **随对话导出**：JSON 与 `.lumenflow` 对话导出包含记忆和待合并的主动便签；导入时重映射消息 ID 并恢复。

### 数据与导出

- **SQLite 存储**：外键、索引和事务。
- **对话管理**：历史列表、消息搜索、编辑、重新生成、重新提交、删除和对话级设置。
- **附件处理**：通过统一的 `AttachmentEncoder` 处理图片、视频、音频、PDF 和文本内容提取（总计上限 50 MB，二进制媒体 25 MB，纯文本提取 10 MB）。
- **导出格式**：TXT、JSON、PDF、`.lumenflow` 归档。JSON 与 `.lumenflow` 对话导出包含滚动记忆和待合并的主动便签；`.lumenflow` 可附带当前角色卡（含 `world_info.json`、`growth.json`、头像、立绘与阶段专属图片）及其附件。
- **对话导入**：`.lumenflow` v2 归档和裸 JSON 会话；本地缺少角色卡时，可从内嵌角色卡确认重建。导入的记忆会重映射消息 ID 后恢复。
  - [LumenFlow 格式说明](./LumenFlow格式解析.md)
- **PDF 导出**：嵌入 Noto Sans SC，按实际使用字符做字体子集。
- **设置备份**：导出/导入 `.lumenflow` 设置归档。

### 使用体验

- **Cupertino 风格界面**：支持亮色、暗色和跟随系统主题。
- **用户资料**：头像、用户名、性别、生日。
- **预设提示词与角色扮演**：内置多语言角色卡，支持导入 XML、TXT、`.lumenflow` 用户角色卡；可编辑元数据、查看世界书激活预览、使用头像与全身立绘、按语言/标签筛选、估算 token、检测重复和保存会话快照。
- **角色卡生成器**：本地网页，提供角色字段、世界书高级编辑与激活测试、角色成长蓝图与阶段图片编辑、条目搜索/批量操作、多草稿存储（IndexedDB 并支持 `localStorage` 兜底）、元数据/头像/立绘处理、角色卡可视化预览和 `.lumenflow` 导出。
- **Markdown 增强**：代码块支持 Night Owl 语法高亮、复制/下载，行内代码独立配色，并支持行内与块级数学公式。
- **自适应布局**：桌面端默认两栏；窗口变窄时自动退回单栏。
- **本地通知**：重要事件通知；Android 支持 Live Update。
- **本地优先**：对话内容和 API Key 保存在设备本地。

## AI 平台

| 平台 | API 类型 | 默认端点 | 默认模型 | 工具协议 |
| --- | --- | --- | --- | --- |
| OpenAI | Responses | `https://api.openai.com/v1` | `gpt-6.1-sol` | Responses |
| Claude | Messages | `https://api.anthropic.com/v1` | `claude-opus-5-5` | Messages |
| Google Gemini | Interactions | `https://generativelanguage.googleapis.com/v1beta` | `gemini-3.8-flash` | Interactions |
| DeepSeek | Chat Completions | `https://api.deepseek.com` | `deepseek-flash` | Chat Completions |
| Kimi | Chat Completions | `https://api.moonshot.cn/v1` | `kimi-k3.1-pro` | Chat Completions |
| MiniMax | Chat Completions | `https://api.minimax.cn/v1` | `MiniMax-M3.1-Flash` | Chat Completions |
| 智谱 AI | Chat Completions | `https://open.bigmodel.cn/api/paas/v4` | `glm-5.3` | Chat Completions |
| 硅基流动 | Chat Completions | `https://api.siliconflow.cn/v1` | 模型列表 / 用户选择 | Chat Completions |
| 小米 MiMo | Chat Completions | `https://api.xiaomimimo.com/v1` | `mimo-v2.6-pro` | Chat Completions |
| Grok | Responses | `https://api.x.ai/v1` | `grok-4.7` | Responses |
| OpenRouter | Responses | `https://openrouter.ai/api/v1` | 模型列表 / 用户选择 | Responses |
| LM Studio | Responses | `http://YOUR_LM-STUDIO_ADDRESS:PORT/v1` | 模型列表 / 用户选择 | Responses |
| 其他 | Chat Completions | `https://YOUR_LLM_ADDRESS/v1` | 模型列表 / 用户选择 | Chat Completions |

> 端点和模型 ID 只是默认值。各平台 API 和模型目录变化较快，请使用模型刷新功能或直接编辑平台配置。

### 其他默认值

- **温度**：`0.7`
- **最大 Tokens**：`8192`（Gemini 同步请求上限为 65,536）
- **历史上下文**：默认 30 轮（最多 60 条消息）
- **记忆压缩**：默认开启（需先启用历史对话）
- **默认平台**：OpenAI

## 项目结构

```text
lib/
├── main.dart                         # 应用入口
├── ai/
│   ├── agent/
│   │   └── agent_runner.dart         # 模型 ↔ 工具执行循环
│   ├── contracts/                    # 与平台无关的请求/消息/多模态内容块/工具/事件/取消令牌类型
│   ├── mcp/                          # MCP 客户端、模型和工具管理
│   ├── providers/
│   │   ├── ai_provider_factory.dart  # 将全部 13 种平台映射到 4 套协议实现的统一工厂
│   │   ├── chat_completions_profile.dart
│   │   ├── chat_completions_tool_provider.dart
│   │   ├── responses_tool_provider.dart
│   │   ├── claude_tool_provider.dart
│   │   └── gemini_tool_provider.dart
│   ├── tools/                        # 内置时间、计算器、文本、附件、记忆便签和检索工具
│   └── transport/
│       ├── attachment_encoder.dart   # 统一多模态与文本附件编码器
│       └── sse_decoder.dart          # 增量 SSE 解析
├── controllers/
│   ├── chat_screen_controller.dart   # 桌面壳与嵌入聊天区的窄接口
│   └── chat_send_controller.dart     # 单次流式发送生命周期
├── l10n/                             # ARB 文件和生成的本地化代码
├── models/                           # 对话、消息、附件、记忆、平台、用户资料、预设、世界书、成长蓝图模型
├── screens/                          # 聊天、对话、设置、工具、资料、预设管理、世界书预览、记忆查看页面
├── services/
│   ├── ai_service.dart               # 统一 AI 入口（流式/同步对话、多模态、工具、记忆更新、标题生成）
│   ├── tool_chat_service.dart        # 桥接 AIService 与 AgentRunner 并绑定 CancellationToken
│   ├── platform_model_fetcher.dart   # 平台模型列表拉取
│   ├── character_growth_engine.dart  # 角色成长状态推进与阶段人格覆盖评估
│   ├── conversation_database.dart    # SQLite 结构与持久化
│   ├── conversation_service.dart     # 对话 CRUD 与导入导出
│   ├── conversation_archive_payload.dart # 对话 `.lumenflow` payload 构建/解析
│   ├── lumenflow_archive.dart        # v2 ZIP manifest、哈希、上限与路径校验
│   ├── world_info_service.dart       # 世界书解析、激活、预算与格式化
│   ├── avatar_service.dart           # PNG 校验、缩放与编码
│   ├── memory_service.dart           # 滚动记忆覆盖、更新与注入
│   ├── memory_recall.dart            # 旧消息与记忆账本的本地检索
│   ├── memory_policy.dart            # 窗口/覆盖/chunk 策略
│   ├── memory_prompt.dart            # <memory> 块与更新 prompt
│   ├── memory_update.dart            # 模型输出解析与账本合并
│   ├── memory_transfer.dart          # 导入时消息 ID/指纹重映射
│   ├── conversation_memory_store.dart # SQLite 记忆存储适配
│   ├── system_prompt_builder.dart    # 基础/自定义/预设/指令/世界书/记忆拼接
│   ├── prompt_service.dart           # 预设加载、校验、归档导入导出
│   ├── preset_repository.dart        # 聊天与设置共享的预设状态
│   ├── settings_service.dart         # 设置与当前平台快照
│   └── ...                           # 文件、通知、实时更新、HTTP 服务
├── utils/
│   ├── app_theme.dart                # Cupertino/Material 主题和字体
│   ├── code_highlight_theme.dart     # Night Owl 语法高亮主题
│   ├── markdown_math.dart            # 行内/块级数学公式预处理与构建
│   ├── memory_fingerprint.dart       # 被覆盖消息的内容指纹
│   ├── preset_*.dart                 # 预设筛选、图标、标签、token 估算
│   ├── lumenflow_error_messages.dart # 归档/世界书/头像的本地化错误
│   └── path_utils.dart               # 跨平台数据目录
└── widgets/                          # 聊天输入、消息气泡、预设编辑、头像、设置组件
```

## 关键依赖

| 包 | 用途 |
| --- | --- |
| `material_ui` / `cupertino_ui` | 独立发布的 Material 和 Cupertino 设计系统 |
| `http` | 平台 API 和 MCP HTTP 传输 |
| `sqlite3` | 对话、消息、附件、记忆和设置存储 |
| `shared_preferences` | 轻量设置存储 |
| `file_picker` / `image_picker` | 文件和图片选择 |
| `pdf` / `archive` | PDF 生成和 `.lumenflow` ZIP 容器 |
| `flutter_markdown_plus` | Markdown 渲染 |
| `flutter_highlight` | 代码块语法高亮 |
| `flutter_math_fork` | 行内与块级数学公式排版 |
| `crypto` / `xml` | 哈希、记忆指纹与 XML 角色卡校验 |
| `path` / `charset` | 跨平台路径和文本解码 |
| `flutter_svg` | 平台图标和矢量 UI 资源 |
| `flutter_local_notifications` | 本地通知 |
| `window_manager` | 桌面窗口配置 |
| `flutter_localizations` / `intl` | 基于 ARB 的本地化 |

## 架构

LumenFlow 采用分层、本地优先的架构：

```text
UI（screens/widgets）
        │
        └── ChatSendController ──► AIService ──► AttachmentEncoder
                                       │
                                       └── ToolChatService（CancellationToken）
                                               │
                                               └── AgentRunner ──► AIProviderFactory（4 套协议 Provider）──► HTTP
                                                       │
                                                       └── AIToolExecutor（内置工具 + MCP）
```

- **UI 层**：Cupertino 风格页面和可复用组件。
- **应用层**：`AIService` 负责系统提示词拼接、历史截断、附件编码（`AttachmentEncoder`）、工具装配与本地化错误映射；`ChatSendController` 管理单次发送与流式生命周期。
- **执行与工具层**：`ToolChatService` 将流取消事件绑定到 `CancellationToken`，驱动 `AgentRunner` 同时承接流式对话与单轮聚合请求（`sendMessage`、记忆更新、标题生成）；`CompositeToolExecutor` 合并内置工具与已启用的 MCP 工具。
- **协议层**：`AIProviderFactory` 将全部 13 种平台映射到 4 套流式/多模态/工具适配器（`ChatCompletionsToolProvider`、`ResponsesToolProvider`、`ClaudeToolProvider`、`GeminiToolProvider`），统一提供首帧前重试与增量 SSE 解析。
- **数据层**：SQLite 保存对话、消息、附件和记忆；`SettingsService` 管理配置和当前平台解析。
- **记忆层**：`MemoryService` 校验覆盖范围和指纹，把旧消息滚动整理成 `ConversationMemory`，合并 `remember_note` 主动便签，并把 `<memory>` 块追加到 system prompt 末尾。`MemoryRecallService` 负责对旧消息和完整账本做本地按需检索。账本存在 SQLite 中，随对话导出。
- **归档层**：`LumenflowArchive` 读写 v2 ZIP 容器，校验 manifest、大小上限、路径和 SHA-256；`ConversationArchivePayload` 构建/解析对话 payload；`WorldInfoService` 解析、激活和格式化世界书；`AvatarService` 校验并归一化 PNG 头像。
- **预设层**：`PromptService` 加载内置多语言角色卡和用户角色卡，处理 XML/TXT 与 `.lumenflow` 导入导出，并加载世界书和头像；`PresetRepository` 在聊天页与设置页之间共享加载状态。
- **本地化层**：由 ARB 文件生成 `AppLocalizations`。

### Provider 协议适配

- **Chat Completions**：兼容 OpenAI 的 `chat/completions` 流式响应、`tool_calls` / `tool` 消息、多模态 `image_url`（智谱额外支持原生 `video_url` 与 PDF `file_url`）、工具调用轮次的 `reasoning_content` 回传，以及按平台定制的 Profile 规则（DeepSeek 思考/强度、Kimi K2.5+/K3 省略 `temperature`、MiniMax 顶层 `reasoning_split` + `reasoning_details` 增量去重 + `(0, 1]` 温度钳制、智谱 GLM-5.3/5.4+ 强制思考与 `[0, 1]` 钳制、硅基流动 `enable_thinking`/`thinking_budget`、小米 MiMo `api-key` 请求头与显式思考开关、纯净通用 `Other`）。
- **Responses API**：类型化输出项、多模态 `input_image` 与 PDF `input_file`、`function_call` / `function_call_output`、item ID 与完成事件去重、OpenAI 推理模型自动省略 `temperature`、xAI Grok `reasoning_effort` 与多轮工具调用 `reasoning.encrypted_content` 原样回传、OpenRouter `X-Title` 归因头以及本地 LM Studio 无 Key 直连。
- **Claude Messages**：`tool_use` / `tool_result`、原生图片（`jpeg`/`png`/`gif`/`webp`）与 PDF（`document`）内容块、自动合并相邻同角色消息并剥离孤立前置 `assistant` 轮次、自适应思考（`thinking.type=adaptive` + `output_config.effort`）与旧版 `budget_tokens`、系统提示词 `cache_control: ephemeral` 缓存断点、思考/签名内容块回放、流式 JSON 参数增量及 `overloaded_error`（529）重试。
- **Gemini Interactions**：`/v1beta/interactions`、`x-goog-api-key` 鉴权、step 事件（`step.start`/`step.delta`/`step.stop`）、思考摘要、原生 `image`/`video`/`audio`/`document` 多模态块、函数调用、`previous_interaction_id` + `function_result` 服务端状态续轮，以及无工具请求自动 `store: false`。

## 配置

1. 打开 **设置 → 平台与模型**。
2. 添加平台或编辑已有平台。
3. 填写端点和 API Key。
4. 刷新模型列表，或手动输入模型 ID。
5. 选择默认模型。
6. 保存后点击平台卡片，将其设为当前平台。

每个平台独立保存端点、凭据、模型列表和参数。单平台 API 设置页面仍然保留。

### 工具管理

打开 **设置 → 工具管理**：

- 启用/禁用内置工具，包括按需读取的用户资料工具。
- 添加 MCP 服务器，填写 Streamable HTTP JSON-RPC 端点和可选自定义请求头。
- 查看哪些平台支持工具调用。
- 记忆工具（`remember_note`、`recall`）显示在顶部，只读展示，不单独提供开关，随「记忆压缩」自动启用。

MCP 工具会带上服务器前缀，避免不同服务器的同名工具冲突。

### 记忆压缩

打开 **设置 → 历史对话**：

- **启用历史对话** 必须先开启，记忆才会工作。
- **记忆压缩** 默认开启。长对话会自动整理前情、关系/情绪、约定/事实和被否方案。
- 对话模型可以调用 `remember_note`，在当下记录重要约定、事实、情绪转折或被否方案；下一次维护时合并进账本。
- 旧消息滑出原文窗口后，模型可以调用 `recall`，用简短关键词搜索旧消息和完整账本。
- 在聊天页打开 `⋯` 菜单 → **查看记忆**，可以只读查看当前记忆。

记忆只保存在本机，并随 JSON 与 `.lumenflow` 对话导出。

## 预设提示词

角色扮演预设由一份元数据和一份可选的角色卡正文组成。

### [内置预设](./presets.zh_CN.md)

- `assets/prompt/presets-<locale>.json` 保存元数据；`prompt_file` 指向 `assets/prompt/characters/<locale>/` 下的 XML 角色卡，`world_info_file` 指向对应的 `*.world_info.json`。
- 语言回退链为 `lzh → zh → en`，其他语言回退到 `en → zh`。角色卡缺失时会在管理页显示为“不可用”。
- 内置元数据提供中文、英文、日文、韩文和西班牙文五个版本。陆瑶与宁汐包含内置 PNG 头像与全身立绘。

### 用户预设

- 在 **设置 → 预设管理** 导入 XML、TXT 或 `.lumenflow` 角色卡。XML/TXT 文件上限 200 KB，会校验 UTF-8、XML 结构和根节点，并读取可选的 `<role_name>`。
- 可编辑名称、描述、作者、版本、图标、语言和标签；导入弹窗会显示 token 估算，超过 4,000 / 8,000 tokens 时给出成本提示。
- 世界书由常驻背景和按关键词激活的条目组成，支持条目注入位置/深度、递归激活、包含组、概率、粘滞/冷却窗口、token 预算和最小激活数；激活预览会显示命中/跳过条目、跳过原因和条目元数据，编辑在生成器网页中完成。
- PNG 头像最长边限制为 1024、大小限制为 2 MB；PNG 立绘最长边限制为 2048、大小限制为 8 MB。头像缺失或损坏时回退到预设图标；立绘缺失或损坏时显示“无立绘”占位。
- 使用规范化正文的 SHA-256 做重复检测，存在世界书或成长配置时合并计算；重复导入需要二次确认。
- 预设支持复制、导出、删除，以及按语言或标签筛选。
- 用户数据保存在 `user_prompts/`：`user_presets.json` 和角色卡文件。`.lumenflow` 导入使用 `<preset-id>/` 目录，包含 `character.xml`、可选 `world_info.json`、可选 `growth.json`、可选 `avatar.png`、可选 `illustration.png` 及可选 `stages/<stage-id>/*`；直接导入 XML/TXT 时使用扁平文件。

### 提示词拼接

- 最终系统提示词按“本地化基础规则（含默认回复语言规则）→ 用户自定义提示 → 角色卡前世界书 → 角色预设 → 角色卡后世界书 → note/recall 指令 → system 世界书 → 记忆块”拼接。at_depth 世界书会插入请求历史，不写入数据库。
- 默认使用界面语言回复；用户使用其他语言时跟随用户输入。所选角色卡自身的语言和文风仍作为角色卡提示词的一部分。
- 提示词不替换 `${userProfile.*}` 变量；角色卡需要称呼、性别或生日时，应调用 `builtin__get_user_profile`。

角色卡生成器可由应用内置的本地 HTTP 服务提供（`HttpServerService`，回环地址端口 5050–5059），也可以在项目根目录直接运行 `python open_generator.py` 独立启动。页面可编辑角色字段、世界书和角色成长蓝图（阶段、指标、跃迁条件与阶段图片），使用示例对话测试世界书激活，搜索与批量管理条目，用 IndexedDB 保存多份草稿（并支持 `localStorage` 兜底），处理元数据、头像和全身立绘，预览角色卡效果，并导出 `.lumenflow` 归档。

## 数据存储

SQLite 数据库位置：

- **Android**：应用文档目录（`conversations.db`）。
- **Windows/Linux**：`~/.lumenflow/conversations.db`（Windows 为 `%USERPROFILE%\.lumenflow\conversations.db`）。
- **macOS**：App Sandbox 容器内 `~/Library/Containers/me.huanmeng.lumenFlow/Data/.lumenflow/conversations.db`。
- **iOS**：应用数据容器内的 `Library/Application Support/conversations.db`。

表：`conversations`、`messages`、`attachments`、`conversation_memory`、`conversation_memory_notes` 以及应用元数据/设置。

用户预设保存在数据库同级的 `user_prompts/` 目录：

- `user_presets.json`：预设元数据。
- `<preset-id>.xml` / `.txt`：直接导入 XML/TXT 时的角色卡正文。
- `<preset-id>.world_info.json` / `<preset-id>.growth.json` / `<preset-id>.avatar.png` / `<preset-id>.illustration.png`：可选的扁平附属文件。
- `<preset-id>/character.xml`、`<preset-id>/world_info.json`、`<preset-id>/growth.json`、`<preset-id>/avatar.png`、`<preset-id>/illustration.png`、`<preset-id>/stages/<stage-id>/*`：`.lumenflow` 导入使用的角色卡目录。

所有对话、API Key 和用户资料都保存在设备本地。需要备份时使用设置导出功能。

## 字体与本地化

- UI 和 PDF 导出统一使用内置的 **Noto Sans SC** Regular/Bold。
- 同时注册了 `CupertinoSystemText` / `CupertinoSystemDisplay` 字体别名，让 Cupertino 弹层和对话框也使用内置字体。
- 日文、韩文界面仍回退到系统本地字体，保留日文汉字字形差异和韩文 Hangul 覆盖。
- 界面语言：英文（`en`）、简体中文（`zh`）、日文（`ja`）、韩文（`ko`）、西班牙文（`es`）、文言中文（`lzh`）。
- Noto Sans SC 使用 SIL Open Font License 1.1，详见 [assets/fonts/OFL.txt](../assets/fonts/OFL.txt)。

## 构建

### 环境要求

- Flutter 3.47.8+ / Dart 3.13.7+
- Android：Android SDK 37（compileSdk 37.2）、JDK 17、Gradle 9.3.1、AGP 9.1.0、Kotlin 2.4.0
- Windows：Visual Studio 2022，安装“使用 C++ 的桌面开发”
- Linux：GTK 3、clang、cmake、ninja、pkg-config

Linux / macOS:  
```bash
flutter pub get

sudo chmod +x ./build.sh
```

Windows:  
```bash
flutter pub get

./build.ps1
```

Android release 签名从 `android/key.properties` 读取。

### macOS 与 iOS 签名

仓库不包含任何分发证书，macOS 和 iOS 产物需要按下述方式处理签名。

**macOS**

- `flutter build macos --release` 生成 ad-hoc 签名的 `.app`，可在构建机上直接运行。
- `./build.sh` 会把应用打包为 `app-universal-release.dmg`，并生成 `app-universal-release.dmg.sha1` 校验文件。
- DMG **未经公证（notarization）**。在其他 Mac 上首次打开可能被 Gatekeeper 拦截，可执行：

  ```bash
  xattr -cr /Applications/LumenFlow.app
  ```

  或在“系统设置 → 隐私与安全性”中点击“仍要打开”。

**iOS**

- 模拟器构建无需签名。
- 真机构建（`flutter build ios` / `flutter build ipa`）需要签名证书和描述文件。使用 `build.sh` 的 `iOS (Signed .ipa)` 选项前，需先在 Xcode 中配置 Apple Developer Team。
- `flutter build ios --no-codesign`（即 `iOS (Unsigned .ipa)` 选项）产出 `app-arm64-release.ipa`，**无法直接安装到未越狱设备**。该包仅适用于 TrollStore、越狱 + AppSync Unified，或使用 Sideloadly、AltStore 等工具重新签名。
- 普通设备安装需要免费 Apple ID 个人签名（7 天后过期）或付费 Apple Developer 账号。
- 上架 App Store / TestFlight 需要付费 Apple Developer 账号、配置好签名，并使用 `flutter build ipa`（或 Xcode Organizer）。

### 说明

- 内置中文字体使源码资源增加约 21MB（APK 内会压缩）。
- Android 模块使用 compileSdk 37 / targetSdk 37，minSdk 29。

## 错误处理

- 网络失败、超时、TLS/Socket 错误、HTTP 429/5xx/529 以及尚未向界面输出任何内容前的 SSE 内联瞬时错误（如 503/529/429）会按指数退避自动重试。
- 工具调用失败会尽量作为工具结果返回给模型，而不是直接中断整个回合。
- 各平台错误（含流式协议层 `AIError`）会统一捕获并映射为对应语言的本地化消息。
- 预设加载问题（JSON 损坏、单条数据无效、角色卡缺失或不可读）会集中收集并在预设管理页展示，不会阻断启动。
- `.lumenflow` 导入会拒绝不安全路径、错误格式、大小不匹配和 SHA-256 不匹配；世界书、成长配置、头像或立绘损坏时会跳过并给出本地化提示，不会让整张角色卡导入失败。
- 取消流订阅会通过 `CancellationToken` 立即传递到重试退避、SSE 读取和工具执行。

## 许可证

应用源码使用 MIT 许可证，详见 [LICENSE](../LICENSE)。

内置 Noto Sans SC 字体文件使用 SIL Open Font License 1.1，详见 [assets/fonts/OFL.txt](../assets/fonts/OFL.txt)。OFL 仅适用于字体文件，不适用于应用其余部分。

## 贡献

欢迎提交 Issue 和 Pull Request。请保持改动聚焦，运行 `flutter analyze` 和 `flutter test`，并在修改 Provider 或协议实现时附上对应官方 API 文档链接。

## 致谢

- [Flutter](https://flutter.dev/) 以及 `material_ui` / `cupertino_ui` 包
- AI 平台：OpenAI、Anthropic、Google Gemini、DeepSeek、Kimi、MiniMax、智谱 AI、硅基流动、小米 MiMo、xAI、OpenRouter、LM Studio
- [Noto Sans SC](https://fonts.google.com/noto/specimen/Noto+Sans+SC)（OFL 1.1）
- [JSZip](https://stuk.github.io/jszip/)（MIT），用于内置角色卡生成器
- [Cupertino Icons](https://pub.dev/packages/cupertino_icons)
- [MCP](https://modelcontextprotocol.io/) 工具集成协议

## 赞助

![赞助码](../assets/collection_code.png)

如果觉得这个应用对你有帮助，欢迎扫码赞助支持开发。
