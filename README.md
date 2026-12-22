![LumenFlow](./README/img/cover.png)

<div align="center">

# LumenFlow

**A local-first AI chat & role-play client, built with Flutter.**

[English](./README.md) | [中文版本](./README/README.zh_CN.md)

![Flutter](https://img.shields.io/badge/Flutter-3.50+-02569B?logo=flutter&logoColor=white)
![Platforms](https://img.shields.io/badge/Android%20%7C%20iOS%20%7C%20Windows%20%7C%20Linux%20%7C%20macOS-555)
![License](https://img.shields.io/badge/License-MIT-green)

</div>

## Highlights

- **13 AI platforms, 4 protocols** – OpenAI, Claude, Gemini, DeepSeek, Kimi, MiniMax, Zhipu, SiliconFlow, Xiaomi MiMo, Grok, OpenRouter, LM Studio and any OpenAI-compatible endpoint.
- **Agentic tool loop** – built-in tools, web search/fetch, platform-aware desktop terminal shell & Computer Use, importable Skills, and MCP servers, with unified user approval gates and persisted tool activity.
- **Phone Link (LAN)** – end-to-end encrypted (`X25519` + `AES-256-GCM`) local Wi-Fi pairing via QR code or 6-digit one-time code, real-time cross-device conversation continuity, full LAN sync, and remote desktop execution with mobile authorization prompts.
- **Long-conversation memory** – rolling summaries, active notes, on-demand recall, cross-chat global memory and a dedicated role-play state viewer.
- **Role cards & world info** – XML/TXT/`.lumenflow` cards, keyword-activated world info, character growth stages, avatars and illustrations, plus a built-in native Character Card Studio.
- **Liquid Glass UI** – iOS 26 / macOS 26 style interface with calibrated rendering for every platform (3D refraction on Android/iOS/macOS, a tuned 2D look on Windows/Linux with an optional premium 3D switch), 8 accent colors and animated avatar frames.
- **Local-first** – SQLite storage, API keys and MCP credentials encrypted via OS secure storage (Android Keystore, iOS/macOS Keychain, Windows DPAPI, Linux libsecret), `.lumenflow` archives for backup and sharing.

## Features

### AI & Providers

- Per-platform endpoint, API key (optional for LM Studio / Other), model list, default model and enabled state; model lists can be refreshed from the provider API.
- Streaming answers and reasoning, with thinking parameters adapted per provider (OpenAI reasoning effort, Claude adaptive thinking, Gemini `thinking_level`, Grok `reasoning_effort`, DeepSeek / Zhipu / Kimi / MiMo / MiniMax / SiliconFlow thinking switches).
- Multimodal input: images, video, audio, PDF and text attachments through one encoder (50 MB total / 25 MB binary / 10 MB text).
- Claude prompt caching, automatic title generation, exponential-backoff retries for 429/5xx/529, network failures and pre-output SSE errors, and instant cancellation via `CancellationToken`.

| Protocol | Platforms |
| --- | --- |
| Responses API | OpenAI, Grok, OpenRouter, LM Studio |
| Claude Messages | Claude |
| Gemini Interactions | Google Gemini |
| Chat Completions | DeepSeek, Kimi, MiniMax, Zhipu AI, SiliconFlow, Xiaomi MiMo, Other |

> Default endpoints and model IDs are only starting points. Providers change catalogs often; use **Refresh models** or edit the platform when needed.

### Tools & MCP

- **Built-in tools**: current time, date math, lunar calendar, calculator, text compare/statistics, unit conversion, currency conversion (UnionPay / Visa / Mastercard), user profile lookup, attachment reading, memory notes and recall.
- **Web search & fetch**: pure-Dart and fully local on every platform. `web_search` queries Bing and Baidu concurrently with a hard timeout per engine, decodes Bing redirect links locally, de-duplicates and fuses results with weighted RRF (login-walled sites such as Zhihu, Xiaohongshu, WeChat Official Accounts, Douyin and Kuaishou are down-ranked). `web_fetch` sends modern browser headers, follows redirects, enforces size/time/content-type limits, strips page noise, extracts the main article in a background isolate, and falls back to JSON-LD, meta tags and SSR/SPA hydration data (`__NEXT_DATA__`, `__NUXT__`, …).
- **AI Skills**: import a standalone `SKILL.md` or a `.zip` / `.skill` package with reference docs. Enabled skills are listed to the model, which loads full instructions (`load_skill`) and read-only resource files (`read_skill_resource`) on demand. Skills can be enabled, disabled, updated or deleted, and are included in full backups.
- **Platform-aware terminal shell**: enabled by default on desktop (`PowerShell 7+` and `Git Bash` only on Windows; `bash` / `zsh` / `sh` on macOS and Linux) and never loaded on Android or iOS.
- **Desktop Computer Use**: desktop-only screen observation and mouse/keyboard GUI automation (`Windows Win32 FFI`, `macOS CoreGraphics + AppKit` with full Unicode/CJK input, `Linux X11 xdotool / scrot` and `Linux Wayland ydotool + wtype / grim`), enabled by default on desktop and never loaded on Android or iOS. Screenshots are scaled with DPI-aware coordinate mapping, returned as multimodal tool outputs across all 4 protocols (Claude, OpenAI Responses, Gemini Interactions, and Chat Completions), and streamed inline into a live in-chat desktop preview card with click indicators, step playback, Liquid Glass expanded viewer, and a one-tap **Take control** button (including remotely on mobile via Phone Link).
- **MCP**: connect Streamable HTTP MCP servers and expose their tools to the model.
- **Unified tool authorization**: terminal commands, desktop Computer Use actions, and external MCP tool calls all pass through an interactive approval dialog (*Deny*, *Allow Once*, or *Allow for This Conversation*) with risk indicators (*Destructive*, *Read-Only*, *External*, *Desktop Control*); tools marked `destructiveHint` always require per-call confirmation, and multi-step automation can be aborted immediately via **Stop**.
- `AgentRunner` alternates model turns and tool calls within a bounded iteration budget. Failed tools are reported back to the model as errors, and every call (arguments and results) is stored with the message.

### Phone Link (LAN)

- **LAN-only & end-to-end encrypted**: accepts private LAN connections only; pair desktop and mobile via QR code or a 6-digit one-time pairing code (5-minute TTL, auto-rotated on success or repeated failures) backed by `X25519` key exchange, `HKDF-SHA256`, and `AES-256-GCM`.
- **Real-time cross-device continuity**: synchronizes the same conversation bidirectionally over an encrypted WebSocket so you can switch seamlessly between desktop and mobile, with automatic manifest catch-up after reconnecting and automatic model-binding sanitization when devices have different configured providers.
- **Remote desktop execution**: optionally execute mobile conversations on your paired desktop to reuse its AI model configuration, terminal shell, Computer Use, and MCP servers, while authorization prompts are relayed to your mobile device for approval.
- **Full LAN sync & handoff**: pull or push complete encrypted snapshots (conversations, memories, character cards, attachments, and settings) over LAN, or explicitly hand off the active conversation to the paired device.

### Memory

- Conversations that outgrow the raw history window are compressed into a ledger: story summary, emotional state, agreements, superseded and rejected entries.
- The model can call `remember_note` to record facts immediately and `recall` to search old messages and the full ledger.
- Editing, regenerating or deleting covered messages invalidates and rebuilds memory.
- A read-only viewer shows the stored memory; role-play conversations get a dedicated page (mood, relationship stage, scene, story time, unresolved threads…).
- Memory travels with JSON and `.lumenflow` conversation exports.
- **Global memory** (normal chats only): long-term facts and preferences about you are saved across conversations, injected into every new chat, and can be added, deduplicated by AI, browsed by category or cleared. The model can save or forget entries through tools, and `recall_other_chats` searches past conversations. Role-play chats are fully isolated from it.

### Role-play & Character Cards

- Localized built-in cards plus user-imported XML, TXT and `.lumenflow` cards, with tags, language filters, token estimates and duplicate detection. See [built-in presets](./README/presets.md).
- World info: background and keyword-activated entries with positions/depth, recursion, inclusion groups, probability, sticky/cooldown, token budgets and an activation preview.
- Character growth blueprints with stages, metrics, transitions and stage images.
- **Character Card Studio**: built directly into the app with Liquid Glass UI. It supports structured forms and raw XML/TXT editing, World Info editing (import/merge/export, bulk actions, growth-aware activation testing), character growth blueprints and stage images, avatar/illustration transcoding, multi-draft auto-save (duplicate/rename/delete), direct saving to the local preset library, and `.lumenflow` / `.xml` export.

### Data & Export

- SQLite with foreign keys, indexes and transactions; history, search, edit, regenerate, resubmit and per-conversation settings.
- Export TXT, JSON, PDF (embedded Noto Sans SC, subset per document) and `.lumenflow` archives; import `.lumenflow` v2.0/v2.1 and raw JSON. See the [format specification](./LumenFlowFormatSpecification.md).
- One-click full backup & restore (SQLite snapshot, global memories, attachments, custom character cards, studio drafts, profile, settings & credentials) as well as settings-only backup through passphrase-encrypted `.lumenflow` v2.1 archives (PBKDF2-HMAC-SHA256 + AES-256-GCM; backward-compatible with v2.0 imports).

### Experience

- Liquid Glass components throughout: sheets, dialogs (stacked iOS 26 style), segmented controls, popovers, text fields and navigation chrome.
- Light / dark / system themes with 8 preset accent colors, and 4 animated vector avatar frames applied everywhere your avatar appears.
- Adaptive two-column desktop layout that collapses on narrow windows, Markdown with Night Owl code highlighting, math and clickable links.
- Local notifications, Android Live Update and Windows/Linux-only options shown only on supported systems.
- Interface languages (11): 简体中文, English, 日本語, 한국어, Deutsch, Español, Français, Português, Русский, العربية, 文言文.

## Default Platforms

| Platform | Default endpoint | Default model |
| --- | --- | --- |
| OpenAI | `https://api.openai.com/v1` | `gpt-6.1-sol` |
| Claude | `https://api.anthropic.com/v1` | `claude-opus-5-5` |
| Google Gemini | `https://generativelanguage.googleapis.com/v1beta` | `gemini-3.8-flash` |
| DeepSeek | `https://api.deepseek.com` | `deepseek-flash` |
| Kimi | `https://api.moonshot.cn/v1` | `kimi-k3.1-pro` |
| MiniMax | `https://api.minimax.cn/v1` | `MiniMax-M3.1-Flash` |
| Zhipu AI | `https://open.bigmodel.cn/api/paas/v4` | `glm-5.3` |
| SiliconFlow | `https://api.siliconflow.cn/v1` | user-selected |
| Xiaomi MiMo | `https://api.xiaomimimo.com/v1` | `mimo-v2.6-pro` |
| Grok | `https://api.x.ai/v1` | `grok-4.7` |
| OpenRouter | `https://openrouter.ai/api/v1` | user-selected |
| LM Studio | `http://YOUR_LM-STUDIO_ADDRESS:PORT/v1` | user-selected |
| Other | `https://YOUR_LLM_ADDRESS/v1` | user-selected |

Other defaults: temperature `0.7`, max tokens `8192` (Gemini capped at 65,536), history 30 rounds (up to 60 messages), memory compression on, default platform OpenAI.

## Project Structure

```text
lib/
├── main.dart              # Entry point, deferred service/window startup
├── ai/                    # Agent loop, provider adapters, MCP client, built-in tools, transport
├── controllers/           # Chat screen and streaming send controllers
├── design_system/         # Liquid Glass tokens, surfaces, sheets, dialogs, controls, motion
├── l10n/                  # ARB files and generated localizations
├── models/                # Conversations, messages, memory, platforms, presets, world info, growth
├── screens/               # Chat, settings, tools, Phone Link, QR scanner, presets, memory viewer, desktop shell
├── services/              # AI service, SQLite, memory, archives, world info, Phone Link LAN sync, settings
├── utils/                 # Helpers and code-highlight theme
└── widgets/               # Message bubbles, settings scaffolds, preset views
assets/                    # Fonts, prompts/presets, platform icons
```

## Build

Requirements:

- Flutter 3.50+ / Dart 3.14+
- Android: Android SDK 37, JDK 21 (minSdk 29)
- Windows: Visual Studio 2022 with *Desktop development with C++* (including C++ ATL)
- Linux: GTK 3, clang, cmake, ninja, pkg-config, `libsecret-1-dev` (plus a runtime Secret Service keyring)
- macOS / iOS: Xcode on a macOS host

```bash
flutter pub get
flutter run                 # debug on the connected device / desktop
```

Release packaging (injects the build date shown on the About page):

```bash
chmod +x ./build.sh && ./build.sh   # Linux / macOS / iOS / Android
```

```powershell
./build.ps1                         # Windows
```

Android release signing is read from `android/key.properties`.

### macOS & iOS signing

No distribution certificates are included.

- **macOS**: `./build.sh` produces an ad-hoc signed, **non-notarized** DMG. If Gatekeeper blocks it, run `xattr -cr /Applications/LumenFlow.app` or choose *Open Anyway* in System Settings → Privacy & Security.
- **iOS**: device builds need your own signing team. The unsigned `.ipa` (`--no-codesign`) cannot be installed on stock devices; use TrollStore, AppSync Unified, Sideloadly or AltStore. App Store / TestFlight requires a paid Apple Developer account.

### Notes

- Bundled CJK fonts add roughly 21 MB of source assets (compressed in the APK).
- On Windows/Linux, Flutter renders through Impeller's OpenGL ES backend, so the default glass is the tuned 2D variant; enable *Premium 3D Liquid Glass* in Appearance settings on capable GPUs.

## Error Handling

- Transient network, timeout, TLS and HTTP 429/5xx/529 failures are retried with backoff before output starts.
- Tool failures go back to the model as results instead of aborting the turn.
- Provider errors are mapped to localized messages; preset load problems are listed in the preset manager instead of blocking startup.
- `.lumenflow` imports reject unsafe paths, wrong formats and size/SHA-256 mismatches; a bad world info, growth config or image is skipped with a warning.

## Contributing

Issues and pull requests are welcome. Keep changes focused, run `flutter analyze` and `flutter test`, and link the relevant API documentation for provider or protocol changes.

## License

Application source: [MIT](./LICENSE). Bundled Noto Sans SC fonts: SIL OFL 1.1 ([assets/fonts/OFL.txt](./assets/fonts/OFL.txt)), which applies to the font files only.

## Acknowledgments

- [Flutter](https://flutter.dev/), `cupertino_ui`, `material_ui` and [`liquid_glass_widgets`](https://pub.dev/packages/liquid_glass_widgets)
- AI providers: OpenAI, Anthropic, Google, DeepSeek, Moonshot, MiniMax, Zhipu, SiliconFlow, Xiaomi, xAI, OpenRouter, LM Studio
- [Noto Sans SC](https://fonts.google.com/noto/specimen/Noto+Sans+SC) (OFL 1.1), [Cupertino Icons](https://pub.dev/packages/cupertino_icons)
- [Model Context Protocol](https://modelcontextprotocol.io/)

## Sponsor

![Sponsor Code](./assets/collection_code.png)

If you find this app helpful, please scan the code to support development.
