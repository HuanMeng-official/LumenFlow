import 'dart:convert';
import 'dart:typed_data';

import 'package:xml/xml.dart';

import 'character_growth.dart';
import 'world_info.dart';

/// 角色卡结构化字段（与 LumenFlow `character.xml` 规范完全对齐）。
class CharacterStudioFields {
  const CharacterStudioFields({
    this.roleName = '',
    this.roleNameEn = '',
    this.identity = '',
    this.philosophy = '',
    this.appearance = '',
    this.personality = '',
    this.addressing = '',
    this.linguistic = '',
    this.behavior = '',
    this.interaction = '',
    this.internalMonologue = '',
    this.emotionalDepth = '',
    this.knowledgeFilter = '',
    this.negativeConstraints = '',
    this.example = '',
  });

  final String roleName;
  final String roleNameEn;
  final String identity;
  final String philosophy;
  final String appearance;
  final String personality;
  final String addressing;
  final String linguistic;
  final String behavior;
  final String interaction;
  final String internalMonologue;
  final String emotionalDepth;
  final String knowledgeFilter;
  final String negativeConstraints;
  final String example;

  bool get isEmpty =>
      roleName.trim().isEmpty &&
      roleNameEn.trim().isEmpty &&
      identity.trim().isEmpty &&
      philosophy.trim().isEmpty &&
      appearance.trim().isEmpty &&
      personality.trim().isEmpty &&
      addressing.trim().isEmpty &&
      linguistic.trim().isEmpty &&
      behavior.trim().isEmpty &&
      interaction.trim().isEmpty &&
      internalMonologue.trim().isEmpty &&
      emotionalDepth.trim().isEmpty &&
      knowledgeFilter.trim().isEmpty &&
      negativeConstraints.trim().isEmpty &&
      example.trim().isEmpty;

  CharacterStudioFields copyWith({
    String? roleName,
    String? roleNameEn,
    String? identity,
    String? philosophy,
    String? appearance,
    String? personality,
    String? addressing,
    String? linguistic,
    String? behavior,
    String? interaction,
    String? internalMonologue,
    String? emotionalDepth,
    String? knowledgeFilter,
    String? negativeConstraints,
    String? example,
  }) {
    return CharacterStudioFields(
      roleName: roleName ?? this.roleName,
      roleNameEn: roleNameEn ?? this.roleNameEn,
      identity: identity ?? this.identity,
      philosophy: philosophy ?? this.philosophy,
      appearance: appearance ?? this.appearance,
      personality: personality ?? this.personality,
      addressing: addressing ?? this.addressing,
      linguistic: linguistic ?? this.linguistic,
      behavior: behavior ?? this.behavior,
      interaction: interaction ?? this.interaction,
      internalMonologue: internalMonologue ?? this.internalMonologue,
      emotionalDepth: emotionalDepth ?? this.emotionalDepth,
      knowledgeFilter: knowledgeFilter ?? this.knowledgeFilter,
      negativeConstraints: negativeConstraints ?? this.negativeConstraints,
      example: example ?? this.example,
    );
  }

  /// 生成 `<system_instruction>` XML 字符串。
  String buildXmlString() {
    final name = roleName.trim().isEmpty ? 'Unknown' : roleName.trim();
    final en = roleNameEn.trim();
    final fullRoleName = en.isEmpty ? name : '$name（$en）';

    final buffer = StringBuffer()
      ..writeln('<system_instruction>')
      ..writeln('   <meta>')
      ..writeln(_metaField('role_name', fullRoleName))
      ..writeln(_metaField('identity', identity))
      ..writeln(_metaField('core_philosophy', philosophy))
      ..writeln('   </meta>')
      ..writeln()
      ..writeln('   <appearance_traits>')
      ..writeln(_indentedBlock(appearance))
      ..writeln('   </appearance_traits>')
      ..writeln()
      ..writeln('   <personality_logic>')
      ..writeln(_indentedBlock(personality))
      ..writeln('   </personality_logic>')
      ..writeln()
      ..writeln('   <addressing_protocol>')
      ..writeln(_indentedBlock(addressing))
      ..writeln('   </addressing_protocol>')
      ..writeln()
      ..writeln('   <linguistic_style>')
      ..writeln(_indentedBlock(linguistic))
      ..writeln('   </linguistic_style>')
      ..writeln()
      ..writeln('   <behavior_narrative_rules>')
      ..writeln(_indentedBlock(behavior))
      ..writeln('   </behavior_narrative_rules>')
      ..writeln()
      ..writeln('   <interaction_strategy>')
      ..writeln(_indentedBlock(interaction))
      ..writeln('   </interaction_strategy>');

    if (internalMonologue.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('   <internal_monologue>')
        ..writeln(_indentedBlock(internalMonologue))
        ..writeln('   </internal_monologue>');
    }
    if (emotionalDepth.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('   <emotional_depth>')
        ..writeln(_indentedBlock(emotionalDepth))
        ..writeln('   </emotional_depth>');
    }
    if (knowledgeFilter.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('   <knowledge_filter>')
        ..writeln(_indentedBlock(knowledgeFilter))
        ..writeln('   </knowledge_filter>');
    }
    if (negativeConstraints.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('   <negative_constraints>')
        ..writeln(_indentedBlock(negativeConstraints))
        ..writeln('   </negative_constraints>');
    }

    buffer
      ..writeln()
      ..writeln('   <example_dialogue>')
      ..writeln(_indentedBlock(example))
      ..writeln('   </example_dialogue>')
      ..write('</system_instruction>');

    return buffer.toString();
  }

  static const Set<String> _knownRootTags = {
    'meta',
    'appearance_traits',
    'personality_logic',
    'addressing_protocol',
    'linguistic_style',
    'behavior_narrative_rules',
    'interaction_strategy',
    'internal_monologue',
    'emotional_depth',
    'knowledge_filter',
    'negative_constraints',
    'example_dialogue',
  };

  static const Set<String> _knownMetaTags = {
    'role_name',
    'identity',
    'core_philosophy',
  };

  /// 判断文本是否为有效的 `<system_instruction>` XML（允许 BOM、XML 声明与注释）。
  static bool isValidSystemInstructionXml(String raw) {
    var text = raw.trim();
    if (text.startsWith('\uFEFF')) {
      text = text.substring(1).trim();
    }
    if (text.isEmpty) return false;
    try {
      final doc = XmlDocument.parse(text);
      return doc.rootElement.name.local == 'system_instruction';
    } catch (_) {
      return false;
    }
  }

  /// 尝试从 `<system_instruction>` XML 解析回结构化字段；非标准格式或含自定义/嵌套标签返回 null。
  static CharacterStudioFields? tryParseXml(String xml) {
    var trimmed = xml.trim();
    if (trimmed.startsWith('\uFEFF')) {
      trimmed = trimmed.substring(1).trim();
    }
    if (trimmed.isEmpty) return null;
    try {
      final doc = XmlDocument.parse(trimmed);
      final root = doc.rootElement;
      if (root.name.local != 'system_instruction') return null;
      if (root.attributes.isNotEmpty) return null;

      final seenRootTags = <String>{};
      for (final child in root.childElements) {
        final name = child.name.local;
        if (!_knownRootTags.contains(name) || !seenRootTags.add(name)) {
          return null;
        }
        if (child.attributes.isNotEmpty) return null;
        if (name == 'meta') {
          final seenMetaTags = <String>{};
          for (final metaChild in child.childElements) {
            final metaName = metaChild.name.local;
            if (!_knownMetaTags.contains(metaName) ||
                !seenMetaTags.add(metaName)) {
              return null;
            }
            if (metaChild.attributes.isNotEmpty ||
                metaChild.childElements.isNotEmpty) {
              return null;
            }
          }
        } else if (child.childElements.isNotEmpty) {
          return null;
        }
      }

      String readTag(XmlElement parent, String tagName) {
        final el = parent.findElements(tagName).firstOrNull;
        if (el == null) return '';
        return _dedentBlock(el.innerText);
      }

      final meta = root.findElements('meta').firstOrNull;
      var rawRoleName = meta == null ? '' : readTag(meta, 'role_name');
      var roleNameEn = '';
      final enMatch = RegExp(r'^(.+?)[（(]([^()（）]+)[）)]$').firstMatch(
        rawRoleName.trim(),
      );
      if (enMatch != null) {
        rawRoleName = enMatch.group(1)!.trim();
        roleNameEn = enMatch.group(2)!.trim();
      }

      return CharacterStudioFields(
        roleName: rawRoleName,
        roleNameEn: roleNameEn,
        identity: meta == null ? '' : readTag(meta, 'identity'),
        philosophy: meta == null ? '' : readTag(meta, 'core_philosophy'),
        appearance: readTag(root, 'appearance_traits'),
        personality: readTag(root, 'personality_logic'),
        addressing: readTag(root, 'addressing_protocol'),
        linguistic: readTag(root, 'linguistic_style'),
        behavior: readTag(root, 'behavior_narrative_rules'),
        interaction: readTag(root, 'interaction_strategy'),
        internalMonologue: readTag(root, 'internal_monologue'),
        emotionalDepth: readTag(root, 'emotional_depth'),
        knowledgeFilter: readTag(root, 'knowledge_filter'),
        negativeConstraints: readTag(root, 'negative_constraints'),
        example: readTag(root, 'example_dialogue'),
      );
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toJson() => {
    'role_name': roleName,
    'role_name_en': roleNameEn,
    'identity': identity,
    'philosophy': philosophy,
    'appearance': appearance,
    'personality': personality,
    'addressing': addressing,
    'linguistic': linguistic,
    'behavior': behavior,
    'interaction': interaction,
    'internal_monologue': internalMonologue,
    'emotional_depth': emotionalDepth,
    'knowledge_filter': knowledgeFilter,
    'negative_constraints': negativeConstraints,
    'example': example,
  };

  factory CharacterStudioFields.fromJson(Map<String, dynamic> json) {
    String str(String key) => (json[key] as String?) ?? '';
    return CharacterStudioFields(
      roleName: str('role_name'),
      roleNameEn: str('role_name_en'),
      identity: str('identity'),
      philosophy: str('philosophy'),
      appearance: str('appearance'),
      personality: str('personality'),
      addressing: str('addressing'),
      linguistic: str('linguistic'),
      behavior: str('behavior'),
      interaction: str('interaction'),
      internalMonologue: str('internal_monologue'),
      emotionalDepth: str('emotional_depth'),
      knowledgeFilter: str('knowledge_filter'),
      negativeConstraints: str('negative_constraints'),
      example: str('example'),
    );
  }

  static String _escapeXmlText(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
  }

  static String _metaField(String tag, String value) {
    final text = value.trim();
    if (text.isEmpty) return '      <$tag></$tag>';
    if (!text.contains('\n')) {
      return '      <$tag>${_escapeXmlText(text)}</$tag>';
    }
    return '      <$tag>\n${_indentedBlock(text, spaces: 9)}\n      </$tag>';
  }

  static String _indentedBlock(String text, {int spaces = 6}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return '';
    final indent = ' ' * spaces;
    return trimmed
        .split('\n')
        .map(
          (line) => line.trim().isEmpty
              ? ''
              : '$indent${_escapeXmlText(line.trimRight())}',
        )
        .join('\n');
  }

  static String _dedentBlock(String text) {
    final lines = text.replaceAll('\r\n', '\n').split('\n');
    while (lines.isNotEmpty && lines.first.trim().isEmpty) {
      lines.removeAt(0);
    }
    while (lines.isNotEmpty && lines.last.trim().isEmpty) {
      lines.removeLast();
    }
    if (lines.isEmpty) return '';
    int? minIndent;
    for (final line in lines) {
      if (line.trim().isEmpty) continue;
      final leading = line.length - line.trimLeft().length;
      if (minIndent == null || leading < minIndent) {
        minIndent = leading;
      }
    }
    final strip = minIndent ?? 0;
    return lines
        .map((line) {
          if (line.trim().isEmpty) return '';
          return line.length >= strip ? line.substring(strip) : line.trimLeft();
        })
        .join('\n');
  }
}

/// 角色卡工作室的本地草稿数据。
class CharacterStudioDraft {
  const CharacterStudioDraft({
    required this.id,
    required this.updatedAt,
    this.customTitle = '',
    this.existingPresetId,
    this.rawMode = false,
    this.rawContent = '',
    this.fields = const CharacterStudioFields(),
    this.name = '',
    this.description = '',
    this.author = '',
    this.version = 'v1.0',
    this.icon = 'person.fill',
    this.language = 'zh',
    this.tags = const [],
    this.worldInfoEnabled = false,
    this.worldInfo,
    this.growthEnabled = false,
    this.growthConfig,
    this.avatarBytes,
    this.illustrationBytes,
    this.stageAvatarBytes = const {},
    this.stageIllustrationBytes = const {},
    this.clearedStageAvatars = const {},
    this.clearedStageIllustrations = const {},
  });

  final String id;
  final DateTime updatedAt;
  final String customTitle;
  final String? existingPresetId;
  final bool rawMode;
  final String rawContent;
  final CharacterStudioFields fields;
  final String name;
  final String description;
  final String author;
  final String version;
  final String icon;
  final String? language;
  final List<String> tags;
  final bool worldInfoEnabled;
  final WorldInfo? worldInfo;
  final bool growthEnabled;
  final CharacterGrowthConfig? growthConfig;
  final Uint8List? avatarBytes;
  final Uint8List? illustrationBytes;
  final Map<String, Uint8List> stageAvatarBytes;
  final Map<String, Uint8List> stageIllustrationBytes;
  final Set<String> clearedStageAvatars;
  final Set<String> clearedStageIllustrations;

  String get effectiveContent {
    if (rawMode) return rawContent;
    return fields.buildXmlString();
  }

  bool get isXmlContent =>
      CharacterStudioFields.isValidSystemInstructionXml(effectiveContent);

  String get displayTitle {
    if (customTitle.trim().isNotEmpty) return customTitle.trim();
    if (name.trim().isNotEmpty) return name.trim();
    if (fields.roleName.trim().isNotEmpty) return fields.roleName.trim();
    return id;
  }

  CharacterStudioDraft copyWith({
    String? id,
    DateTime? updatedAt,
    String? customTitle,
    String? existingPresetId,
    bool clearExistingPresetId = false,
    bool? rawMode,
    String? rawContent,
    CharacterStudioFields? fields,
    String? name,
    String? description,
    String? author,
    String? version,
    String? icon,
    String? language,
    List<String>? tags,
    bool? worldInfoEnabled,
    WorldInfo? worldInfo,
    bool? growthEnabled,
    CharacterGrowthConfig? growthConfig,
    Uint8List? avatarBytes,
    Uint8List? illustrationBytes,
    Map<String, Uint8List>? stageAvatarBytes,
    Map<String, Uint8List>? stageIllustrationBytes,
    Set<String>? clearedStageAvatars,
    Set<String>? clearedStageIllustrations,
  }) {
    return CharacterStudioDraft(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      customTitle: customTitle ?? this.customTitle,
      existingPresetId: clearExistingPresetId
          ? null
          : (existingPresetId ?? this.existingPresetId),
      rawMode: rawMode ?? this.rawMode,
      rawContent: rawContent ?? this.rawContent,
      fields: fields ?? this.fields,
      name: name ?? this.name,
      description: description ?? this.description,
      author: author ?? this.author,
      version: version ?? this.version,
      icon: icon ?? this.icon,
      language: language ?? this.language,
      tags: tags ?? this.tags,
      worldInfoEnabled: worldInfoEnabled ?? this.worldInfoEnabled,
      worldInfo: worldInfo ?? this.worldInfo,
      growthEnabled: growthEnabled ?? this.growthEnabled,
      growthConfig: growthConfig ?? this.growthConfig,
      avatarBytes: avatarBytes ?? this.avatarBytes,
      illustrationBytes: illustrationBytes ?? this.illustrationBytes,
      stageAvatarBytes: stageAvatarBytes ?? this.stageAvatarBytes,
      stageIllustrationBytes:
          stageIllustrationBytes ?? this.stageIllustrationBytes,
      clearedStageAvatars: clearedStageAvatars ?? this.clearedStageAvatars,
      clearedStageIllustrations:
          clearedStageIllustrations ?? this.clearedStageIllustrations,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'updated_at': updatedAt.toIso8601String(),
    if (customTitle.isNotEmpty) 'custom_title': customTitle,
    if (existingPresetId != null) 'existing_preset_id': existingPresetId,
    'raw_mode': rawMode,
    'raw_content': rawContent,
    'fields': fields.toJson(),
    'name': name,
    'description': description,
    'author': author,
    'version': version,
    'icon': icon,
    if (language != null) 'language': language,
    'tags': tags,
    'world_info_enabled': worldInfoEnabled,
    if (worldInfo != null) 'world_info': worldInfo!.toJson(),
    'growth_enabled': growthEnabled,
    if (growthConfig != null) 'growth_config': growthConfig!.toJson(),
    if (clearedStageAvatars.isNotEmpty)
      'cleared_stage_avatars': clearedStageAvatars.toList(),
    if (clearedStageIllustrations.isNotEmpty)
      'cleared_stage_illustrations': clearedStageIllustrations.toList(),
  };

  factory CharacterStudioDraft.fromJson(
    Map<String, dynamic> json, {
    Uint8List? avatarBytes,
    Uint8List? illustrationBytes,
    Map<String, Uint8List> stageAvatarBytes = const {},
    Map<String, Uint8List> stageIllustrationBytes = const {},
  }) {
    WorldInfo? worldInfo;
    final rawWi = json['world_info'];
    if (rawWi is Map) {
      try {
        worldInfo = WorldInfo.fromJson(rawWi.cast<String, dynamic>());
      } catch (_) {}
    }

    CharacterGrowthConfig? growthConfig;
    final rawGrowth = json['growth_config'];
    if (rawGrowth is Map) {
      try {
        growthConfig = CharacterGrowthConfig.fromJson(
          rawGrowth.cast<String, dynamic>(),
        );
      } catch (_) {}
    }

    return CharacterStudioDraft(
      id: (json['id'] as String?) ?? 'draft',
      updatedAt:
          DateTime.tryParse((json['updated_at'] as String?) ?? '') ??
          DateTime.now(),
      customTitle: (json['custom_title'] as String?) ?? '',
      existingPresetId: json['existing_preset_id'] as String?,
      rawMode: (json['raw_mode'] as bool?) ?? false,
      rawContent: (json['raw_content'] as String?) ?? '',
      fields: json['fields'] is Map
          ? CharacterStudioFields.fromJson(
              (json['fields'] as Map).cast<String, dynamic>(),
            )
          : const CharacterStudioFields(),
      name: (json['name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      author: (json['author'] as String?) ?? '',
      version: (json['version'] as String?) ?? 'v1.0',
      icon: (json['icon'] as String?) ?? 'person.fill',
      language: json['language'] as String?,
      tags: ((json['tags'] as List?) ?? const [])
          .whereType<String>()
          .toList(growable: false),
      worldInfoEnabled: (json['world_info_enabled'] as bool?) ?? false,
      worldInfo: worldInfo,
      growthEnabled: (json['growth_enabled'] as bool?) ?? false,
      growthConfig: growthConfig,
      avatarBytes: avatarBytes,
      illustrationBytes: illustrationBytes,
      stageAvatarBytes: stageAvatarBytes,
      stageIllustrationBytes: stageIllustrationBytes,
      clearedStageAvatars: ((json['cleared_stage_avatars'] as List?) ?? const [])
          .whereType<String>()
          .toSet(),
      clearedStageIllustrations:
          ((json['cleared_stage_illustrations'] as List?) ?? const [])
              .whereType<String>()
              .toSet(),
    );
  }

  static String encodePrettyJson(Map<String, dynamic> map) =>
      const JsonEncoder.withIndent('  ').convert(map);

  /// 解析多行指标门槛（如 `intimacy >= 40`、`trust < 30`）。
  /// 若提供 [validMetricIds]，同时拒绝未定义的指标 ID。
  static ({List<GrowthMetricCondition> conditions, List<String> errors})
  parseConditionLines(String text, {Set<String>? validMetricIds}) {
    final conditions = <GrowthMetricCondition>[];
    final errors = <String>[];
    final regex = RegExp(r'^([a-z][a-z0-9_]{0,31})\s*(>=|<=|>|<)\s*(-?\d+)$');
    for (final rawLine in text.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      final match = regex.firstMatch(line);
      if (match == null) {
        errors.add(line);
        continue;
      }
      final metric = match.group(1)!;
      if (validMetricIds != null && !validMetricIds.contains(metric)) {
        errors.add(line);
        continue;
      }
      final opStr = match.group(2)!;
      final val = int.tryParse(match.group(3)!);
      if (val == null) {
        errors.add(line);
        continue;
      }
      final op = switch (opStr) {
        '>=' => GrowthMetricOperator.gte,
        '<=' => GrowthMetricOperator.lte,
        '>' => GrowthMetricOperator.gt,
        _ => GrowthMetricOperator.lt,
      };
      conditions.add(
        GrowthMetricCondition(metric: metric, operator: op, value: val),
      );
    }
    return (conditions: conditions, errors: errors);
  }

  /// 将指标门槛列表格式化为多行文本。
  static String formatConditionLines(List<GrowthMetricCondition> conditions) {
    return conditions
        .map((c) {
          final op = switch (c.operator) {
            GrowthMetricOperator.gte => '>=',
            GrowthMetricOperator.lte => '<=',
            GrowthMetricOperator.gt => '>',
            GrowthMetricOperator.lt => '<',
          };
          return '${c.metric} $op ${c.value}';
        })
        .join('\n');
  }
}
