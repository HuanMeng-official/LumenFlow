![LumenFlow](./README/img/cover.png)

[English](./README.md) | [中文版本](./README/README.zh_CN.md)

![Flutter](https://img.shields.io/badge/Flutter-3.50+-02569B?logo=flutter&logoColor=white)
![Platforms](https://img.shields.io/badge/Android%20%7C%20iOS%20%7C%20Windows%20%7C%20Linux%20%7C%20macOS-555)
![License](https://img.shields.io/badge/License-MIT-green)

## Highlights

- **13 AI platforms, 4 protocols** – OpenAI, Claude, Gemini, DeepSeek, Kimi, MiniMax, Zhipu AI, SiliconFlow, Xiaomi MiMo, Grok, OpenRouter, LM Studio, and any OpenAI-compatible endpoint.
- **Offline local voice (ASR & TTS)** – built-in ONNX Runtime with on-demand **Whisper Small**, **Matcha ZH/EN**, **Supertonic 3**, and **Silero VAD** models for 100% offline multilingual speech-to-text and read-aloud.
- **Image generation & ComfyUI** – create and edit images directly or from any chat model, supporting GPT Image, Gemini, Imagen, compatible relays, and local/LAN ComfyUI.
- **Agent tools & MCP** – parallel tool execution, built-in utilities, configurable 13-engine web search, importable Skills, desktop terminal & Computer Use, and MCP servers with unified approval gates.
- **Phone Link (LAN)** – end-to-end encrypted local Wi-Fi pairing for real-time desktop/mobile chat continuity, full sync, and remote desktop tool execution.
- **Long-term memory & role-play** – automatic rolling summaries, global cross-chat memory, character cards, world info, growth stages, and a built-in Character Card Studio.
- **Local-first & Liquid Glass UI** – fast background SQLite storage with full-text search, OS-encrypted credentials, Mermaid & SVG rich media rendering, automatic system proxy support, and an iOS 26 / macOS 26 inspired interface.

## Features

### AI Chat & Networking

- **Per-platform configuration**: customize endpoints, API keys, model lists (with one-click refresh), and defaults independently.
- **Thinking & multimodal**: streaming replies with provider-specific reasoning controls (collapsed by default, configurable to auto-expand), plus image, video, audio, PDF, and text attachments.
- **Rich Markdown media**: renders **Mermaid flowcharts & sequence diagrams** and sanitized **SVG graphics** inline with preview/source switching, light/dark canvas toggle, fullscreen pan/zoom, and PNG export alongside LaTeX math and syntax-highlighted code blocks.
- **Automatic system proxy**: follows Windows, macOS, Linux, Android, and iOS system HTTP/HTTPS proxy settings without requiring TUN mode, while bypassing localhost and LAN addresses automatically.
- **Resilient streaming**: prompt caching on Claude, automatic chat titles, backoff retries for transient errors, and instant stop.

| Protocol | Platforms |
| --- | --- |
| Responses API | OpenAI, Grok, OpenRouter, LM Studio |
| Claude Messages | Claude |
| Gemini Interactions | Google Gemini |
| Chat Completions | DeepSeek, Kimi, MiniMax, Zhipu AI, SiliconFlow, Xiaomi MiMo, Other |

> Default endpoints and model IDs are starting points. Use **Refresh models** or edit any platform when provider catalogs change.

### Offline Local Voice (ASR & TTS)

- **Embedded cross-platform runtime**: embeds sherpa-onnx natively in a dedicated background Isolate across all 5 platforms, with strict thread quotas (VAD fixed at 1 thread; ASR / TTS bounded to 2–4 threads to avoid scheduling onto efficiency cores).
- **Local voice input (ASR)**: captures 16 kHz mono PCM directly into Float32, paired with resident Silero VAD and Whisper Small chunked transcription.
- **Multilingual read-aloud (TTS)**: automatically routes per sentence — **Matcha ZH/EN** for Chinese and mixed English text (with lexicon-aware compound and acronym handling) and **Supertonic 3 (INT8)** for 31 other languages; releases the previous session before loading a new model to avoid dual-model memory spikes; strict single-sentence inference split by punctuation, playing one sentence while prefetching the next in the background.
- **In-app Model Manager**: one-tap switching between accelerated China mirrors and official sources, automatic mirror fallback, SHA-256 integrity verification, safe `If-Range` resume, offline archive/folder import, and quick voice/mic tests.

### Image Generation

- **Cloud & relay models**: supports OpenAI GPT Image / DALL-E (with optional relaxed content filtering), Google Gemini native image models, Imagen, and compatible relay endpoints.
- **ComfyUI integration**: connect to a local or LAN ComfyUI server with **Standard Mode** (auto-fetched checkpoints, steps, CFG, resolution, negative prompt) or **Custom Workflow Mode** (import ComfyUI API-format JSON with automatic node detection, placeholders, reference image upload, and render interruption).
- **Seamless chat integration**: any chat model can generate or edit images on demand; results display inline with zoom and one-tap save, and are passed back to vision-capable models so replies match the actual image.

### Tools, Web Search & MCP

| Capability | Summary |
| --- | --- |
| **Web Search & Fetch** | Configurable 13 engines: 6 direct (Bing, Baidu, DuckDuckGo, Yahoo, Sogou, Wikipedia) and 7 API / custom backends (Google Custom Search, Serper, Tavily, Brave Search, Exa, Bocha, SearXNG), merged by ranking with clean page extraction. |
| **Built-in Utilities** | Time, date math, lunar calendar, calculator, text diff & stats, unit conversion, currency rates (UnionPay / Visa / Mastercard), location & geocoding (OS location permission with direct no-proxy IP fallback), MET Norway weather forecasts, user profile, and attachment reader. |
| **AI Skills** | Import standalone `SKILL.md` files or `.zip` / `.skill` bundles; models load instructions and reference docs on demand. |
| **Terminal Shell** | Desktop-only (PowerShell 7+ & Git Bash on Windows; bash / zsh / sh on macOS and Linux). |
| **Computer Use** | Desktop-only screen capture and mouse/keyboard control (Windows, macOS with CJK input, Linux X11 & Wayland) with a live in-chat preview card and one-tap **Take control**. |
| **MCP Servers** | Connect Streamable HTTP MCP servers and expose their tools directly to the model. |

All terminal commands, Computer Use actions, and external MCP calls require user confirmation (*Deny*, *Allow Once*, or *Allow for This Conversation*) with clear risk badges. Independent read-only tools execute in parallel (up to 5 concurrent calls) for faster multi-step research.

### Phone Link (LAN)

- **Encrypted LAN pairing**: pair desktop and mobile over local Wi-Fi via QR code or a 6-digit one-time code with end-to-end encryption.
- **Real-time continuity**: continue the same conversation seamlessly between desktop and mobile with automatic catch-up on reconnect.
- **Remote desktop execution**: run mobile chats on your paired desktop to use its models, terminal, Computer Use, and MCP servers while approving actions from your phone.
- **Full LAN sync**: pull or push encrypted backups across paired devices over local Wi-Fi.

### Memory & Role-play

- **Rolling conversation memory**: compresses older turns into structured summaries, emotional state, and agreements, with on-demand search and a dedicated role-play status view.
- **Global memory**: remembers long-term user preferences across normal chats (strictly isolated from role-play), with AI deduplication and category management.
- **Character cards & world info**: supports built-in localized cards plus XML, TXT, and `.lumenflow` imports, keyword-triggered world info, and character growth stages. See [built-in presets](./README/presets.md).
- **Character Card Studio**: built-in editor with structured forms and raw XML/TXT modes, world info testing, growth stages, avatar/illustration management, auto-saved drafts, and `.lumenflow` / `.xml` export.

### Data, Security & Experience

- **Fast local storage**: background SQLite database with full-text search, paginated long conversations, and local caching for generated images and desktop previews.
- **Encrypted credentials & backups**: API keys, search engine keys, and MCP headers are stored in OS secure storage (Keychain / DPAPI / Keystore / libsecret). Export chats as TXT, JSON, PDF, or `.lumenflow`, or create passphrase-encrypted full backups. See the [format specification](./LumenFlowFormatSpecification.md).
- **Adaptive Liquid Glass UI & Desktop Ergonomics**: light, dark, and system themes with 8 accent colors, 4 animated avatar frames, responsive desktop two-column layout, desktop keyboard shortcuts (`Enter` send, `Shift+Enter` newline, `Ctrl/Cmd+T` new chat, `Ctrl/Cmd+,` settings), clipboard image/file paste (`Ctrl/Cmd+V`), drag-and-drop attachments, Markdown math & code highlighting, local notifications, and Android Live Updates.
- **11 languages**: 简体中文, English, 日本語, 한국어, Deutsch, Español, Français, Português, Русский, العربية, 文言文.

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

Other defaults: temperature `0.7`, max tokens `8192` (Gemini up to `65536`), history 30 rounds (60 messages), memory compression enabled, default platform OpenAI.

## Project Structure

```text
lib/
├── main.dart              # Entry point, system proxy & deferred startup
├── ai/                    # Agent loop, providers, image/ComfyUI clients, MCP, built-in tools
├── controllers/           # Chat screen and streaming send controllers
├── design_system/         # Liquid Glass tokens, surfaces, sheets, dialogs, controls
├── l10n/                  # ARB files and generated localizations
├── models/                # Conversations, messages, memory, platforms, presets, world info
├── screens/               # Chat, settings, local voice, tools, Phone Link, presets, studio, desktop shell
├── services/              # AI service, SQLite worker, local voice runtime/models, memory, archives, proxy, Phone Link
├── utils/                 # Markdown/math, file helpers, themes
└── widgets/               # Message bubbles, preview cards, settings sheets
assets/                    # Fonts, built-in presets, platform icons
```

## Build

Requirements:

- Flutter 3.50+ / Dart 3.14+
- Android: Android SDK 37, JDK 21 (minSdk 29)
- Windows: Visual Studio 2022 with *Desktop development with C++* (including C++ ATL)
- Linux: GTK 3, clang, cmake, ninja, pkg-config, `libsecret-1-dev` (plus a Secret Service keyring)
- macOS / iOS: Xcode on macOS

```bash
flutter pub get
flutter run                 # debug on connected device or desktop
```

Release packaging:

```bash
chmod +x ./build.sh && ./build.sh   # Linux / macOS / iOS / Android
```

```powershell
./build.ps1                         # Windows
```

Android release signing is read from `android/key.properties`.

### macOS & iOS signing

No distribution certificates are included.

- **macOS**: `./build.sh` produces an ad-hoc signed, non-notarized DMG. If Gatekeeper blocks it, run `xattr -cr /Applications/LumenFlow.app` or choose *Open Anyway* in System Settings → Privacy & Security.
- **iOS**: device builds require your own signing team. Unsigned `.ipa` builds (`--no-codesign`) require TrollStore, AppSync Unified, Sideloadly, or AltStore; App Store / TestFlight requires a paid Apple Developer account.

### Notes

- Bundled CJK fonts add roughly 21 MB of source assets (compressed in release builds).
- All platforms use the unified standard Liquid Glass renderer for balanced visuals and smooth performance, and automatically respect the system Reduce Transparency setting.

## Contributing

Issues and pull requests are welcome. Keep changes focused, run `flutter analyze` and `flutter test`, and reference official API documentation for provider changes.

## License

Application source: [MIT](./LICENSE). Bundled Noto Sans SC fonts: SIL OFL 1.1 ([assets/fonts/OFL.txt](./assets/fonts/OFL.txt)), which applies to the font files only.

## Acknowledgments

- [Flutter](https://flutter.dev/), [cupertino_ui](https://pub.dev/packages/cupertino_ui), [material_ui](https://pub.dev/packages/material_ui), and [liquid_glass_widgets](https://pub.dev/packages/liquid_glass_widgets)
- [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) and [ONNX Runtime](https://onnxruntime.ai/)
- AI providers: [OpenAI](https://openai.com/), [Anthropic](https://www.anthropic.com/), [Google](https://ai.google.dev/), [DeepSeek](https://www.deepseek.com/), [Moonshot](https://www.moonshot.cn/), [MiniMax](https://www.minimax.io/), [Zhipu](https://open.bigmodel.cn/), [SiliconFlow](https://www.siliconflow.com/), [Xiaomi MiMo](https://xiaomimimo.com/), [SpaceXSI](https://x.ai/), [OpenRouter](https://openrouter.ai/), [LM Studio](https://lmstudio.ai/)
- [Noto Sans SC](https://fonts.google.com/noto/specimen/Noto+Sans+SC) (OFL 1.1), [Cupertino Icons](https://pub.dev/packages/cupertino_icons)
- [Model Context Protocol](https://modelcontextprotocol.io/)
- Weather, geocoding & location data: [MET Norway](https://api.met.no/) (CC BY 4.0), [Open-Meteo](https://open-meteo.com/), [OpenStreetMap Nominatim](https://nominatim.openstreetmap.org/), [BigDataCloud](https://www.bigdatacloud.com/), [Photon](https://photon.komoot.io/), [GeoJS](https://www.geojs.io/), [ipwho.is](https://ipwho.is/), and [ipinfo.io](https://ipinfo.io/)
- Exchange rate data: [daily-exchange-rates](https://github.com/cary17/daily-exchange-rates) (aggregating official daily rates from [UnionPay](https://www.unionpayintl.com/), [Visa](https://www.visa.com/), and [Mastercard](https://www.mastercard.com/))

## Sponsor

![Sponsor Code](./assets/collection_code.png)

If you find this app helpful, please scan the code to support development.
