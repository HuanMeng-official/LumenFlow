# LumenFlow 格式说明

> 版本：**2.1**（向后兼容读取 **2.0**）  
> 扩展名：`.lumenflow`  
> 容器：**ZIP**（`application/zip`）  
> 状态：v1 `.lumenflow` 不再支持。

## 1. 概述

`.lumenflow` 是一个 ZIP 容器，根目录必须有 `manifest.json`，并按类型携带一种或多种 payload。同一格式服务四类用途：

| `_type` | 用途 |
| --- | --- |
| `settings` | 应用设置备份 |
| `conversation` | 对话、记忆、便签、附件，可选内置角色卡 |
| `character_card` | 独立角色卡 |
| `full_backup` | 整库一键备份（完整数据库快照、设置与凭据、用户资料、附件、自定义角色卡与工作室草稿） |

读取方必须拒绝未知 `_format`、不支持的 `_version`、未知 `_type`、缺失文件、大小或 SHA-256 不匹配、危险路径，以及旧版 v1 JSON。

## 2. 容器结构

### 2.1 设置

```text
settings.lumenflow
├── manifest.json
└── settings/
    └── settings.json
```

### 2.2 对话

```text
conversation.lumenflow
├── manifest.json
├── conversation/
│   ├── conversation.json
│   └── attachments/
│       └── 1_note.txt
└── character/                    # includes_character = true 时存在
    ├── meta.json
    ├── character.xml
    ├── world_info.json           # 可选
    ├── growth.json               # 可选
    ├── avatar.png                # 可选
    ├── illustration.png          # 可选
    └── stages/                   # 可选，阶段专属图片
        └── <stage_id>/
            ├── avatar.png        # 可选
            └── illustration.png  # 可选
```

### 2.3 独立角色卡

```text
character.lumenflow
├── manifest.json
└── character/
    ├── meta.json
    ├── character.xml
    ├── world_info.json           # 可选
    ├── growth.json               # 可选
    ├── avatar.png                # 可选
    ├── illustration.png          # 可选
    └── stages/                   # 可选，阶段专属图片
        └── <stage_id>/
            ├── avatar.png        # 可选
            └── illustration.png  # 可选
```

### 2.4 整库备份

```text
backup.lumenflow
├── manifest.json                 # _type: "full_backup", _contains_secrets: true
├── database/
│   └── conversations.db          # SQLite VACUUM INTO 一致性快照
├── settings/
│   └── settings.json             # 设置与回填凭据
├── profile/
│   └── user_profile.json         # 可选
└── files/                        # 可选，受管本地目录
    ├── attachments/...
    ├── avatars/...
    ├── backgrounds/...
    ├── user_prompts/...
    ├── character_studio_drafts/...
    └── skills/...
```

## 3. manifest.json

```json
{
  "_format": "lumenflow",
  "_version": "2.0",
  "_type": "character_card",
  "_created": "2026-11-14T10:30:00.000Z",
  "_app_version": "3.1.0",
  "_min_reader_version": "2.0",
  "_title": "Title",
  "_language": "zh",
  "_contains_secrets": false,
  "includes_character": true,
  "files": [
    {
      "path": "character/character.xml",
      "role": "character",
      "size": 12345,
      "sha256": "……64 位小写十六进制……"
    }
  ]
}
```

| 字段 | 类型 | 必需 | 说明 |
| --- | --- | --- | --- |
| `_format` | string | 是 | 固定为 `lumenflow` |
| `_version` | string | 是 | 容器版本：`2.0`（明文）或 `2.1`（口令加密） |
| `_type` | string | 是 | `settings`、`conversation`、`character_card` 或 `full_backup` |
| `_created` | string | 是 | UTC ISO 8601 创建时间 |
| `_app_version` | string | 是 | 导出方应用版本 |
| `_min_reader_version` | string | 是 | 最低读取版本（v2.0 为 `2.0`，v2.1 为 `2.1`） |
| `_title` | string | 是 | 人类可读标题 |
| `_language` | string | 是 | 语言代码，或 `und` |
| `_contains_secrets` | boolean | 否 | payload 可能包含 API Key 等凭据时为 `true` |
| `includes_character` | boolean | 否 | 存在 `character/` 时为 `true` |
| `encryption` | object | 仅 v2.1 | 口令加密参数块（v2.1 必需，v2.0 禁止出现） |
| `files` | array | 是 | payload 文件；**不包含 `manifest.json` 自身** |

每个 `files` 条目包含 `path`、`role`、`size`、`sha256`。读取方只暴露 manifest 列出的文件，ZIP 中多余条目忽略。列出的文件必须存在、大小一致、SHA-256 一致。

### 3.1 角色

| role | 常见路径 |
| --- | --- |
| `encrypted_payload` | `payload.enc`（仅 v2.1 外层加密容器） |
| `database` | `database/conversations.db` |
| `settings` | `settings/settings.json` |
| `user_profile` | `profile/user_profile.json` |
| `conversation` | `conversation/conversation.json` |
| `attachment` | `conversation/attachments/…` |
| `meta` | `character/meta.json` |
| `character` | `character/character.xml` |
| `world_info` | `character/world_info.json` |
| `growth` | `character/growth.json` |
| `avatar` | `character/avatar.png` |
| `illustration` | `character/illustration.png` |
| `stage_avatar` | `character/stages/<stage_id>/avatar.png` |
| `stage_illustration` | `character/stages/<stage_id>/illustration.png` |

### 3.2 口令加密（版本 2.1）

包含凭据的归档（`settings` 与 `full_backup`，`_contains_secrets: true`）默认以 **v2.1 口令加密容器**导出，确保 API Key、MCP 鉴权 Header、聊天记录数据库与附件均不会以明文落盘。

v2.1 外层 ZIP 结构：

```text
backup.lumenflow
├── manifest.json                 # _version: "2.1", _min_reader_version: "2.1", encryption: { ... }
└── payload.enc                   # AES-256-GCM 密文 || 16 字节认证标签（以不压缩方式存储）
```

`encryption` 对象字段：

| 字段 | 类型 | 约束 |
| --- | --- | --- |
| `algorithm` | string | 固定为 `AES-256-GCM` |
| `kdf` | string | 固定为 `PBKDF2-HMAC-SHA256` |
| `iterations` | integer | 写入默认 `210000`；读取方仅接受 `100000`–`1000000` |
| `salt` | string | Base64 编码的随机盐（写入 16 字节；读取接受 16–64 字节） |
| `nonce` | string | Base64 编码的 12 字节随机 GCM Nonce |

加解密与校验流程：
1. 先按 v2.0 规范生成内层 ZIP（完成 payload 压缩并记录每个文件的 SHA-256）。
2. 使用 `PBKDF2-HMAC-SHA256(UTF8(passphrase), salt, iterations)` 派生 256 位密钥。
3. 使用 `AES-256-GCM`、随机 `nonce` 与附加认证数据（AAD）`UTF8("lumenflow:2.1:<_type>")` 加密内层 ZIP 字节。
4. 将 `ciphertext || tag` 以不压缩方式（`CompressionType.none`）写入外层 `payload.enc`（`role: "encrypted_payload"`），并在外层 `manifest.json` 中记录其大小与 SHA-256。
5. 读取时先校验外层 ZIP 与 `payload.enc` 的大小和 SHA-256，再用用户口令与 AAD 认证解密，随后解析内层 v2.0 归档（拒绝嵌套 v2.1），并强制校验内层 `_type` 与外层 `_type` 一致。

## 4. 安全与上限

- 拒绝空路径、绝对路径、盘符、反斜杠、`.`/`..` 段、空段、大小写冲突路径、符号链接及不支持的 ZIP 压缩方式。
- 路径统一使用 `/`。
- 解压后总 payload 上限（及外层 `payload.enc` 上限）：**512 MB**。
- 单文件上限：**256 MB**。
- 条目数上限：**5000**。
- payload 路径不得为 `manifest.json`。
- 非 ZIP 的 v1 JSON 直接抛出 `FormatException('Legacy lumenflow v1 is not supported')`。
- 设置与整库备份归档的 `_contains_secrets` 为 `true`，包含 API Key 与 MCP 凭据，新导出强制使用 v2.1 口令加密。

## 5. payload 结构

### 5.1 settings/settings.json

应用设置键值对组成的扁平 JSON 对象，与 `SettingsService.exportSettingsToJson()` 的返回一致，包含平台配置。

### 5.2 conversation/conversation.json

原始对话文档，不再套一层 v1 包装：

```json
{
  "id": "conversation-id",
  "title": "对话标题",
  "createdAt": "2026-11-14T10:00:00.000Z",
  "updatedAt": "2026-11-14T10:30:00.000Z",
  "messages": [],
  "thinkingMode": false,
  "promptPresetEnabled": true,
  "promptPresetId": "presetid",
  "isPinned": false,
  "memory": {},
  "memory_notes": [],
  "prompt_preset_snapshot": {}
}
```

`memory`、`memory_notes`、`prompt_preset_snapshot` 可选。类型与版本由 manifest 承载，对话 JSON 不重复 `_format`、`_version`、`_type`。

附件位于 `conversation/attachments/<n>_<安全文件名>`，`n` 从 1 开始，按消息顺序编号。导入时按安全文件名配对，并重建本地路径。

### 5.3 character/character.xml

角色卡 XML，根元素为 `<system_instruction>`。v2 的角色 XML 不再包含 `<worldview_background>`；世界背景位于 `world_info.json`。导入旧 XML 时，如果发现该节且没有 world info，会一次性迁移：生成世界书文件并从存储的 XML 中删除该节。

### 5.4 character/world_info.json

```json
{
  "_format": "lumenflow_world_info",
  "_version": 1,
  "name": "浮生书店",
  "description": "陆瑶的旧书店、邻里与千年过往。",
  "background": "……世界背景全文……",
  "scan_depth": 4,
  "budget_tokens": 1000,
  "min_activations": 0,
  "recursion_depth": 0,
  "entries": [
    {
      "id": "fushang-bookshop",
      "title": "浮生书店",
      "category": "location",
      "tags": ["书店", "老宅"],
      "keys": ["浮生", "旧书店", "书店"],
      "secondary_keys": [],
      "match": "substring",
      "case_sensitive": false,
      "content": "……",
      "priority": 100,
      "enabled": true,
      "position": "system",
      "depth": 0,
      "group": "",
      "probability": 100,
      "recursive": false,
      "sticky": 0,
      "cooldown": 0
    }
  ]
}
```

限制与校验：

- `_format` 必须为 `lumenflow_world_info`；`_version` 必须为 `1`。
- 最多 **500** 条条目。
- 单条 `content` 最多 **4000** 字符。
- 每条最多 **20** 个主关键词、**20** 个次关键词。
- 正则关键词最多 **200** 字符；非法正则拒绝。
- 条目 ID 必须唯一。
- 每条至少一个主关键词。
- `position` 只能是 `system`、`before_preset`、`after_preset`、`at_depth`。
- `depth`、`sticky`、`cooldown` 为 **0–1000** 的整数。
- `group` 最多 **64** 字符。
- `probability` 为 **0–100**。
- `recursive` 为布尔值。
- `min_activations` 为 **0–50**；`recursion_depth` 为 **0–10**。
- 未知 category、match 或 position 拒绝。

category：`character` / `location` / `item` / `rule` / `event` / `lore` / `other`。  
match：`substring` / `word` / `regex`。

### 5.5 character/meta.json

```json
{
  "_format": "lumenflow_character_meta",
  "_version": 1,
  "name": "陆瑶",
  "description": "……",
  "author": "……",
  "version": "v3",
  "language": "zh",
  "tags": ["狐妖", "现代都市", "同居"],
  "icon": "person.fill"
}
```

`name`、`description`、`author`、`version`、`language`、`tags`、`icon` 均可选。缺失或损坏时回退到 XML `<role_name>` 与导入对话框字段。

### 5.6 character/avatar.png

- 仅 PNG；校验文件签名。
- 存在 `avatar.png` 时优先于 `meta.icon`。
- 最长边缩到不超过 **1024**。
- 编码后超过 **2 MB** 时，依次降到 **768**、**512**。
- 仍然超过 2 MB 则拒绝。
- 头像损坏时忽略，角色卡仍可导入并使用备用图标。

### 5.7 character/illustration.png

- 仅 PNG；校验文件签名。
- 可选的角色全身立绘，用于角色卡预览。
- 最长边缩到不超过 **2048**。
- 编码后超过 **8 MB** 时，依次降到 **1024**、**768**、**512**。
- 仍然超过 8 MB 则拒绝。
- 立绘损坏时忽略，角色卡仍可导入并显示“无立绘”占位。

### 5.8 character/growth.json 与 character/stages/

可选的角色成长蓝图配置（`_format: "lumenflow_character_growth"`、`_version: 1`），定义亲密度语义与初始值、自定义数值维度（最多 4 个）、成长阶段节点（1–20 个，有且仅有一个初始阶段）、阶段人格覆盖层及跃迁条件。可选的阶段专属 PNG 位于 `character/stages/<stage_id>/avatar.png`（`role: stage_avatar`）和 `character/stages/<stage_id>/illustration.png`（`role: stage_illustration`），遵循与 `avatar.png` / `illustration.png` 相同的尺寸与大小规范。运行时成长进度按会话独立保存在 `conversation/conversation.json` 的 `memory` 中，角色卡蓝图本身保持只读纯净。

## 6. 世界书激活

1. 调用方传入扫描文本。应用使用当前消息 + 最近 `scan_depth` 条消息。若命中数少于 `min_activations` 且还有更早消息，会扩大回看窗口，直到满足下限或覆盖全部可用消息。
2. `background` 永远注入 system prompt 的世界书块，不占用条目预算。
3. 主关键词命中时条目可激活；若 `secondary_keys` 非空，还必须至少命中一个次关键词。
4. `substring` 做子串匹配；`word` 使用单词边界，CJK 回退子串；`regex` 使用正则。
5. `probability` 用条目 ID + 扫描文本的稳定哈希判定，同一输入结果一致；0 永不激活，100 必定激活。
6. `sticky` 让条目在最后一次命中后继续保留 N 条消息；`cooldown` 在之前命中后的 N 条消息内抑制再次激活，`sticky` 优先。
7. 递归激活：`recursion_depth` 大于 0 时，已激活且 `recursive: true` 的条目正文会继续扫描其他条目的关键词，最多递归该层数。
8. 包含组：同一非空 `group` 的条目竞争，只放行排序最靠前的一条（priority → 命中关键词长度 → id）；其余标记为 `group` 跳过。
9. 排序：priority 降序 → 命中关键词长度降序 → id。
10. 按该顺序放入能装进 `budget_tokens` 的条目；装不下的标记为 `budget` 跳过，后续更小、优先级更低的条目仍可能被放入。
11. 注入位置：
    - `system`：system prompt 中的世界书块，包含背景。
    - `before_preset` / `after_preset`：分别插入角色卡前/后。
    - `at_depth`：按 `depth` 从对话末尾倒数插入请求历史，作为明确标注“不是用户发言”的合成 user 消息；不写入数据库。
12. 注入格式：

```text
[世界书 · 浮生书店]
[世界背景]
……

[浮生书店]
……
```

13. system prompt 顺序：基础 → 自定义 → 角色卡前世界书 → 角色预设 → 角色卡后世界书 → note 指令 → recall 指令 → system 世界书 → 记忆。

## 7. 生成器输出

内置原生角色卡工作室（`lib/screens/character_studio/`）通过 `LumenflowArchive` 导出角色卡 ZIP，先写 `manifest.json`，并为每个 payload 计算 SHA-256。典型 manifest：

```json
{
  "_format": "lumenflow",
  "_version": "2.0",
  "_type": "character_card",
  "_created": "2026-11-14T10:30:00.000Z",
  "_app_version": "web-generator",
  "_min_reader_version": "2.0",
  "_title": "陆瑶",
  "_language": "zh",
  "_contains_secrets": false,
  "includes_character": true,
  "files": [
    { "path": "character/meta.json", "role": "meta", "size": 236, "sha256": "…" },
    { "path": "character/character.xml", "role": "character", "size": 535, "sha256": "…" },
    { "path": "character/world_info.json", "role": "world_info", "size": 578, "sha256": "…" },
    { "path": "character/avatar.png", "role": "avatar", "size": 29728, "sha256": "…" },
    { "path": "character/illustration.png", "role": "illustration", "size": 84512, "sha256": "…" }
  ]
}
```

背景与条目都为空时不写 `character/world_info.json`；未选择头像时不写 `character/avatar.png`；未选择立绘时不写 `character/illustration.png`。

## 8. 兼容性

- 支持 v2.1（口令加密）与 v2.0（明文）两种容器版本。
- 历史 v2.0 明文 `settings` 与 `full_backup` 归档仍可向后兼容导入；新导出的 `settings` 与 `full_backup` 归档均使用 v2.1 口令加密。
- 裸 `.json` 对话导入仍保留，但不带附件与角色卡。
- 原生世界书格式**不兼容** SillyTavern。
