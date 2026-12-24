# LumenFlow Format Specification

> Version: **2.1** (backward-compatible reader for **2.0**)  
> Extension: `.lumenflow`  
> Container: **ZIP** (`application/zip`)  
> Status: v1 `.lumenflow` files are not supported.

## 1. Overview

A `.lumenflow` file is a ZIP container with a `manifest.json` at its root and one or more typed payload files. A single format serves four uses:

| `_type` | Purpose |
| --- | --- |
| `settings` | Application settings backup |
| `conversation` | Conversation, memory, notes, attachments, optional character card |
| `character_card` | Standalone character card |
| `full_backup` | Full local database, settings (including credentials), user profile, attachments, custom character cards, and studio drafts |

Readers must reject unknown `_format` values, unsupported `_version` values, unknown `_type` values, missing files, size mismatches, SHA-256 mismatches, unsafe paths, and legacy v1 JSON.

## 2. Container layout

### 2.1 Settings

```text
settings.lumenflow
├── manifest.json
└── settings/
    └── settings.json
```

### 2.2 Conversation

```text
conversation.lumenflow
├── manifest.json
├── conversation/
│   ├── conversation.json
│   └── attachments/
│       └── 1_note.txt
└── character/                    # present when includes_character = true
    ├── meta.json
    ├── character.xml
    ├── world_info.json           # optional
    ├── growth.json               # optional
    ├── avatar.png                # optional
    ├── illustration.png          # optional
    └── stages/                   # optional stage-specific images
        └── <stage_id>/
            ├── avatar.png        # optional
            └── illustration.png  # optional
```

### 2.3 Standalone character card

```text
character.lumenflow
├── manifest.json
└── character/
    ├── meta.json
    ├── character.xml
    ├── world_info.json           # optional
    ├── growth.json               # optional
    ├── avatar.png                # optional
    ├── illustration.png          # optional
    └── stages/                   # optional stage-specific images
        └── <stage_id>/
            ├── avatar.png        # optional
            └── illustration.png  # optional
```

### 2.4 Full backup

```text
backup.lumenflow
├── manifest.json                 # _type: "full_backup", _contains_secrets: true
├── database/
│   └── conversations.db          # SQLite VACUUM INTO snapshot
├── settings/
│   └── settings.json             # settings + re-hydrated credentials
├── profile/
│   └── user_profile.json         # optional
└── files/                        # optional managed data directories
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
      "sha256": "…64 lowercase hex characters…"
    }
  ]
}
```

| Field | Type | Required | Description |
| --- | --- | --- | --- |
| `_format` | string | yes | Fixed value `lumenflow` |
| `_version` | string | yes | Container version: `2.0` (unencrypted) or `2.1` (passphrase-encrypted) |
| `_type` | string | yes | `settings`, `conversation`, `character_card`, or `full_backup` |
| `_created` | string | yes | UTC ISO 8601 creation timestamp |
| `_app_version` | string | yes | Exporter application version |
| `_min_reader_version` | string | yes | Minimum reader version (`2.0` for v2.0, `2.1` for v2.1) |
| `_title` | string | yes | Human-readable title |
| `_language` | string | yes | BCP-47-style language code, or `und` |
| `_contains_secrets` | boolean | no | `true` when the payload can contain API keys |
| `includes_character` | boolean | no | `true` when `character/` is present |
| `encryption` | object | v2.1 only | Passphrase encryption parameters (required for v2.1, forbidden for v2.0) |
| `files` | array | yes | Payload files; **does not include `manifest.json` itself** |

Each `files` entry has `path`, `role`, `size`, and `sha256`. The reader exposes only files listed in the manifest; extra ZIP entries are ignored. Every listed file must exist, match its recorded size, and match its SHA-256.

### 3.1 Roles

| Role | Typical path |
| --- | --- |
| `encrypted_payload` | `payload.enc` (v2.1 outer encrypted container only) |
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

### 3.2 Passphrase Encryption (Version 2.1)

Archives that contain credentials (`settings` and `full_backup`, where `_contains_secrets: true`) are exported as **v2.1** passphrase-encrypted containers so sensitive data (API keys, MCP authorization headers, chat history, database, and attachments) never lands on disk in plaintext.

Outer ZIP layout for v2.1:

```text
backup.lumenflow
├── manifest.json                 # _version: "2.1", _min_reader_version: "2.1", encryption: { ... }
└── payload.enc                   # AES-256-GCM ciphertext || 16-byte authentication tag (stored uncompressed)
```

`encryption` object fields:

| Field | Type | Constraints |
| --- | --- | --- |
| `algorithm` | string | Fixed `AES-256-GCM` |
| `kdf` | string | Fixed `PBKDF2-HMAC-SHA256` |
| `iterations` | integer | Default `210000`; reader accepts `100000`–`1000000` |
| `salt` | string | Base64-encoded random salt (`16` bytes on write; `16`–`64` bytes accepted on read) |
| `nonce` | string | Base64-encoded random `12`-byte GCM nonce |

Encryption & verification procedure:
1. Build the inner unencrypted v2.0 `.lumenflow` ZIP (which compresses payload files and records their SHA-256 hashes).
2. Derive a 256-bit key using `PBKDF2-HMAC-SHA256(UTF8(passphrase), salt, iterations)`.
3. Encrypt the inner ZIP bytes with `AES-256-GCM` using `nonce` and Additional Authenticated Data (AAD) `UTF8("lumenflow:2.1:<_type>")`.
4. Store `ciphertext || tag` as `payload.enc` (`role: "encrypted_payload"`, `CompressionType.none`) and record its size and SHA-256 in the outer `manifest.json`.
5. On read, verify the outer ZIP and `payload.enc` SHA-256, authenticate and decrypt with the passphrase and AAD, parse the inner v2.0 archive (nested v2.1 is rejected), and verify that the inner `_type` matches the outer `_type`.

## 4. Security and limits

- Reject empty, absolute, drive-qualified, backslash-containing, `.`/`..` segment, empty-segment, case-insensitively duplicated paths, symlinks, and unsupported ZIP compression methods.
- Normalize paths with `/`.
- Maximum total uncompressed payload (and outer `payload.enc`): **512 MB**.
- Maximum single file: **256 MB**.
- Maximum archive entries: **5000**.
- Reject `manifest.json` as a payload path.
- Reject non-ZIP v1 JSON with `FormatException('Legacy lumenflow v1 is not supported')`.
- Settings and full backup archives set `_contains_secrets: true` because they include API keys and MCP credentials, and all new exports are passphrase-encrypted using v2.1.

## 5. Payload schemas

### 5.1 settings/settings.json

A flat JSON object of the application's setting keys and values, including platform configuration. It is the same object returned by `SettingsService.exportSettingsToJson()`.

### 5.2 conversation/conversation.json

The raw conversation document, without an additional v1 wrapper:

```json
{
  "id": "conversation-id",
  "title": "Conversation title",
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

`memory`, `memory_notes`, and `prompt_preset_snapshot` are optional. The manifest carries the v2 type and version; the conversation JSON does not repeat `_format`, `_version`, or `_type`.

Attachments are stored under `conversation/attachments/<n>_<sanitized-name>`, with a 1-based numeric prefix in message order. Importers pair files by the sanitized name and rebuild local paths.

### 5.3 character/character.xml

The role card XML. Its root element is `<system_instruction>`. The `<worldview_background>` section is no longer part of v2 character XML; world background lives in `world_info.json`. Readers that encounter an old XML during import may migrate that section once, producing a world info file and removing the section from the stored XML.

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

Limits and validation:

- `_format` must be `lumenflow_world_info`; `_version` must be `1`.
- Up to **500** entries.
- Entry `content` up to **4000** characters.
- Up to **20** primary keys and **20** secondary keys per entry.
- Regex keys up to **200** characters; invalid regexes are rejected.
- Entry IDs must be unique.
- Every entry must have at least one primary key.
- `position` must be one of `system`, `before_preset`, `after_preset`, `at_depth`.
- `depth`, `sticky`, and `cooldown` are integers in **0–1000**.
- `group` is up to **64** characters.
- `probability` is **0–100**.
- `recursive` is a boolean.
- `min_activations` is **0–50**; `recursion_depth` is **0–10**.
- Unknown categories, match modes, or positions are rejected.

Categories: `character`, `location`, `item`, `rule`, `event`, `lore`, `other`.  
Match modes: `substring`, `word`, `regex`.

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

`name`, `description`, `author`, `version`, `language`, `tags`, and `icon` are optional. Missing or malformed metadata falls back to the XML `<role_name>` and import-dialog fields.

### 5.6 character/avatar.png

- PNG only; the signature is validated.
- `avatar.png` takes precedence over `meta.icon` when rendering.
- The longest side is resized to at most **1024**.
- If the encoded PNG exceeds **2 MB**, it is downsampled to **768**, then **512**.
- If it is still over 2 MB, the avatar is rejected.
- A corrupt avatar is ignored; the character card remains importable with its fallback icon.

### 5.7 character/illustration.png

- PNG only; the signature is validated.
- Optional full-body illustration for the character card preview.
- The longest side is resized to at most **2048**.
- If the encoded PNG exceeds **8 MB**, it is downsampled to **1024**, **768**, then **512**.
- If it is still over 8 MB, the illustration is rejected.
- A corrupt illustration is ignored; the card remains importable and shows the no-illustration placeholder.

### 5.8 character/growth.json and character/stages/

Optional character growth blueprint (`_format: "lumenflow_character_growth"`, `_version: 1`) defining custom metrics (up to 4), intimacy settings, growth stages (1–20, with exactly one initial stage), stage persona overlays, and transition conditions. Optional stage-specific PNG images live under `character/stages/<stage_id>/avatar.png` (`role: stage_avatar`) and `character/stages/<stage_id>/illustration.png` (`role: stage_illustration`) and follow the same PNG size/dimension validation rules as `avatar.png` and `illustration.png`. Runtime growth progress is stored per conversation inside `conversation/conversation.json` (`memory`), keeping the character blueprint immutable.

## 6. World info activation

1. The caller supplies scan text. The app uses the current message plus the most recent `scan_depth` messages. If fewer than `min_activations` entries activate and older messages exist, the scan window is expanded until the minimum is met or the window reaches all eligible messages.
2. `background` is always injected in the system-prompt block and is not counted against the entry budget.
3. Entries activate when a primary key matches. If `secondary_keys` is non-empty, at least one secondary key must also match.
4. `substring` matches substrings; `word` uses word boundaries and falls back to substring for CJK; `regex` uses a regular expression.
5. `probability` is evaluated with a stable hash of the entry ID and scan text, so the same input produces the same result. `0` never activates; `100` always activates.
6. `sticky` keeps an entry active for N messages after its last match. `cooldown` suppresses activation for N messages after a previous match unless `sticky` keeps it active.
7. Recursive activation: when `recursion_depth` is greater than zero, the content of an activated entry with `recursive: true` is scanned for other entries' keys, for up to that many levels.
8. Inclusion groups: entries with the same non-empty `group` compete; only the best entry (priority, then matched key length, then ID) is admitted. Other entries are skipped with reason `group`.
9. Ordering: priority descending, then matched key length descending, then id.
10. Entries are admitted in that order while they fit `budget_tokens`. An entry that does not fit is skipped with reason `budget`; smaller lower-priority entries may still be admitted.
11. Injection position:
    - `system`: system-prompt world-info block with the background.
    - `before_preset` / `after_preset`: inserted immediately before/after the character card.
    - `at_depth`: inserted into the request history as a synthetic user message at `depth` messages from the end; the message is clearly marked as background, not user speech, and is not persisted.
12. Injected block:

```text
[世界书 · 浮生书店]
[世界背景]
……

[浮生书店]
……
```

13. System prompt order: base → custom → before-preset world info → preset → after-preset world info → note instruction → recall instruction → system world info → memory.

## 7. Generator output

The built-in Character Card Studio (`lib/screens/character_studio/`) exports a character card ZIP via `LumenflowArchive`. It writes `manifest.json` first and computes SHA-256 for every payload. A typical manifest:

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
    { "path": "character/avatar.png", "role": "avatar", "size": 29728, "sha256": "…" }
  ]
}
```

The generator omits `character/world_info.json` when both background and entries are empty, and omits `character/avatar.png` when no avatar is selected.

## 8. Compatibility

- v2.1 (passphrase-encrypted) and v2.0 (unencrypted) are the supported container versions.
- Legacy v2.0 `settings` and `full_backup` archives remain readable for backward compatibility; all new `settings` and `full_backup` exports use v2.1 passphrase encryption.
- Standalone raw `.json` conversation import remains available and carries no attachments or character files.
- The native world info format is **not** SillyTavern-compatible.
