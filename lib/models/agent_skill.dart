/// 用户导入的 AI 技能（兼容 Agent Skills / `SKILL.md` 规范）。
class AgentSkill {
  const AgentSkill({
    required this.id,
    required this.name,
    required this.description,
    this.enabled = true,
    required this.importedAt,
    this.resourcePaths = const [],
    this.metadata = const {},
  });

  /// 目录安全标识符（仅含 `[a-z0-9_-]`），对应 `skills/<id>/`。
  final String id;

  /// 技能展示与调用名称（来自 `SKILL.md` 的 frontmatter `name`）。
  final String name;

  /// 技能简述，用于在系统提示词中向 AI 展示触发场景（渐进式披露）。
  final String description;

  /// 是否对 AI 启用。
  final bool enabled;

  /// 导入或最近更新时间（UTC）。
  final DateTime importedAt;

  /// 除 `SKILL.md` 外附带的可读参考文档相对路径（统一 `/` 分隔）。
  final List<String> resourcePaths;

  /// 可选附加元信息（如 `author`、`version`、`license`）。
  final Map<String, String> metadata;

  AgentSkill copyWith({
    String? id,
    String? name,
    String? description,
    bool? enabled,
    DateTime? importedAt,
    List<String>? resourcePaths,
    Map<String, String>? metadata,
  }) {
    return AgentSkill(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      enabled: enabled ?? this.enabled,
      importedAt: importedAt ?? this.importedAt,
      resourcePaths: resourcePaths ?? this.resourcePaths,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'enabled': enabled,
      'imported_at': importedAt.toUtc().toIso8601String(),
      'resource_paths': resourcePaths,
      if (metadata.isNotEmpty) 'metadata': metadata,
    };
  }

  factory AgentSkill.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String? ?? '').trim();
    final name = (json['name'] as String? ?? '').trim();
    final description = (json['description'] as String? ?? '').trim();
    if (id.isEmpty || name.isEmpty) {
      throw const FormatException('Invalid skill entry in index');
    }

    final enabled = json['enabled'] is bool ? json['enabled'] as bool : true;
    final importedAtRaw = json['imported_at'] as String?;
    final importedAt =
        (importedAtRaw != null ? DateTime.tryParse(importedAtRaw) : null)
            ?.toUtc() ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

    final rawResources = json['resource_paths'];
    final resourcePaths = <String>[];
    if (rawResources is List) {
      for (final item in rawResources) {
        if (item is String && item.trim().isNotEmpty) {
          resourcePaths.add(item.trim());
        }
      }
    }

    final rawMeta = json['metadata'];
    final metadata = <String, String>{};
    if (rawMeta is Map) {
      for (final entry in rawMeta.entries) {
        final key = entry.key.toString().trim();
        final value = entry.value?.toString().trim() ?? '';
        if (key.isNotEmpty && value.isNotEmpty) {
          metadata[key] = value;
        }
      }
    }

    return AgentSkill(
      id: id,
      name: name,
      description: description,
      enabled: enabled,
      importedAt: importedAt,
      resourcePaths: List<String>.unmodifiable(resourcePaths),
      metadata: Map<String, String>.unmodifiable(metadata),
    );
  }
}
