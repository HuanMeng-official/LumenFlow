import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../models/attachment.dart';
import '../models/conversation.dart';
import '../models/conversation_memory.dart';
import '../models/global_memory.dart';
import '../models/memory_note.dart';
import '../models/message.dart';
import '../models/roleplay_memory.dart';
import '../models/token_usage.dart';
import '../utils/path_utils.dart';

/// LumenFlow 内置 FTS5 自动同步触发器白名单（用于整库备份恢复时的严格 SQL 校验，防止注入恶意触发器）。
const Map<String, String> kLumenFlowFts5Triggers = <String, String>{
  'conversations_fts_ai': '''
    AFTER INSERT ON conversations BEGIN
      INSERT INTO conversations_fts(rowid, title)
      VALUES (new.rowid, new.title);
    END
  ''',
  'conversations_fts_ad': '''
    AFTER DELETE ON conversations BEGIN
      INSERT INTO conversations_fts(conversations_fts, rowid, title)
      VALUES ('delete', old.rowid, old.title);
    END
  ''',
  'conversations_fts_au': '''
    AFTER UPDATE OF title ON conversations BEGIN
      INSERT INTO conversations_fts(conversations_fts, rowid, title)
      VALUES ('delete', old.rowid, old.title);
      INSERT INTO conversations_fts(rowid, title)
      VALUES (new.rowid, new.title);
    END
  ''',
  'messages_fts_ai': '''
    AFTER INSERT ON messages BEGIN
      INSERT INTO messages_fts(rowid, content, reasoning_content)
      VALUES (new.rowid, new.content, new.reasoning_content);
    END
  ''',
  'messages_fts_ad': '''
    AFTER DELETE ON messages BEGIN
      INSERT INTO messages_fts(messages_fts, rowid, content, reasoning_content)
      VALUES ('delete', old.rowid, old.content, old.reasoning_content);
    END
  ''',
  'messages_fts_au': '''
    AFTER UPDATE OF content, reasoning_content ON messages BEGIN
      INSERT INTO messages_fts(messages_fts, rowid, content, reasoning_content)
      VALUES ('delete', old.rowid, old.content, old.reasoning_content);
      INSERT INTO messages_fts(rowid, content, reasoning_content)
      VALUES (new.rowid, new.content, new.reasoning_content);
    END
  ''',
};

String _normalizeSqlForCompare(String sql) =>
    sql.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

/// 校验 sqlite_master 中的触发器是否严格匹配 LumenFlow 内置 FTS5 同步触发器定义。
bool isAllowedLumenFlowFts5Trigger(String name, String? sql) {
  final expectedBody = kLumenFlowFts5Triggers[name];
  if (expectedBody == null || sql == null || sql.trim().isEmpty) return false;
  final expectedFull = _normalizeSqlForCompare(
    'CREATE TRIGGER $name $expectedBody',
  );
  final actual = _normalizeSqlForCompare(sql).replaceFirst(
    'create trigger if not exists ',
    'create trigger ',
  );
  return actual == expectedFull;
}

/// 独占持有 sqlite3.Database 句柄的后台数据库 Worker Isolate 入口。
///
/// 严格遵守三条底层不变量：
/// 1. 单一归属：原生 sqlite3.Database 仅在本 Isolate 内打开、读写、checkpoint 与关闭，绝不跨 Isolate 共享句柄；
/// 2. 零并发锁冲突：单一 Isolate + 单一 ReceivePort FIFO 串行调度，主线程不再直接打开数据库文件，杜绝 database is locked；
/// 3. 批量事务化：所有多语句/批量写入均包裹在 BEGIN IMMEDIATE TRANSACTION ... COMMIT（失败回滚）与预编译语句中。
void conversationDbWorkerMain(SendPort hostPort) {
  final receivePort = ReceivePort();
  hostPort.send(receivePort.sendPort);

  final engine = _ConversationDbEngine();

  receivePort.listen((dynamic message) {
    if (message is! List || message.length < 3) return;
    final id = message[0] as int;
    final op = message[1] as String;
    final args = (message[2] as List).cast<Object?>();

    try {
      final result = engine.handle(op, args);
      hostPort.send(<Object?>[id, true, result]);
      if (op == 'shutdown') {
        receivePort.close();
      }
    } catch (error) {
      hostPort.send(<Object?>[id, false, _serializeDbError(error)]);
    }
  });
}

List<Object?> _serializeDbError(Object error) {
  if (error is StateError) {
    return <Object?>['state', error.message];
  }
  if (error is FormatException) {
    return <Object?>['format', error.message];
  }
  if (error is ArgumentError) {
    return <Object?>['argument', error.message?.toString() ?? error.toString()];
  }
  if (error is SqliteException) {
    return <Object?>[
      'sqlite',
      error.message,
      error.extendedResultCode,
      error.explanation,
      error.causingStatement,
    ];
  }
  return <Object?>['unknown', error.toString()];
}

Object rehydrateConversationDbError(Object? payload) {
  if (payload is List && payload.length >= 2) {
    final kind = payload[0] as String;
    final message = payload[1] as String;
    switch (kind) {
      case 'state':
        return StateError(message);
      case 'format':
        return FormatException(message);
      case 'argument':
        return ArgumentError(message);
      case 'sqlite':
        final extCode = payload.length >= 3 && payload[2] is int
            ? payload[2] as int
            : 1;
        final explanation = payload.length >= 4 ? payload[3] as String? : null;
        final stmt = payload.length >= 5 ? payload[4] as String? : null;
        return SqliteException(
          extendedResultCode: extCode,
          message: message,
          explanation: explanation,
          causingStatement: stmt,
        );
    }
  }
  return StateError(payload?.toString() ?? 'Unknown database worker error');
}

class _ConversationDbEngine {
  static const int schemaVersion = 12;

  Database? _db;
  bool _fts5Enabled = false;
  bool _forceFts5Rebuild = false;

  Database get _openDb {
    final db = _db;
    if (db == null) {
      throw StateError('ConversationDatabase worker is not open');
    }
    return db;
  }

  static void _tryRollback(Database db) {
    try {
      db.execute('ROLLBACK');
    } catch (_) {
      // SQLite 可能已因磁盘满或 I/O 错误自动回滚，忽略二次异常以免掩盖原错误。
    }
  }

  Object? handle(String op, List<Object?> args) {
    switch (op) {
      case 'open':
        return _open(args[0] as String);
      case 'backfill_legacy_prefs':
        _backfillLegacyPrefs(
          thinkingMode: args[0] as bool,
          promptPresetEnabled: args[1] as bool,
          promptPresetId: args[2] as String,
        );
        return null;
      case 'migrate_from_prefs':
        _migrateFromPrefs(
          conversationsString: args[0] as String?,
          currentConversationId: args[1] as String?,
        );
        return null;
      case 'debug_schema_version':
        return _openDb.select('PRAGMA user_version').first.values.first as int;
      case 'debug_execute':
        _openDb.execute(
          args[0] as String,
          (args[1] as List).cast<Object?>(),
        );
        return null;
      case 'debug_isolate_name':
        return Isolate.current.debugName ?? '';
      case 'debug_fts5_enabled':
        return _fts5Enabled;
      case 'get_conversations':
        return _getConversations();
      case 'get_sync_manifest':
        return _getConversationSyncManifest();
      case 'search_conversations':
        return _searchConversations(args[0] as String);
      case 'get_conversation_by_id':
        return _getConversationById(args[0] as String);
      case 'get_conversation_page':
        return _getConversationPage(
          id: args[0] as String,
          limit: args[1] as int,
          beforeTimestampMs: args[2] as int?,
          beforeMessageId: args[3] as String?,
        );
      case 'create_conversation':
        return _createConversation(
          id: args[0] as String,
          title: args[1] as String,
          createdAtMs: args[2] as int,
          updatedAtMs: args[3] as int,
          thinkingMode: args[4] as bool,
          promptPresetEnabled: args[5] as bool,
          promptPresetId: args[6] as String,
          isPinned: args[7] as bool,
          platformId: args[8] as String,
          model: args[9] as String,
        );
      case 'import_conversation':
        _importConversation(args[0] as Conversation);
        return null;
      case 'update_conversation':
        _updateConversation(args[0] as Conversation);
        return null;
      case 'update_conversation_pinned':
        {
          final nowMs = DateTime.now().millisecondsSinceEpoch;
          _openDb.execute(
            '''
            UPDATE conversations
            SET is_pinned = ?, updated_at = CASE WHEN updated_at >= ? THEN updated_at + 1 ELSE ? END
            WHERE id = ?
            ''',
            [(args[1] as bool) ? 1 : 0, nowMs, nowMs, args[0] as String],
          );
        }
        return null;
      case 'update_conversation_preferences':
        {
          final nowMs = DateTime.now().millisecondsSinceEpoch;
          _openDb.execute(
            '''
            UPDATE conversations
            SET thinking_mode = ?, prompt_preset_enabled = ?, prompt_preset_id = ?,
                updated_at = CASE WHEN updated_at >= ? THEN updated_at + 1 ELSE ? END
            WHERE id = ?
            ''',
            [
              (args[1] as bool) ? 1 : 0,
              (args[2] as bool) ? 1 : 0,
              args[3] as String,
              nowMs,
              nowMs,
              args[0] as String,
            ],
          );
        }
        return null;
      case 'update_conversation_model':
        _openDb.execute(
          '''
          UPDATE conversations
          SET platform_id = ?, model = ?
          WHERE id = ?
          ''',
          [args[1] as String, args[2] as String, args[0] as String],
        );
        return null;
      case 'append_message':
        _appendMessage(args[0] as String, args[1] as Message);
        return null;
      case 'update_message_streaming_text':
        _updateMessageStreamingText(
          id: args[0] as String,
          content: args[1] as String,
          reasoningContent: args[2] as String?,
          reasoningDurationMs: args[3] as int?,
          statusIndex: args[4] as int,
          tokenUsageJson: args[5] as String?,
          timestampMs: args[6] as int,
        );
        return null;
      case 'update_message_full':
        _updateMessageFull(args[0] as Message);
        return null;
      case 'delete_conversation':
        _deleteConversation(args[0] as String);
        return null;
      case 'get_conversation_memory':
        return _getConversationMemory(args[0] as String);
      case 'save_conversation_memory':
        _saveConversationMemory(
          args[0] as String,
          args[1] as ConversationMemory,
        );
        return null;
      case 'delete_conversation_memory':
        {
          final convId = args[0] as String;
          final touchUpdatedAt = args.length > 1 ? (args[1] as bool) : true;
          final hadRow = _openDb.select(
            'SELECT 1 FROM conversation_memory WHERE conversation_id = ?',
            [convId],
          ).isNotEmpty;
          _openDb.execute(
            'DELETE FROM conversation_memory WHERE conversation_id = ?',
            [convId],
          );
          if (touchUpdatedAt && hadRow) {
            final nowMs = DateTime.now().millisecondsSinceEpoch;
            _openDb.execute(
              '''
              UPDATE conversations
              SET updated_at = CASE WHEN updated_at >= ? THEN updated_at + 1 ELSE ? END
              WHERE id = ?
              ''',
              [nowMs, nowMs, convId],
            );
          }
        }
        return null;
      case 'get_deleted_tombstones':
        return _readDeletedTombstones(_openDb);
      case 'record_deleted_tombstone':
        _recordDeletedTombstone(
          _openDb,
          args[0] as String,
          args[1] as int,
        );
        return null;
      case 'append_memory_note':
        _appendMemoryNote(args[0] as MemoryNote);
        return null;
      case 'get_memory_notes':
        return _getMemoryNotes(
          args[0] as String,
          onlyPending: args[1] as bool,
        );
      case 'mark_memory_notes_processed':
        _markMemoryNotesProcessed(
          args[0] as String,
          (args[1] as List).cast<String>(),
        );
        return null;
      case 'update_conversation_title':
        _openDb.execute(
          'UPDATE conversations SET title = ?, updated_at = ? WHERE id = ?',
          [
            args[1] as String,
            DateTime.now().millisecondsSinceEpoch,
            args[0] as String,
          ],
        );
        return null;
      case 'get_current_conversation_id':
        return _getCurrentConversationId();
      case 'clear_current_conversation_id':
        _openDb.execute(
          'DELETE FROM settings WHERE key = ?',
          ['current_conversation_id'],
        );
        return null;
      case 'set_current_conversation_id':
        _openDb.execute(
          'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
          ['current_conversation_id', args[0] as String],
        );
        return null;
      case 'is_attachment_path_referenced':
        return _isAttachmentPathReferenced(args[0] as String);
      case 'is_preview_path_referenced':
        return _isComputerUsePreviewPathReferenced(args[0] as String);
      case 'get_conversation_count':
        return _openDb
                .select('SELECT COUNT(*) as count FROM conversations')
                .first['count']
            as int;
      case 'get_all_global_memories':
        return _getAllGlobalMemories();
      case 'upsert_global_memory':
        _upsertGlobalMemory(args[0] as GlobalMemoryEntry);
        return null;
      case 'delete_global_memory':
        return _deleteGlobalMemory(args[0] as String);
      case 'clear_global_memories':
        _openDb.execute('DELETE FROM global_memories');
        return null;
      case 'replace_all_global_memories':
        _replaceAllGlobalMemories(
          (args[0] as List).cast<GlobalMemoryEntry>(),
        );
        return null;
      case 'query_other_normal_messages':
        return _queryOtherNormalConversationMessages(
          excludeConversationId: args[0] as String,
          terms: (args[1] as List).cast<String>(),
          limit: args[2] as int,
        );
      case 'query_other_normal_memories':
        return _queryOtherNormalConversationMemories(
          excludeConversationId: args[0] as String,
          limit: args[1] as int,
        );
      case 'export_snapshot_bytes':
        return _exportSnapshotBytes();
      case 'remap_attachment_paths':
        return _remapAttachmentPaths(args[0] as String);
      case 'remap_preview_paths':
        return _remapComputerUsePreviewPaths(args[0] as String);
      case 'rebuild_fts_indexes':
        _rebuildFtsIndexes();
        return null;
      case 'get_global_memory_count':
        return _openDb
                .select('SELECT COUNT(*) as count FROM global_memories')
                .first['count']
            as int;
      case 'close':
      case 'shutdown':
        _closeDb();
        return null;
      default:
        throw ArgumentError('Unsupported DB worker op: $op');
    }
  }

  Map<String, bool> _open(String dbPath) {
    if (_db != null) {
      return const <String, bool>{
        'needsLegacyGlobalPrefs': false,
        'needsPrefsMigration': false,
      };
    }

    Database? opened;
    try {
      final db = sqlite3.open(dbPath);
      opened = db;

      db.execute('PRAGMA trusted_schema = OFF');
      db.execute('PRAGMA busy_timeout = 5000');
      db.execute('PRAGMA foreign_keys = ON');
      db.execute('PRAGMA recursive_triggers = ON');
      try {
        db.execute('PRAGMA journal_mode = WAL');
        db.execute('PRAGMA synchronous = NORMAL');
        db.execute('PRAGMA temp_store = MEMORY');
      } catch (_) {
        // 内存库或不支持 WAL 的文件系统静默回退默认日志模式。
      }

      var needsLegacyGlobalPrefs = false;
      db.execute('BEGIN IMMEDIATE TRANSACTION');
      try {
        _createTables(db);
        needsLegacyGlobalPrefs = _migrateSchema(db);
        db.execute('COMMIT');
      } catch (_) {
        _tryRollback(db);
        rethrow;
      }

      /*
       * 独立检查/构建 FTS5 全文检索索引：如底层平台 SQLite 未编译 FTS5/trigram，
       * 仅记录 _fts5Enabled = false 并无缝回退 LIKE/instr，绝不阻塞数据库打开。
       */
      _ensureFts5Support(db);

      final migratedRows = db.select(
        'SELECT value FROM settings WHERE key = ?',
        ['migrated'],
      );
      final needsPrefsMigration = migratedRows.isEmpty;

      _db = db;
      return <String, bool>{
        'needsLegacyGlobalPrefs': needsLegacyGlobalPrefs,
        'needsPrefsMigration': needsPrefsMigration,
      };
    } catch (_) {
      opened?.close();
      _db = null;
      rethrow;
    }
  }

  void _closeDb() {
    final existing = _db;
    _db = null;
    _fts5Enabled = false;
    if (existing != null) {
      try {
        existing.execute('PRAGMA wal_checkpoint(TRUNCATE)');
      } catch (_) {
        // 非 WAL 或只读环境忽略 checkpoint 异常。
      }
      existing.close();
    }
  }

  void _backfillLegacyPrefs({
    required bool thinkingMode,
    required bool promptPresetEnabled,
    required String promptPresetId,
  }) {
    final db = _openDb;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      db.execute(
        'UPDATE conversations SET thinking_mode = ?, prompt_preset_enabled = ?, prompt_preset_id = ?',
        [thinkingMode ? 1 : 0, promptPresetEnabled ? 1 : 0, promptPresetId],
      );
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  void _migrateFromPrefs({
    required String? conversationsString,
    required String? currentConversationId,
  }) {
    final db = _openDb;
    if (conversationsString == null) {
      db.execute(
        'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
        ['migrated', 'true'],
      );
      return;
    }

    final conversationsJson = jsonDecode(conversationsString) as List;

    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      final convStmt = db.prepare('''
        INSERT OR REPLACE INTO conversations (id, title, created_at, updated_at)
        VALUES (?, ?, ?, ?)
      ''');
      final msgStmt = db.prepare('''
        INSERT OR REPLACE INTO messages (
          id, conversation_id, content, reasoning_content, reasoning_duration_ms,
          is_user, timestamp, status, variants, active_variant_index, tool_calls,
          token_usage
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''');
      final attStmt = db.prepare('''
        INSERT OR REPLACE INTO attachments (
          id, message_id, file_name, file_path, url, type, file_size, mime_type, created_at
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''');
      try {
        for (final json in conversationsJson) {
          final conversation = Conversation.fromJson(
            json as Map<String, dynamic>,
          );
          convStmt.execute([
            conversation.id,
            conversation.title,
            conversation.createdAt.millisecondsSinceEpoch,
            conversation.updatedAt.millisecondsSinceEpoch,
          ]);
          for (final message in conversation.messages) {
            msgStmt.execute([
              message.id,
              conversation.id,
              message.content,
              message.reasoningContent,
              message.reasoningDurationMs,
              message.isUser ? 1 : 0,
              message.timestamp.millisecondsSinceEpoch,
              message.status.index,
              message.variants.isEmpty
                  ? null
                  : jsonEncode(
                      message.variants.map((v) => v.toJson()).toList(),
                    ),
              message.activeVariantIndex,
              message.toolCalls.isEmpty
                  ? null
                  : jsonEncode(
                      message.toolCalls.map((c) => c.toJson()).toList(),
                    ),
              message.tokenUsage == null || !message.tokenUsage!.hasData
                  ? null
                  : jsonEncode(message.tokenUsage!.toJson()),
            ]);
            for (final attachment in message.attachments) {
              attStmt.execute([
                attachment.id,
                message.id,
                attachment.fileName,
                attachment.filePath,
                attachment.url,
                attachment.type.index,
                attachment.fileSize,
                attachment.mimeType,
                attachment.createdAt.millisecondsSinceEpoch,
              ]);
            }
          }
        }
      } finally {
        attStmt.close();
        msgStmt.close();
        convStmt.close();
      }

      if (currentConversationId != null) {
        db.execute(
          'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
          ['current_conversation_id', currentConversationId],
        );
      }
      db.execute(
        'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
        ['migrated', 'true'],
      );
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  // 返回是否需要从旧版全局 SharedPreferences 回填 v1 -> v2 会话偏好。
  bool _migrateSchema(Database db) {
    final currentVersion =
        db.select('PRAGMA user_version').first.values.first as int;
    final columns = db
        .select('PRAGMA table_info(conversations)')
        .map((row) => row['name'] as String)
        .toSet();

    var needsLegacyGlobalPrefs = false;
    if (currentVersion < 2) {
      final addedColumns = <String>[];
      if (!columns.contains('thinking_mode')) {
        db.execute(
          'ALTER TABLE conversations ADD COLUMN thinking_mode INTEGER NOT NULL DEFAULT 0',
        );
        addedColumns.add('thinking_mode');
      }
      if (!columns.contains('prompt_preset_enabled')) {
        db.execute(
          'ALTER TABLE conversations ADD COLUMN prompt_preset_enabled INTEGER NOT NULL DEFAULT 0',
        );
        addedColumns.add('prompt_preset_enabled');
      }
      if (!columns.contains('prompt_preset_id')) {
        db.execute(
          "ALTER TABLE conversations ADD COLUMN prompt_preset_id TEXT NOT NULL DEFAULT ''",
        );
        addedColumns.add('prompt_preset_id');
      }
      if (!columns.contains('is_pinned')) {
        db.execute(
          'ALTER TABLE conversations ADD COLUMN is_pinned INTEGER NOT NULL DEFAULT 0',
        );
      }
      if (addedColumns.isNotEmpty) {
        needsLegacyGlobalPrefs = true;
      }
    } else if (!columns.contains('is_pinned')) {
      db.execute(
        'ALTER TABLE conversations ADD COLUMN is_pinned INTEGER NOT NULL DEFAULT 0',
      );
    }

    if (!columns.contains('platform_id')) {
      db.execute(
        "ALTER TABLE conversations ADD COLUMN platform_id TEXT NOT NULL DEFAULT ''",
      );
    }
    if (!columns.contains('model')) {
      db.execute(
        "ALTER TABLE conversations ADD COLUMN model TEXT NOT NULL DEFAULT ''",
      );
    }

    final messageColumns = db
        .select('PRAGMA table_info(messages)')
        .map((row) => row['name'] as String)
        .toSet();
    if (!messageColumns.contains('variants')) {
      db.execute('ALTER TABLE messages ADD COLUMN variants TEXT');
    }
    if (!messageColumns.contains('active_variant_index')) {
      db.execute(
        'ALTER TABLE messages ADD COLUMN active_variant_index INTEGER NOT NULL DEFAULT 0',
      );
    }
    if (!messageColumns.contains('tool_calls')) {
      db.execute('ALTER TABLE messages ADD COLUMN tool_calls TEXT');
    }
    if (!messageColumns.contains('reasoning_duration_ms')) {
      db.execute(
        'ALTER TABLE messages ADD COLUMN reasoning_duration_ms INTEGER',
      );
    }
    if (!messageColumns.contains('token_usage')) {
      db.execute('ALTER TABLE messages ADD COLUMN token_usage TEXT');
    }

    final memoryColumns = db
        .select('PRAGMA table_info(conversation_memory)')
        .map((row) => row['name'] as String)
        .toSet();
    if (memoryColumns.isNotEmpty &&
        !memoryColumns.contains('roleplay_state')) {
      db.execute(
        'ALTER TABLE conversation_memory ADD COLUMN roleplay_state TEXT',
      );
    }

    if (currentVersion < 12) {
      _forceFts5Rebuild = true;
    }
    if (currentVersion < schemaVersion) {
      db.execute('PRAGMA user_version = $schemaVersion');
    }
    return needsLegacyGlobalPrefs;
  }

  void _createTables(Database db) {
    db.execute('''
      CREATE TABLE IF NOT EXISTS conversations (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        thinking_mode INTEGER NOT NULL DEFAULT 0,
        prompt_preset_enabled INTEGER NOT NULL DEFAULT 0,
        prompt_preset_id TEXT NOT NULL DEFAULT '',
        is_pinned INTEGER NOT NULL DEFAULT 0,
        platform_id TEXT NOT NULL DEFAULT '',
        model TEXT NOT NULL DEFAULT ''
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS messages (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        content TEXT NOT NULL,
        reasoning_content TEXT,
        reasoning_duration_ms INTEGER,
        is_user INTEGER NOT NULL,
        timestamp INTEGER NOT NULL,
        status INTEGER NOT NULL,
        variants TEXT,
        active_variant_index INTEGER NOT NULL DEFAULT 0,
        tool_calls TEXT,
        token_usage TEXT,
        FOREIGN KEY (conversation_id) REFERENCES conversations (id) ON DELETE CASCADE
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS attachments (
        id TEXT PRIMARY KEY,
        message_id TEXT NOT NULL,
        file_name TEXT NOT NULL,
        file_path TEXT,
        url TEXT,
        type INTEGER NOT NULL,
        file_size INTEGER,
        mime_type TEXT,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (message_id) REFERENCES messages (id) ON DELETE CASCADE
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS conversation_memory (
        conversation_id TEXT PRIMARY KEY,
        summary TEXT NOT NULL DEFAULT '',
        emotional_state TEXT NOT NULL DEFAULT '',
        facts TEXT NOT NULL DEFAULT '[]',
        rejected TEXT NOT NULL DEFAULT '[]',
        covered_until_message_id TEXT,
        fingerprint TEXT,
        updated_at INTEGER,
        roleplay_state TEXT
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS conversation_memory_notes (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        kind TEXT NOT NULL,
        text TEXT NOT NULL,
        quote TEXT,
        reason TEXT,
        source_message_id TEXT,
        created_at INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending'
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS global_memories (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL DEFAULT 'other',
        content TEXT NOT NULL,
        source TEXT NOT NULL DEFAULT 'manual',
        source_conversation_id TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_messages_conversation ON messages(conversation_id)',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_messages_conversation_timestamp '
      'ON messages(conversation_id, timestamp)',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_attachments_message ON attachments(message_id)',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_conversations_updated ON conversations(updated_at)',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_memory_notes_conversation '
      'ON conversation_memory_notes(conversation_id, status)',
    );
    db.execute(
      'CREATE INDEX IF NOT EXISTS idx_global_memories_updated '
      'ON global_memories(updated_at DESC)',
    );
  }

  // 初始化外部内容 FTS5（trigram 分词，支持中英文子串毫秒级检索）与自动同步触发器。
  void _ensureFts5Support(Database db) {
    try {
      final existingTables = db
          .select(
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN ('conversations_fts', 'messages_fts')",
          )
          .map((row) => row['name'] as String)
          .toSet();
      final needsRebuild =
          _forceFts5Rebuild ||
          !existingTables.contains('conversations_fts') ||
          !existingTables.contains('messages_fts');
      _forceFts5Rebuild = false;

      db.execute('BEGIN IMMEDIATE TRANSACTION');
      try {
        db.execute('''
          CREATE VIRTUAL TABLE IF NOT EXISTS conversations_fts USING fts5(
            title,
            content='conversations',
            content_rowid='rowid',
            tokenize='trigram'
          )
        ''');
        db.execute('''
          CREATE VIRTUAL TABLE IF NOT EXISTS messages_fts USING fts5(
            content,
            reasoning_content,
            content='messages',
            content_rowid='rowid',
            tokenize='trigram'
          )
        ''');

        for (final entry in kLumenFlowFts5Triggers.entries) {
          db.execute(
            'CREATE TRIGGER IF NOT EXISTS ${entry.key} ${entry.value}',
          );
        }

        if (needsRebuild) {
          db.execute(
            "INSERT INTO conversations_fts(conversations_fts) VALUES('rebuild')",
          );
          db.execute(
            "INSERT INTO messages_fts(messages_fts) VALUES('rebuild')",
          );
        }
        db.execute('COMMIT');
        _fts5Enabled = true;
      } catch (_) {
        _tryRollback(db);
        _fts5Enabled = false;
      }
    } catch (_) {
      _fts5Enabled = false;
    }
  }

  List<Conversation> _getConversations() {
    final result = _openDb.select('''
      SELECT id, title, created_at, updated_at,
             thinking_mode, prompt_preset_enabled, prompt_preset_id, is_pinned,
             platform_id, model
      FROM conversations
      ORDER BY is_pinned DESC, updated_at DESC
    ''');

    return result
        .map(
          (row) => Conversation(
            id: row['id'] as String,
            title: row['title'] as String,
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              row['created_at'] as int,
            ),
            updatedAt: DateTime.fromMillisecondsSinceEpoch(
              row['updated_at'] as int,
            ),
            messages: [],
            thinkingMode: (row['thinking_mode'] as int? ?? 0) == 1,
            promptPresetEnabled:
                (row['prompt_preset_enabled'] as int? ?? 0) == 1,
            promptPresetId: row['prompt_preset_id'] as String? ?? '',
            isPinned: (row['is_pinned'] as int? ?? 0) == 1,
            platformId: row['platform_id'] as String? ?? '',
            model: row['model'] as String? ?? '',
          ),
        )
        .toList();
  }

  List<List<Object?>> _getConversationSyncManifest() {
    final rows = _openDb.select('''
      SELECT c.id AS id, c.updated_at AS updated_at, COUNT(m.id) AS message_count
      FROM conversations c
      LEFT JOIN messages m ON m.conversation_id = c.id
      GROUP BY c.id
      ORDER BY c.updated_at DESC
    ''');
    return rows
        .map(
          (row) => <Object?>[
            row['id'] as String,
            row['updated_at'] as int? ?? 0,
            row['message_count'] as int? ?? 0,
          ],
        )
        .toList(growable: false);
  }

  List<Conversation> _searchConversations(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return _getConversations();

    /*
     * FTS5 trigram 支持 3 个及以上 Unicode 码点的中英文子串索引检索；
     * 1~2 字极短查询或无 FTS5 环境自动无缝回退到 instr(lower(...))。
     */
    if (_fts5Enabled && trimmed.runes.length >= 3) {
      final ftsPhrase = '"${trimmed.replaceAll('"', '""')}"';
      try {
        final result = _openDb.select('''
          SELECT c.id, c.title, c.created_at, c.updated_at,
                 c.thinking_mode, c.prompt_preset_enabled, c.prompt_preset_id,
                 c.is_pinned, c.platform_id, c.model
          FROM conversations c
          WHERE c.rowid IN (
            SELECT rowid FROM conversations_fts WHERE conversations_fts MATCH ?
          )
             OR c.id IN (
               SELECT DISTINCT m.conversation_id
               FROM messages m
               INNER JOIN messages_fts f ON f.rowid = m.rowid
               WHERE messages_fts MATCH ?
             )
          ORDER BY c.is_pinned DESC, c.updated_at DESC
        ''', [ftsPhrase, ftsPhrase]);
        return _rowsToConversationHeaders(result);
      } catch (_) {
        // 极端符号输入导致 FTS5 语法异常时安全回退。
      }
    }

    final result = _openDb.select('''
      SELECT c.id, c.title, c.created_at, c.updated_at,
             c.thinking_mode, c.prompt_preset_enabled, c.prompt_preset_id,
             c.is_pinned, c.platform_id, c.model
      FROM conversations c
      WHERE instr(lower(c.title), lower(?)) > 0
         OR EXISTS (
           SELECT 1
           FROM messages m
           WHERE m.conversation_id = c.id
             AND (
               instr(lower(m.content), lower(?)) > 0
               OR instr(lower(COALESCE(m.reasoning_content, '')), lower(?)) > 0
             )
         )
      ORDER BY c.is_pinned DESC, c.updated_at DESC
    ''', [trimmed, trimmed, trimmed]);

    return _rowsToConversationHeaders(result);
  }

  List<Conversation> _rowsToConversationHeaders(ResultSet result) {
    return result
        .map(
          (row) => Conversation(
            id: row['id'] as String,
            title: row['title'] as String,
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              row['created_at'] as int,
            ),
            updatedAt: DateTime.fromMillisecondsSinceEpoch(
              row['updated_at'] as int,
            ),
            messages: [],
            thinkingMode: (row['thinking_mode'] as int? ?? 0) == 1,
            promptPresetEnabled:
                (row['prompt_preset_enabled'] as int? ?? 0) == 1,
            promptPresetId: row['prompt_preset_id'] as String? ?? '',
            isPinned: (row['is_pinned'] as int? ?? 0) == 1,
            platformId: row['platform_id'] as String? ?? '',
            model: row['model'] as String? ?? '',
          ),
        )
        .toList();
  }

  /*
   * 按时间倒序分页读取会话消息（命中 idx_messages_conversation_timestamp 复合索引），
   * 仅加载当前页消息对应的附件，并以正序（旧 -> 新）返回。
   */
  Map<String, Object?>? _getConversationPage({
    required String id,
    required int limit,
    int? beforeTimestampMs,
    String? beforeMessageId,
  }) {
    final db = _openDb;
    final conversationResult = db.select('''
      SELECT id, title, created_at, updated_at,
             thinking_mode, prompt_preset_enabled, prompt_preset_id, is_pinned,
             platform_id, model
      FROM conversations
      WHERE id = ?
    ''', [id]);
    if (conversationResult.isEmpty) return null;
    final row = conversationResult.first;

    final totalCount =
        db.select(
              'SELECT COUNT(*) as count FROM messages WHERE conversation_id = ?',
              [id],
            ).first['count']
            as int;

    final safeLimit = limit.clamp(1, 500);
    final fetchLimit = safeLimit + 1;
    final ResultSet rawRows;
    if (beforeTimestampMs == null) {
      rawRows = db.select('''
        SELECT id, content, reasoning_content, reasoning_duration_ms, is_user,
               timestamp, status, variants, active_variant_index, tool_calls,
               token_usage
        FROM messages
        WHERE conversation_id = ?
        ORDER BY timestamp DESC, id DESC
        LIMIT ?
      ''', [id, fetchLimit]);
    } else {
      final cursorId = beforeMessageId ?? '';
      rawRows = db.select('''
        SELECT id, content, reasoning_content, reasoning_duration_ms, is_user,
               timestamp, status, variants, active_variant_index, tool_calls,
               token_usage
        FROM messages
        WHERE conversation_id = ?
          AND (timestamp < ? OR (timestamp = ? AND id < ?))
        ORDER BY timestamp DESC, id DESC
        LIMIT ?
      ''', [id, beforeTimestampMs, beforeTimestampMs, cursorId, fetchLimit]);
    }

    final hasMoreOlder = rawRows.length > safeLimit;
    final pageRows = (hasMoreOlder
            ? rawRows.take(safeLimit).toList(growable: false)
            : rawRows.toList(growable: false))
        .reversed
        .toList(growable: false);

    final attachmentsByMessage = <String, List<Attachment>>{};
    if (pageRows.isNotEmpty) {
      final messageIds = pageRows
          .map((r) => r['id'] as String)
          .toList(growable: false);
      final placeholders = List.filled(messageIds.length, '?').join(', ');
      final attachmentRows = db.select('''
        SELECT id, message_id, file_name, file_path, url, type,
               file_size, mime_type, created_at
        FROM attachments
        WHERE message_id IN ($placeholders)
      ''', messageIds);
      for (final attRow in attachmentRows) {
        final messageId = attRow['message_id'] as String? ?? '';
        attachmentsByMessage
            .putIfAbsent(messageId, () => <Attachment>[])
            .add(_attachmentFromRow(attRow));
      }
    }

    final messages = <Message>[];
    for (final msgRow in pageRows) {
      final messageId = msgRow['id'] as String;
      final attachments = attachmentsByMessage[messageId] ?? const [];
      final variants = _decodeVariants(msgRow['variants'] as String?);
      final rawVariantIndex = msgRow['active_variant_index'] as int? ?? 0;
      final activeVariantIndex = variants.isEmpty
          ? 0
          : rawVariantIndex.clamp(0, variants.length - 1);
      final toolCalls = _decodeToolCalls(msgRow['tool_calls'] as String?);
      final tokenUsage = _decodeTokenUsage(msgRow['token_usage'] as String?);
      final rawTimestamp = msgRow['timestamp'];
      final rawReasoningDuration = msgRow['reasoning_duration_ms'];

      messages.add(
        Message(
          id: messageId,
          content: msgRow['content'] as String? ?? '',
          reasoningContent: msgRow['reasoning_content'] as String?,
          reasoningDurationMs:
              rawReasoningDuration is int && rawReasoningDuration >= 0
              ? rawReasoningDuration
              : null,
          tokenUsage: tokenUsage,
          isUser: (msgRow['is_user'] as int? ?? 0) == 1,
          timestamp: rawTimestamp is int
              ? DateTime.fromMillisecondsSinceEpoch(rawTimestamp)
              : DateTime.now(),
          status: _messageStatusFromIndex(msgRow['status']),
          attachments: attachments,
          variants: variants,
          activeVariantIndex: activeVariantIndex,
          toolCalls: toolCalls,
        ),
      );
    }

    final conversation = Conversation(
      id: row['id'] as String,
      title: row['title'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
      messages: messages,
      thinkingMode: (row['thinking_mode'] as int? ?? 0) == 1,
      promptPresetEnabled: (row['prompt_preset_enabled'] as int? ?? 0) == 1,
      promptPresetId: row['prompt_preset_id'] as String? ?? '',
      isPinned: (row['is_pinned'] as int? ?? 0) == 1,
      platformId: row['platform_id'] as String? ?? '',
      model: row['model'] as String? ?? '',
    );

    return <String, Object?>{
      'conversation': conversation,
      'totalMessageCount': totalCount,
      'hasMoreOlder': hasMoreOlder,
    };
  }

  Conversation? _getConversationById(String id) {
    final db = _openDb;
    final conversationResult = db.select('''
      SELECT id, title, created_at, updated_at,
             thinking_mode, prompt_preset_enabled, prompt_preset_id, is_pinned,
             platform_id, model
      FROM conversations
      WHERE id = ?
    ''', [id]);

    if (conversationResult.isEmpty) return null;
    final row = conversationResult.first;

    final messagesResult = db.select('''
      SELECT id, content, reasoning_content, reasoning_duration_ms, is_user,
             timestamp, status, variants, active_variant_index, tool_calls,
             token_usage
      FROM messages
      WHERE conversation_id = ?
      ORDER BY timestamp ASC, id ASC
    ''', [id]);

    final attachmentsByMessage = <String, List<Attachment>>{};
    final attachmentRows = db.select('''
      SELECT a.id, a.message_id, a.file_name, a.file_path, a.url, a.type,
             a.file_size, a.mime_type, a.created_at
      FROM attachments a
      INNER JOIN messages m ON m.id = a.message_id
      WHERE m.conversation_id = ?
    ''', [id]);
    for (final attRow in attachmentRows) {
      final messageId = attRow['message_id'] as String? ?? '';
      attachmentsByMessage
          .putIfAbsent(messageId, () => <Attachment>[])
          .add(_attachmentFromRow(attRow));
    }

    final messages = <Message>[];
    for (final msgRow in messagesResult) {
      final messageId = msgRow['id'] as String;
      final attachments = attachmentsByMessage[messageId] ?? const [];
      final variants = _decodeVariants(msgRow['variants'] as String?);
      final rawVariantIndex = msgRow['active_variant_index'] as int? ?? 0;
      final activeVariantIndex = variants.isEmpty
          ? 0
          : rawVariantIndex.clamp(0, variants.length - 1);
      final toolCalls = _decodeToolCalls(msgRow['tool_calls'] as String?);
      final tokenUsage = _decodeTokenUsage(msgRow['token_usage'] as String?);
      final rawTimestamp = msgRow['timestamp'];
      final rawReasoningDuration = msgRow['reasoning_duration_ms'];

      messages.add(
        Message(
          id: messageId,
          content: msgRow['content'] as String? ?? '',
          reasoningContent: msgRow['reasoning_content'] as String?,
          reasoningDurationMs:
              rawReasoningDuration is int && rawReasoningDuration >= 0
              ? rawReasoningDuration
              : null,
          tokenUsage: tokenUsage,
          isUser: (msgRow['is_user'] as int? ?? 0) == 1,
          timestamp: rawTimestamp is int
              ? DateTime.fromMillisecondsSinceEpoch(rawTimestamp)
              : DateTime.now(),
          status: _messageStatusFromIndex(msgRow['status']),
          attachments: attachments,
          variants: variants,
          activeVariantIndex: activeVariantIndex,
          toolCalls: toolCalls,
        ),
      );
    }

    return Conversation(
      id: row['id'] as String,
      title: row['title'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
      messages: messages,
      thinkingMode: (row['thinking_mode'] as int? ?? 0) == 1,
      promptPresetEnabled: (row['prompt_preset_enabled'] as int? ?? 0) == 1,
      promptPresetId: row['prompt_preset_id'] as String? ?? '',
      isPinned: (row['is_pinned'] as int? ?? 0) == 1,
      platformId: row['platform_id'] as String? ?? '',
      model: row['model'] as String? ?? '',
    );
  }

  Conversation _createConversation({
    required String id,
    required String title,
    required int createdAtMs,
    required int updatedAtMs,
    required bool thinkingMode,
    required bool promptPresetEnabled,
    required String promptPresetId,
    required bool isPinned,
    required String platformId,
    required String model,
  }) {
    _openDb.execute('''
      INSERT INTO conversations (
        id, title, created_at, updated_at,
        thinking_mode, prompt_preset_enabled, prompt_preset_id, is_pinned,
        platform_id, model
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''', [
      id,
      title,
      createdAtMs,
      updatedAtMs,
      thinkingMode ? 1 : 0,
      promptPresetEnabled ? 1 : 0,
      promptPresetId,
      isPinned ? 1 : 0,
      platformId,
      model,
    ]);
    _clearDeletedTombstone(_openDb, id);

    return Conversation(
      id: id,
      title: title,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMs),
      messages: [],
      thinkingMode: thinkingMode,
      promptPresetEnabled: promptPresetEnabled,
      promptPresetId: promptPresetId,
      isPinned: isPinned,
      platformId: platformId,
      model: model,
    );
  }

  void _importConversation(Conversation conversation) {
    final db = _openDb;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      db.execute('''
        INSERT INTO conversations (
          id, title, created_at, updated_at,
          thinking_mode, prompt_preset_enabled, prompt_preset_id, is_pinned,
          platform_id, model
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''', [
        conversation.id,
        conversation.title,
        conversation.createdAt.millisecondsSinceEpoch,
        conversation.updatedAt.millisecondsSinceEpoch,
        conversation.thinkingMode ? 1 : 0,
        conversation.promptPresetEnabled ? 1 : 0,
        conversation.promptPresetId,
        conversation.isPinned ? 1 : 0,
        conversation.platformId,
        conversation.model,
      ]);
      _clearDeletedTombstone(db, conversation.id);

      final msgStmt = db.prepare('''
        INSERT INTO messages (
          id, conversation_id, content, reasoning_content, reasoning_duration_ms,
          is_user, timestamp, status, variants, active_variant_index, tool_calls,
          token_usage
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''');
      final attStmt = db.prepare('''
        INSERT INTO attachments (
          id, message_id, file_name, file_path, url, type, file_size, mime_type, created_at
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''');
      try {
        for (final message in conversation.messages) {
          _executeInsertMessage(msgStmt, conversation.id, message);
          for (final attachment in message.attachments) {
            _executeInsertAttachment(attStmt, message.id, attachment);
          }
        }
      } finally {
        attStmt.close();
        msgStmt.close();
      }
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  void _updateConversation(Conversation conversation) {
    final db = _openDb;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      // 必须先显式删除旧消息以触发 messages_fts_ad，避免 ON DELETE CASCADE 绕过 FTS5 触发器导致索引损坏。
      db.execute('DELETE FROM messages WHERE conversation_id = ?', [
        conversation.id,
      ]);

      db.execute('''
        INSERT INTO conversations (
          id, title, created_at, updated_at,
          thinking_mode, prompt_preset_enabled, prompt_preset_id, is_pinned,
          platform_id, model
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(id) DO UPDATE SET
          title = excluded.title,
          created_at = excluded.created_at,
          updated_at = excluded.updated_at,
          thinking_mode = excluded.thinking_mode,
          prompt_preset_enabled = excluded.prompt_preset_enabled,
          prompt_preset_id = excluded.prompt_preset_id,
          is_pinned = excluded.is_pinned,
          platform_id = excluded.platform_id,
          model = excluded.model
      ''', [
        conversation.id,
        conversation.title,
        conversation.createdAt.millisecondsSinceEpoch,
        conversation.updatedAt.millisecondsSinceEpoch,
        conversation.thinkingMode ? 1 : 0,
        conversation.promptPresetEnabled ? 1 : 0,
        conversation.promptPresetId,
        conversation.isPinned ? 1 : 0,
        conversation.platformId,
        conversation.model,
      ]);
      _clearDeletedTombstone(db, conversation.id);

      final msgStmt = db.prepare('''
        INSERT OR REPLACE INTO messages (
          id, conversation_id, content, reasoning_content, reasoning_duration_ms,
          is_user, timestamp, status, variants, active_variant_index, tool_calls,
          token_usage
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''');
      final delAttStmt = db.prepare(
        'DELETE FROM attachments WHERE message_id = ?',
      );
      final attStmt = db.prepare('''
        INSERT OR REPLACE INTO attachments (
          id, message_id, file_name, file_path, url, type, file_size, mime_type, created_at
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''');
      try {
        for (final message in conversation.messages) {
          _executeInsertMessage(msgStmt, conversation.id, message);
          delAttStmt.execute([message.id]);
          for (final attachment in message.attachments) {
            _executeInsertAttachment(attStmt, message.id, attachment);
          }
        }
      } finally {
        attStmt.close();
        delAttStmt.close();
        msgStmt.close();
      }

      _clearDeletedTombstone(db, conversation.id);
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  void _appendMessage(String conversationId, Message message) {
    final db = _openDb;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      _insertMessageRow(db, conversationId, message);
      for (final attachment in message.attachments) {
        _insertAttachmentRow(db, message.id, attachment);
      }
      final now = DateTime.now();
      final touchedAt = message.timestamp.isAfter(now)
          ? message.timestamp
          : now;
      _touchConversation(db, conversationId, touchedAt);
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  void _updateMessageStreamingText({
    required String id,
    required String content,
    required String? reasoningContent,
    required int? reasoningDurationMs,
    required int statusIndex,
    required String? tokenUsageJson,
    required int timestampMs,
  }) {
    final db = _openDb;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      final existing = db.select(
        'SELECT conversation_id FROM messages WHERE id = ?',
        [id],
      );
      if (existing.isEmpty) {
        throw StateError('Message not found: $id');
      }
      final conversationId = existing.first['conversation_id'] as String;

      db.execute('''
        UPDATE messages
        SET content = ?, reasoning_content = ?, reasoning_duration_ms = ?,
            status = ?, token_usage = ?
        WHERE id = ?
      ''', [
        content,
        reasoningContent,
        reasoningDurationMs,
        statusIndex,
        tokenUsageJson,
        id,
      ]);

      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final touchedMs = timestampMs > nowMs ? timestampMs : nowMs;
      db.execute('UPDATE conversations SET updated_at = ? WHERE id = ?', [
        touchedMs,
        conversationId,
      ]);
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  void _updateMessageFull(Message message) {
    final db = _openDb;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      final existing = db.select(
        'SELECT conversation_id FROM messages WHERE id = ?',
        [message.id],
      );
      if (existing.isEmpty) {
        throw StateError('Message not found: ${message.id}');
      }
      final conversationId = existing.first['conversation_id'] as String;

      db.execute('''
        UPDATE messages
        SET content = ?, reasoning_content = ?, reasoning_duration_ms = ?,
            is_user = ?, timestamp = ?, status = ?, variants = ?,
            active_variant_index = ?, tool_calls = ?, token_usage = ?
        WHERE id = ?
      ''', [
        message.content,
        message.reasoningContent,
        message.reasoningDurationMs,
        message.isUser ? 1 : 0,
        message.timestamp.millisecondsSinceEpoch,
        message.status.index,
        message.variants.isEmpty
            ? null
            : jsonEncode(message.variants.map((v) => v.toJson()).toList()),
        message.activeVariantIndex,
        message.toolCalls.isEmpty
            ? null
            : jsonEncode(
                message.toolCalls.map((call) => call.toJson()).toList(),
              ),
        message.tokenUsage == null || !message.tokenUsage!.hasData
            ? null
            : jsonEncode(message.tokenUsage!.toJson()),
        message.id,
      ]);

      db.execute('DELETE FROM attachments WHERE message_id = ?', [message.id]);
      for (final attachment in message.attachments) {
        _insertAttachmentRow(db, message.id, attachment);
      }

      final now = DateTime.now();
      final touchedAt = message.timestamp.isAfter(now)
          ? message.timestamp
          : now;
      _touchConversation(db, conversationId, touchedAt);
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  void _rebuildFtsIndexes([Database? targetDb]) {
    final db = targetDb ?? _openDb;
    try {
      final existingTables = db
          .select(
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN ('conversations_fts', 'messages_fts')",
          )
          .map((row) => row['name'] as String)
          .toSet();
      if (!existingTables.contains('conversations_fts') &&
          !existingTables.contains('messages_fts')) {
        return;
      }
      db.execute('BEGIN IMMEDIATE TRANSACTION');
      try {
        if (existingTables.contains('conversations_fts')) {
          db.execute(
            "INSERT INTO conversations_fts(conversations_fts) VALUES('rebuild')",
          );
        }
        if (existingTables.contains('messages_fts')) {
          db.execute(
            "INSERT INTO messages_fts(messages_fts) VALUES('rebuild')",
          );
        }
        db.execute('COMMIT');
      } catch (_) {
        _tryRollback(db);
        rethrow;
      }
    } catch (_) {
      // 若底层 SQLite 不支持 FTS5，跳过重建并维持 LIKE 回退检索。
    }
  }

  void _dropFtsTriggers(Database db) {
    for (final name in kLumenFlowFts5Triggers.keys) {
      try {
        db.execute('DROP TRIGGER IF EXISTS $name');
      } catch (_) {
        // 忽略单个触发器清理失败。
      }
    }
    _fts5Enabled = false;
  }

  void _executeDeleteConversationTx(Database db, String conversationId) {
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      db.execute(
        'DELETE FROM conversation_memory WHERE conversation_id = ?',
        [conversationId],
      );
      db.execute(
        'DELETE FROM conversation_memory_notes WHERE conversation_id = ?',
        [conversationId],
      );
      // 显式删除消息确保所有平台下 FTS5 AFTER DELETE 触发器都能可靠触发。
      db.execute('DELETE FROM messages WHERE conversation_id = ?', [
        conversationId,
      ]);
      db.execute('DELETE FROM conversations WHERE id = ?', [conversationId]);
      _recordDeletedTombstone(
        db,
        conversationId,
        DateTime.now().millisecondsSinceEpoch,
      );
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  void _deleteConversation(String conversationId) {
    final db = _openDb;
    try {
      _executeDeleteConversationTx(db, conversationId);
    } on SqliteException catch (error) {
      final msg = error.message.toLowerCase();
      if (msg.contains('unsafe use of virtual table')) {
        // 旧版系统 SQLite 在 trusted_schema = OFF 下禁止触发器写 FTS5 虚表：降级移除触发器后重试删除。
        _dropFtsTriggers(db);
        _executeDeleteConversationTx(db, conversationId);
        return;
      }
      if (msg.contains('malformed') ||
          msg.contains('corrupt') ||
          msg.contains('vtab') ||
          msg.contains('fts')) {
        // 跨设备恢复或历史库 FTS5 索引漂移时自动重建 FTS5 索引并重试删除。
        _rebuildFtsIndexes(db);
        _executeDeleteConversationTx(db, conversationId);
        return;
      }
      rethrow;
    }
  }

  static const String _deletedTombstonesKey = 'deleted_conversation_tombstones';
  static const int _maxDeletedTombstones = 500;
  static const int _tombstoneTtlMs = 30 * 24 * 60 * 60 * 1000;

  Map<String, int> _readDeletedTombstones(Database db) {
    final rows = db.select(
      'SELECT value FROM settings WHERE key = ?',
      [_deletedTombstonesKey],
    );
    if (rows.isEmpty) return <String, int>{};
    final raw = rows.first['value'] as String?;
    if (raw == null || raw.isEmpty) return <String, int>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, int>{};
      final cutoff = DateTime.now().millisecondsSinceEpoch - _tombstoneTtlMs;
      final result = <String, int>{};
      for (final entry in decoded.entries) {
        final key = entry.key?.toString() ?? '';
        final value = entry.value;
        if (key.isEmpty || value is! num) continue;
        final ts = value.toInt();
        if (ts >= cutoff) {
          result[key] = ts;
        }
      }
      return result;
    } catch (_) {
      return <String, int>{};
    }
  }

  void _writeDeletedTombstones(Database db, Map<String, int> tombstones) {
    var trimmed = tombstones;
    if (trimmed.length > _maxDeletedTombstones) {
      final entries = trimmed.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      trimmed = Map<String, int>.fromEntries(
        entries.take(_maxDeletedTombstones),
      );
    }
    db.execute(
      'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
      [_deletedTombstonesKey, jsonEncode(trimmed)],
    );
  }

  void _recordDeletedTombstone(
    Database db,
    String conversationId,
    int deletedAtMs,
  ) {
    if (conversationId.isEmpty) return;
    final tombstones = _readDeletedTombstones(db);
    final existing = tombstones[conversationId];
    if (existing != null && existing >= deletedAtMs) return;
    tombstones[conversationId] = deletedAtMs;
    _writeDeletedTombstones(db, tombstones);
  }

  void _clearDeletedTombstone(Database db, String conversationId) {
    if (conversationId.isEmpty) return;
    final tombstones = _readDeletedTombstones(db);
    if (tombstones.remove(conversationId) != null) {
      _writeDeletedTombstones(db, tombstones);
    }
  }

  ConversationMemory? _getConversationMemory(String conversationId) {
    final result = _openDb.select(
      'SELECT * FROM conversation_memory WHERE conversation_id = ?',
      [conversationId],
    );
    if (result.isEmpty) return null;

    final row = result.first;
    return ConversationMemory(
      summary: row['summary'] as String? ?? '',
      emotionalState: row['emotional_state'] as String? ?? '',
      facts: _decodeFacts(row['facts'] as String?),
      rejected: _decodeRejected(row['rejected'] as String?),
      roleplay: _decodeRoleplay(row['roleplay_state'] as String?),
      coveredUntilMessageId: row['covered_until_message_id'] as String?,
      fingerprint: row['fingerprint'] as String?,
      updatedAt: row['updated_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
    );
  }

  void _saveConversationMemory(
    String conversationId,
    ConversationMemory memory,
  ) {
    final db = _openDb;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      final existing = db.select(
        'SELECT 1 FROM conversations WHERE id = ?',
        [conversationId],
      );
      if (existing.isEmpty) {
        db.execute('COMMIT');
        return;
      }

      db.execute(
        '''
        INSERT OR REPLACE INTO conversation_memory (
          conversation_id, summary, emotional_state, facts, rejected,
          covered_until_message_id, fingerprint, updated_at, roleplay_state
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          conversationId,
          memory.summary,
          memory.emotionalState,
          jsonEncode(memory.facts.map((fact) => fact.toJson()).toList()),
          jsonEncode(
            memory.rejected.map((entry) => entry.toJson()).toList(),
          ),
          memory.coveredUntilMessageId,
          memory.fingerprint,
          (memory.updatedAt ?? DateTime.now()).millisecondsSinceEpoch,
          memory.roleplay == null
              ? null
              : jsonEncode(memory.roleplay!.toJson()),
        ],
      );
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  void _appendMemoryNote(MemoryNote note) {
    final db = _openDb;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      final existing = db.select(
        'SELECT 1 FROM conversations WHERE id = ?',
        [note.conversationId],
      );
      if (existing.isEmpty) {
        db.execute('COMMIT');
        return;
      }

      db.execute(
        '''
        INSERT OR REPLACE INTO conversation_memory_notes (
          id, conversation_id, kind, text, quote, reason,
          source_message_id, created_at, status
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          note.id,
          note.conversationId,
          note.kind.name,
          note.text,
          note.quote,
          note.reason,
          note.sourceMessageId,
          note.createdAt.millisecondsSinceEpoch,
          note.status.name,
        ],
      );
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  List<MemoryNote> _getMemoryNotes(
    String conversationId, {
    required bool onlyPending,
  }) {
    final statusFilter = onlyPending ? "AND status = 'pending'" : '';
    final rows = _openDb.select(
      '''
      SELECT id, conversation_id, kind, text, quote, reason,
             source_message_id, created_at, status
      FROM conversation_memory_notes
      WHERE conversation_id = ? $statusFilter
      ORDER BY created_at ASC
      ''',
      [conversationId],
    );

    return rows
        .map(
          (row) => MemoryNote(
            id: row['id'] as String,
            conversationId: row['conversation_id'] as String,
            kind: parseMemoryNoteKind(row['kind']) ?? MemoryNoteKind.fact,
            text: row['text'] as String,
            quote: row['quote'] as String?,
            reason: row['reason'] as String?,
            sourceMessageId: row['source_message_id'] as String?,
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              row['created_at'] as int,
            ),
            status: parseMemoryNoteStatus(row['status']),
          ),
        )
        .toList();
  }

  void _markMemoryNotesProcessed(String conversationId, List<String> ids) {
    if (ids.isEmpty) return;
    final db = _openDb;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      const chunkSize = 500;
      for (var i = 0; i < ids.length; i += chunkSize) {
        final end = (i + chunkSize < ids.length) ? i + chunkSize : ids.length;
        final batch = ids.sublist(i, end);
        final placeholders = List.filled(batch.length, '?').join(', ');
        db.execute(
          'UPDATE conversation_memory_notes SET status = ? '
          'WHERE conversation_id = ? AND id IN ($placeholders)',
          [MemoryNoteStatus.processed.name, conversationId, ...batch],
        );
      }
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  String? _getCurrentConversationId() {
    final result = _openDb.select(
      'SELECT value FROM settings WHERE key = ?',
      ['current_conversation_id'],
    );
    if (result.isEmpty) return null;
    final value = result.first['value'] as String?;
    return (value == null || value.isEmpty) ? null : value;
  }

  bool _isAttachmentPathReferenced(String filePath) {
    final rows = _openDb.select(
      'SELECT file_path FROM attachments WHERE file_path IS NOT NULL',
    );
    for (final row in rows) {
      final candidate = row['file_path'] as String?;
      if (candidate != null &&
          candidate.isNotEmpty &&
          p.equals(candidate, filePath)) {
        return true;
      }
    }
    return false;
  }

  List<GlobalMemoryEntry> _getAllGlobalMemories() {
    final rows = _openDb.select('''
      SELECT id, category, content, source, source_conversation_id, created_at, updated_at
      FROM global_memories
      ORDER BY updated_at DESC, created_at DESC
    ''');
    return rows.map(_rowToGlobalMemory).toList(growable: false);
  }

  void _upsertGlobalMemory(GlobalMemoryEntry entry) {
    _openDb.execute(
      '''
      INSERT OR REPLACE INTO global_memories (
        id, category, content, source, source_conversation_id, created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        entry.id,
        entry.category.name,
        entry.content,
        entry.source.name,
        entry.sourceConversationId,
        entry.createdAt.millisecondsSinceEpoch,
        entry.updatedAt.millisecondsSinceEpoch,
      ],
    );
  }

  bool _deleteGlobalMemory(String id) {
    final db = _openDb;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      final before =
          db.select(
            'SELECT COUNT(*) as count FROM global_memories WHERE id = ?',
            [id],
          ).first['count'] as int;
      if (before == 0) {
        db.execute('COMMIT');
        return false;
      }
      db.execute('DELETE FROM global_memories WHERE id = ?', [id]);
      db.execute('COMMIT');
      return true;
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  void _replaceAllGlobalMemories(List<GlobalMemoryEntry> entries) {
    final db = _openDb;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      db.execute('DELETE FROM global_memories');
      final stmt = db.prepare('''
        INSERT INTO global_memories (
          id, category, content, source, source_conversation_id, created_at, updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?)
      ''');
      try {
        for (final entry in entries) {
          stmt.execute([
            entry.id,
            entry.category.name,
            entry.content,
            entry.source.name,
            entry.sourceConversationId,
            entry.createdAt.millisecondsSinceEpoch,
            entry.updatedAt.millisecondsSinceEpoch,
          ]);
        }
      } finally {
        stmt.close();
      }
      db.execute('COMMIT');
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  List<Map<String, Object?>> _queryOtherNormalConversationMessages({
    required String excludeConversationId,
    required List<String> terms,
    required int limit,
  }) {
    if (terms.isEmpty) return const [];
    final cleanTerms = terms
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .take(8)
        .toList(growable: false);
    if (cleanTerms.isEmpty) return const [];

    final likeClauses = List.filled(
      cleanTerms.length,
      "LOWER(m.content) LIKE ? ESCAPE '\\'",
    ).join(' OR ');

    final params = <Object?>[
      excludeConversationId,
      MessageStatus.error.index,
      for (final term in cleanTerms) '%${_escapeLike(term.toLowerCase())}%',
      limit,
    ];

    final rows = _openDb.select('''
      SELECT
        c.id AS conversation_id,
        c.title AS conversation_title,
        m.id AS message_id,
        m.content AS content,
        m.is_user AS is_user,
        m.timestamp AS timestamp
      FROM messages m
      INNER JOIN conversations c ON c.id = m.conversation_id
      WHERE c.prompt_preset_enabled = 0
        AND c.id != ?
        AND m.status != ?
        AND LENGTH(TRIM(m.content)) > 0
        AND ($likeClauses)
      ORDER BY m.timestamp DESC
      LIMIT ?
    ''', params);

    return rows
        .map(
          (row) => <String, Object?>{
            'conversationId': row['conversation_id'] as String,
            'conversationTitle': row['conversation_title'] as String,
            'messageId': row['message_id'] as String,
            'content': row['content'] as String,
            'isUser': (row['is_user'] as int) == 1,
            'timestamp': row['timestamp'] as int,
          },
        )
        .toList(growable: false);
  }

  List<Map<String, Object?>> _queryOtherNormalConversationMemories({
    required String excludeConversationId,
    required int limit,
  }) {
    final rows = _openDb.select('''
      SELECT
        c.id AS conversation_id,
        c.title AS conversation_title,
        cm.summary AS summary,
        cm.facts AS facts,
        COALESCE(cm.updated_at, c.updated_at) AS updated_at
      FROM conversation_memory cm
      INNER JOIN conversations c ON c.id = cm.conversation_id
      WHERE c.prompt_preset_enabled = 0
        AND c.id != ?
      ORDER BY updated_at DESC
      LIMIT ?
    ''', [excludeConversationId, limit]);

    return rows
        .map(
          (row) => <String, Object?>{
            'conversationId': row['conversation_id'] as String,
            'conversationTitle': row['conversation_title'] as String,
            'summary': row['summary'] as String? ?? '',
            'facts': row['facts'] as String? ?? '[]',
            'updatedAt': row['updated_at'] as int? ?? 0,
          },
        )
        .toList(growable: false);
  }

  TransferableTypedData _exportSnapshotBytes() {
    final db = _openDb;
    final tempDir = Directory.systemTemp.createTempSync('lf_db_snap_');
    final snapshotFile = File(p.join(tempDir.path, 'conversations.db'));
    try {
      db.execute('VACUUM INTO ?', [snapshotFile.path]);
      // VACUUM INTO 可能压缩无 INTEGER PRIMARY KEY 表的隐式 rowid；立即在快照库内重建 FTS5 保持对齐。
      Database? snapDb;
      try {
        snapDb = sqlite3.open(snapshotFile.path);
        snapDb.execute('PRAGMA journal_mode = DELETE');
        _rebuildFtsIndexes(snapDb);
      } catch (_) {
        // 忽略快照 FTS5 重建异常，恢复端还会再次执行 rebuildFtsIndexes。
      } finally {
        snapDb?.close();
      }
      final bytes = snapshotFile.readAsBytesSync();
      return TransferableTypedData.fromList(<Uint8List>[bytes]);
    } finally {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    }
  }

  int _remapAttachmentPaths(String targetAttachmentsDirPath) {
    final db = _openDb;
    final rows = db.select(
      "SELECT id, file_path FROM attachments WHERE file_path IS NOT NULL AND file_path != ''",
    );
    if (rows.isEmpty) return 0;

    var updated = 0;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      final stmt = db.prepare(
        'UPDATE attachments SET file_path = ? WHERE id = ?',
      );
      try {
        for (final row in rows) {
          final id = row['id'] as String;
          final rawPath = row['file_path'] as String;
          final baseName = _crossPlatformBasename(rawPath);
          final candidate =
              baseName.isEmpty ? '' : p.join(targetAttachmentsDirPath, baseName);
          final validCandidate = candidate.isNotEmpty &&
              PathUtils.isPathWithinDirectorySync(
                candidate,
                targetAttachmentsDirPath,
              ) &&
              File(candidate).existsSync();
          if (validCandidate) {
            if (candidate != rawPath) {
              stmt.execute([candidate, id]);
              updated++;
            }
          } else {
            stmt.execute([null, id]);
            updated++;
          }
        }
      } finally {
        stmt.close();
      }
      db.execute('COMMIT');
      return updated;
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  bool _isComputerUsePreviewPathReferenced(String filePath) {
    final rows = _openDb.select(
      "SELECT tool_calls, variants FROM messages "
      "WHERE (tool_calls IS NOT NULL AND instr(tool_calls, 'previewImagePath') > 0) "
      "OR (variants IS NOT NULL AND instr(variants, 'previewImagePath') > 0)",
    );
    for (final row in rows) {
      final rawCalls = row['tool_calls'] as String?;
      if (rawCalls != null && rawCalls.isNotEmpty) {
        for (final call in _decodeToolCalls(rawCalls)) {
          final candidate = call.previewImagePath;
          if (candidate != null &&
              candidate.isNotEmpty &&
              p.equals(candidate, filePath)) {
            return true;
          }
        }
      }
      final rawVariants = row['variants'] as String?;
      if (rawVariants != null && rawVariants.isNotEmpty) {
        for (final variant in _decodeVariants(rawVariants)) {
          for (final call in variant.toolCalls) {
            final candidate = call.previewImagePath;
            if (candidate != null &&
                candidate.isNotEmpty &&
                p.equals(candidate, filePath)) {
              return true;
            }
          }
        }
      }
    }
    return false;
  }

  ({List<MessageToolCall> calls, int updatedCount}) _remapToolCallPreviewPaths(
    List<MessageToolCall> calls,
    String targetPreviewsDirPath,
  ) {
    var updatedCount = 0;
    final nextCalls = <MessageToolCall>[];
    for (final call in calls) {
      final rawPath = call.previewImagePath;
      if (rawPath == null || rawPath.isEmpty) {
        nextCalls.add(call);
        continue;
      }
      final baseName = _crossPlatformBasename(rawPath);
      final candidate = baseName.isEmpty
          ? ''
          : p.join(targetPreviewsDirPath, baseName);
      final validCandidate =
          candidate.isNotEmpty &&
          PathUtils.isPathWithinDirectorySync(
            candidate,
            targetPreviewsDirPath,
          ) &&
          File(candidate).existsSync();
      if (validCandidate) {
        if (candidate != rawPath) {
          nextCalls.add(call.copyWith(previewImagePath: candidate));
          updatedCount++;
        } else {
          nextCalls.add(call);
        }
      } else {
        nextCalls.add(call.copyWith(clearPreviewPath: true));
        updatedCount++;
      }
    }
    return (calls: nextCalls, updatedCount: updatedCount);
  }

  int _remapComputerUsePreviewPaths(String targetPreviewsDirPath) {
    final db = _openDb;
    final rows = db.select(
      "SELECT id, tool_calls, variants FROM messages "
      "WHERE (tool_calls IS NOT NULL AND instr(tool_calls, 'previewImagePath') > 0) "
      "OR (variants IS NOT NULL AND instr(variants, 'previewImagePath') > 0)",
    );
    if (rows.isEmpty) return 0;

    var updated = 0;
    db.execute('BEGIN IMMEDIATE TRANSACTION');
    try {
      final stmt = db.prepare(
        'UPDATE messages SET tool_calls = ?, variants = ? WHERE id = ?',
      );
      try {
        for (final row in rows) {
          final id = row['id'] as String;
          final rawCalls = row['tool_calls'] as String?;
          final rawVariants = row['variants'] as String?;

          var rowChanged = false;
          var nextCallsJson = rawCalls;
          if (rawCalls != null && rawCalls.isNotEmpty) {
            final calls = _decodeToolCalls(rawCalls);
            if (calls.isNotEmpty) {
              final remapped = _remapToolCallPreviewPaths(
                calls,
                targetPreviewsDirPath,
              );
              if (remapped.updatedCount > 0) {
                nextCallsJson = jsonEncode(
                  remapped.calls.map((c) => c.toJson()).toList(),
                );
                rowChanged = true;
                updated += remapped.updatedCount;
              }
            }
          }

          var nextVariantsJson = rawVariants;
          if (rawVariants != null && rawVariants.isNotEmpty) {
            final variants = _decodeVariants(rawVariants);
            if (variants.isNotEmpty) {
              var variantsChanged = false;
              final nextVariants = <MessageVariant>[];
              for (final variant in variants) {
                if (variant.toolCalls.isEmpty) {
                  nextVariants.add(variant);
                  continue;
                }
                final remapped = _remapToolCallPreviewPaths(
                  variant.toolCalls,
                  targetPreviewsDirPath,
                );
                if (remapped.updatedCount > 0) {
                  nextVariants.add(
                    MessageVariant(
                      content: variant.content,
                      reasoningContent: variant.reasoningContent,
                      reasoningDurationMs: variant.reasoningDurationMs,
                      tokenUsage: variant.tokenUsage,
                      timestamp: variant.timestamp,
                      status: variant.status,
                      toolCalls: remapped.calls,
                    ),
                  );
                  variantsChanged = true;
                  updated += remapped.updatedCount;
                } else {
                  nextVariants.add(variant);
                }
              }
              if (variantsChanged) {
                nextVariantsJson = jsonEncode(
                  nextVariants.map((v) => v.toJson()).toList(),
                );
                rowChanged = true;
              }
            }
          }

          if (rowChanged) {
            stmt.execute([nextCallsJson, nextVariantsJson, id]);
          }
        }
      } finally {
        stmt.close();
      }
      db.execute('COMMIT');
      return updated;
    } catch (_) {
      _tryRollback(db);
      rethrow;
    }
  }

  void _insertMessageRow(
    Database db,
    String conversationId,
    Message message,
  ) {
    final stmt = db.prepare('''
      INSERT INTO messages (
        id, conversation_id, content, reasoning_content, reasoning_duration_ms,
        is_user, timestamp, status, variants, active_variant_index, tool_calls,
        token_usage
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''');
    try {
      _executeInsertMessage(stmt, conversationId, message);
    } finally {
      stmt.close();
    }
  }

  void _executeInsertMessage(
    PreparedStatement stmt,
    String conversationId,
    Message message,
  ) {
    stmt.execute([
      message.id,
      conversationId,
      message.content,
      message.reasoningContent,
      message.reasoningDurationMs,
      message.isUser ? 1 : 0,
      message.timestamp.millisecondsSinceEpoch,
      message.status.index,
      message.variants.isEmpty
          ? null
          : jsonEncode(message.variants.map((v) => v.toJson()).toList()),
      message.activeVariantIndex,
      message.toolCalls.isEmpty
          ? null
          : jsonEncode(message.toolCalls.map((call) => call.toJson()).toList()),
      message.tokenUsage == null || !message.tokenUsage!.hasData
          ? null
          : jsonEncode(message.tokenUsage!.toJson()),
    ]);
  }

  void _insertAttachmentRow(
    Database db,
    String messageId,
    Attachment attachment,
  ) {
    final stmt = db.prepare('''
      INSERT INTO attachments (
        id, message_id, file_name, file_path, url, type, file_size, mime_type, created_at
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''');
    try {
      _executeInsertAttachment(stmt, messageId, attachment);
    } finally {
      stmt.close();
    }
  }

  void _executeInsertAttachment(
    PreparedStatement stmt,
    String messageId,
    Attachment attachment,
  ) {
    stmt.execute([
      attachment.id,
      messageId,
      attachment.fileName,
      attachment.filePath,
      attachment.url,
      attachment.type.index,
      attachment.fileSize,
      attachment.mimeType,
      attachment.createdAt.millisecondsSinceEpoch,
    ]);
  }

  void _touchConversation(
    Database db,
    String conversationId,
    DateTime at,
  ) {
    db.execute('UPDATE conversations SET updated_at = ? WHERE id = ?', [
      at.millisecondsSinceEpoch,
      conversationId,
    ]);
  }

  static Attachment _attachmentFromRow(Row row) {
    final rawType = row['type'];
    final typeIndex = rawType is int ? rawType : int.tryParse('$rawType');
    final type =
        typeIndex != null &&
            typeIndex >= 0 &&
            typeIndex < AttachmentType.values.length
        ? AttachmentType.values[typeIndex]
        : AttachmentType.other;
    final rawCreatedAt = row['created_at'];
    return Attachment(
      id: row['id'] as String? ?? '',
      fileName: row['file_name'] as String? ?? '',
      filePath: row['file_path'] as String?,
      url: row['url'] as String?,
      type: type,
      fileSize: row['file_size'] as int?,
      mimeType: row['mime_type'] as String?,
      createdAt: rawCreatedAt is int
          ? DateTime.fromMillisecondsSinceEpoch(rawCreatedAt)
          : DateTime.now(),
    );
  }

  static MessageStatus _messageStatusFromIndex(Object? raw) {
    final index = raw is int ? raw : int.tryParse('$raw');
    if (index != null && index >= 0 && index < MessageStatus.values.length) {
      return MessageStatus.values[index];
    }
    return MessageStatus.sent;
  }

  static List<MessageVariant> _decodeVariants(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final result = <MessageVariant>[];
      for (final value in decoded) {
        if (value is! Map) continue;
        try {
          result.add(MessageVariant.fromJson(value.cast<String, dynamic>()));
        } catch (_) {}
      }
      return result;
    } catch (_) {
      return const [];
    }
  }

  static List<MessageToolCall> _decodeToolCalls(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final result = <MessageToolCall>[];
      for (final value in decoded) {
        if (value is! Map) continue;
        try {
          result.add(MessageToolCall.fromJson(value.cast<String, dynamic>()));
        } catch (_) {}
      }
      return result;
    } catch (_) {
      return const [];
    }
  }

  static TokenUsage? _decodeTokenUsage(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return TokenUsage.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  static RoleplayMemory? _decodeRoleplay(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final roleplay = RoleplayMemory.fromJson(
        decoded.cast<String, dynamic>(),
      );
      return roleplay.isEmpty ? null : roleplay;
    } catch (_) {
      return null;
    }
  }

  static List<MemoryFact> _decodeFacts(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<Object?, Object?>>()
          .map((value) => MemoryFact.fromJson(value.cast<String, dynamic>()))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static List<RejectedProposal> _decodeRejected(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<Object?, Object?>>()
          .map(
            (value) => RejectedProposal.fromJson(value.cast<String, dynamic>()),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static String _escapeLike(String input) {
    return input
        .replaceAll('\\', '\\\\')
        .replaceAll('%', '\\%')
        .replaceAll('_', '\\_');
  }

  static GlobalMemoryEntry _rowToGlobalMemory(Row row) {
    return GlobalMemoryEntry(
      id: row['id'] as String,
      category: parseGlobalMemoryCategory(row['category']),
      content: row['content'] as String,
      source: parseGlobalMemorySource(row['source']),
      sourceConversationId: row['source_conversation_id'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
    );
  }

  static String _crossPlatformBasename(String rawPath) {
    final normalized = rawPath.replaceAll('\\', '/').trim();
    if (normalized.isEmpty) return '';
    final segments = normalized.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return '';
    return segments.last;
  }
}
