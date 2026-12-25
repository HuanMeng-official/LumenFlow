import 'dart:ui' show Color;

import 'mermaid_models.dart';

/// 解析 Mermaid 源码（当前支持 Flowchart / Graph 与 SequenceDiagram）。
///
/// 对于未闭合流式片段、语法错误或暂不支持的图表类型，返回 `null` 以便调用方平滑降级为代码视图。
class MermaidParser {
  MermaidParser._();

  static const int maxFlowNodes = 200;
  static const int maxFlowEdges = 400;
  static const int maxSeqParticipants = 40;
  static const int maxSeqItems = 300;

  static final RegExp _initDirectivePattern = RegExp(
    r'%%\{[\s\S]*?\}%%',
    multiLine: true,
  );
  static final RegExp _flowHeaderPattern = RegExp(
    r'^(?:flowchart|graph)(?:\s+(TD|TB|BT|LR|RL))?\s*;?\s*$',
    caseSensitive: false,
  );
  static final RegExp _seqHeaderPattern = RegExp(
    r'^sequenceDiagram\s*;?\s*$',
    caseSensitive: false,
  );

  /// 检测 Mermaid 源码的图表类型（即使仍在流式输出中也可提前识别标题徽章）。
  static MermaidDiagramKind? detectKind(String source) {
    final lines = _preprocessLines(source);
    if (lines.isEmpty) return null;
    final header = lines.first;
    if (_flowHeaderPattern.hasMatch(header)) {
      return MermaidDiagramKind.flowchart;
    }
    if (_seqHeaderPattern.hasMatch(header)) {
      return MermaidDiagramKind.sequence;
    }
    return null;
  }

  /// 解析 Mermaid 源码为强类型中间表示；不支持或无有效元素时返回 `null`。
  static MermaidDiagram? parse(String source) {
    final lines = _preprocessLines(source);
    if (lines.isEmpty) return null;

    final header = lines.first;
    final flowMatch = _flowHeaderPattern.firstMatch(header);
    if (flowMatch != null) {
      return _parseFlowchart(flowMatch.group(1), lines.sublist(1));
    }
    if (_seqHeaderPattern.hasMatch(header)) {
      return _parseSequence(lines.sublist(1));
    }
    return null;
  }

  static List<String> _preprocessLines(String source) {
    final withoutInit = source.replaceAll(_initDirectivePattern, '');
    final rawLines = withoutInit.replaceAll('\r\n', '\n').split('\n');
    final result = <String>[];

    for (final rawLine in rawLines) {
      final stripped = _stripLineComment(rawLine).trim();
      if (stripped.isEmpty) continue;
      result.add(stripped);
    }
    return result;
  }

  /// 剥离行内 `%%` 注释（保留双引号内部字面量）。
  static String _stripLineComment(String line) {
    var inDoubleQuote = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"' && (i == 0 || line[i - 1] != r'\')) {
        inDoubleQuote = !inDoubleQuote;
      } else if (!inDoubleQuote &&
          ch == '%' &&
          i + 1 < line.length &&
          line[i + 1] == '%') {
        return line.substring(0, i);
      }
    }
    return line;
  }

  /// 按分号拆分单行多语句（忽略引号与括号内部的分号）。
  static List<String> _splitStatements(String line) {
    final parts = <String>[];
    final buf = StringBuffer();
    var inQuote = false;
    var bracketDepth = 0;

    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"' && (i == 0 || line[i - 1] != r'\')) {
        inQuote = !inQuote;
        buf.write(ch);
      } else if (!inQuote && (ch == '[' || ch == '(' || ch == '{')) {
        bracketDepth++;
        buf.write(ch);
      } else if (!inQuote && (ch == ']' || ch == ')' || ch == '}')) {
        if (bracketDepth > 0) bracketDepth--;
        buf.write(ch);
      } else if (!inQuote && bracketDepth == 0 && ch == ';') {
        final stmt = buf.toString().trim();
        if (stmt.isNotEmpty) parts.add(stmt);
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    final tail = buf.toString().trim();
    if (tail.isNotEmpty) parts.add(tail);
    return parts;
  }

  static String _cleanLabel(String raw) {
    var text = raw.trim();
    if (text.length >= 2 &&
        ((text.startsWith('"') && text.endsWith('"')) ||
            (text.startsWith("'") && text.endsWith("'")) ||
            (text.startsWith('`') && text.endsWith('`')))) {
      text = text.substring(1, text.length - 1);
      if (text.length >= 2 && text.startsWith('`') && text.endsWith('`')) {
        text = text.substring(1, text.length - 1);
      }
    }
    // 支持 Mermaid 的 <br/> / <br> / \n 换行与常用实体
    text = text
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(r'\n', '\n')
        .replaceAll('#quot;', '"')
        .replaceAll('#39;', "'")
        .replaceAll('&quot;', '"')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&');
    return text.trim();
  }

  // Flowchart / Graph Parser
  static final RegExp _subgraphStartPattern = RegExp(
    r'^subgraph(?:\s+(.+))?$',
    caseSensitive: false,
  );
  static final RegExp _classDefPattern = RegExp(
    r'^classDef\s+([A-Za-z0-9_-]+)\s+(.+)$',
    caseSensitive: false,
  );
  static final RegExp _classAssignPattern = RegExp(
    r'^class\s+([A-Za-z0-9_,-]+)\s+([A-Za-z0-9_-]+)$',
    caseSensitive: false,
  );
  static final RegExp _stylePattern = RegExp(
    r'^style\s+([A-Za-z0-9_-]+)\s+(.+)$',
    caseSensitive: false,
  );
  static final RegExp _linkStylePattern = RegExp(
    r'^linkStyle\s+(default|\d+(?:\s*,\s*\d+)*)\s+(.+)$',
    caseSensitive: false,
  );
  static final RegExp _directionDirectivePattern = RegExp(
    r'^direction\s+(TD|TB|BT|LR|RL)$',
    caseSensitive: false,
  );
  static final RegExp _ignoredFlowDirectivePattern = RegExp(
    r'^(?:click|accTitle|accDescr)\b',
    caseSensitive: false,
  );

  static MermaidFlowchartDiagram? _parseFlowchart(
    String? rawDirection,
    List<String> lines,
  ) {
    final direction = _parseDirection(rawDirection);
    final nodes = <String, MermaidFlowNode>{};
    final edges = <MermaidFlowEdge>[];
    final classDefs = <String, MermaidStyleSpec>{};
    final nodeClasses = <String, List<String>>{};
    final explicitNodeStyles = <String, MermaidStyleSpec>{};
    MermaidStyleSpec? defaultLinkStyle;
    final explicitLinkStyles = <int, MermaidStyleSpec>{};

    final subgraphs = <_MutableSubgraph>[];
    final subgraphStack = <_MutableSubgraph>[];
    var autoSubgraphSeq = 0;

    void registerNode({
      required String id,
      String? label,
      MermaidNodeShape? shape,
      String? cssClass,
    }) {
      if (id.isEmpty) return;
      final activeSubgraphId = subgraphStack.isNotEmpty
          ? subgraphStack.last.id
          : null;
      final existing = nodes[id];
      if (existing == null) {
        if (nodes.length >= maxFlowNodes) return;
        nodes[id] = MermaidFlowNode(
          id: id,
          label: label ?? id,
          shape: shape ?? MermaidNodeShape.rectangle,
          subgraphId: activeSubgraphId,
        );
      } else {
        nodes[id] = existing.copyWith(
          label: label ?? existing.label,
          shape: shape ?? existing.shape,
          subgraphId: existing.subgraphId ?? activeSubgraphId,
        );
      }
      if (activeSubgraphId != null) {
        final sg = subgraphStack.last;
        if (!sg.nodeIds.contains(id)) {
          sg.nodeIds.add(id);
        }
      }
      if (cssClass != null && cssClass.isNotEmpty) {
        nodeClasses.putIfAbsent(id, () => <String>[]).add(cssClass);
      }
    }

    for (final line in lines) {
      for (final stmt in _splitStatements(line)) {
        if (stmt.isEmpty) continue;
        if (_ignoredFlowDirectivePattern.hasMatch(stmt)) continue;
        if (_directionDirectivePattern.hasMatch(stmt)) continue;

        // subgraph 结束
        if (stmt.toLowerCase() == 'end') {
          if (subgraphStack.isNotEmpty) {
            subgraphStack.removeLast();
          }
          continue;
        }

        // subgraph 开始
        final sgMatch = _subgraphStartPattern.firstMatch(stmt);
        if (sgMatch != null) {
          final rest = (sgMatch.group(1) ?? '').trim();
          final parsedSg = _parseSubgraphHeader(rest, ++autoSubgraphSeq);
          final sg = _MutableSubgraph(
            id: parsedSg.id,
            title: parsedSg.title,
            parentId: subgraphStack.isNotEmpty ? subgraphStack.last.id : null,
          );
          subgraphs.add(sg);
          subgraphStack.add(sg);
          continue;
        }

        // classDef
        final classDefMatch = _classDefPattern.firstMatch(stmt);
        if (classDefMatch != null) {
          final name = classDefMatch.group(1)!;
          final spec = _parseCssStyleSpec(classDefMatch.group(2)!);
          if (spec != null) {
            classDefs[name] = spec;
          }
          continue;
        }

        // class node1,node2 className
        final classAssignMatch = _classAssignPattern.firstMatch(stmt);
        if (classAssignMatch != null) {
          final ids = classAssignMatch.group(1)!.split(',');
          final className = classAssignMatch.group(2)!.trim();
          for (final rawId in ids) {
            final id = rawId.trim();
            if (id.isNotEmpty) {
              nodeClasses.putIfAbsent(id, () => <String>[]).add(className);
            }
          }
          continue;
        }

        // style nodeId fill:#...,stroke:#...
        final styleMatch = _stylePattern.firstMatch(stmt);
        if (styleMatch != null) {
          final id = styleMatch.group(1)!.trim();
          final spec = _parseCssStyleSpec(styleMatch.group(2)!);
          if (spec != null) {
            final existing = explicitNodeStyles[id];
            explicitNodeStyles[id] = existing == null
                ? spec
                : existing.merge(spec);
          }
          continue;
        }

        // linkStyle 0 / linkStyle 0,2 / linkStyle default stroke:#...,stroke-width:2px
        final linkStyleMatch = _linkStylePattern.firstMatch(stmt);
        if (linkStyleMatch != null) {
          final target = linkStyleMatch.group(1)!.trim().toLowerCase();
          final spec = _parseCssStyleSpec(linkStyleMatch.group(2)!);
          if (spec != null) {
            if (target == 'default') {
              defaultLinkStyle = defaultLinkStyle == null
                  ? spec
                  : defaultLinkStyle.merge(spec);
            } else {
              for (final rawIdx in target.split(',')) {
                final idx = int.tryParse(rawIdx.trim());
                if (idx != null && idx >= 0) {
                  final existing = explicitLinkStyles[idx];
                  explicitLinkStyles[idx] = existing == null
                      ? spec
                      : existing.merge(spec);
                }
              }
            }
          }
          continue;
        }

        // 解析节点与边链（支持 A --> B --> C、A & B -->|label| C & D、独立节点声明 A[Text]）
        final chain = _tokenizeFlowChain(stmt);
        if (chain == null) continue;

        final groupNodeIds = <List<String>>[];
        for (final groupText in chain.nodeGroups) {
          final parsedGroup = <String>[];
          for (final nodeToken in _splitAmpersandGroup(groupText)) {
            final parsedNode = _parseNodeToken(nodeToken);
            if (parsedNode == null) continue;
            registerNode(
              id: parsedNode.id,
              label: parsedNode.label,
              shape: parsedNode.shape,
              cssClass: parsedNode.cssClass,
            );
            parsedGroup.add(parsedNode.id);
          }
          groupNodeIds.add(parsedGroup);
        }

        for (var i = 0; i < chain.edges.length; i++) {
          if (edges.length >= maxFlowEdges) break;
          final fromGroup = groupNodeIds[i];
          final toGroup = groupNodeIds[i + 1];
          final edgeSpec = chain.edges[i];
          for (final fromId in fromGroup) {
            for (final toId in toGroup) {
              if (edges.length >= maxFlowEdges) break;
              edges.add(
                MermaidFlowEdge(
                  from: fromId,
                  to: toId,
                  label: edgeSpec.label,
                  lineStyle: edgeSpec.lineStyle,
                  startArrow: edgeSpec.startArrow,
                  endArrow: edgeSpec.endArrow,
                ),
              );
            }
          }
        }
      }
    }

    if (nodes.isEmpty) return null;

    // 合并 classDef 与 style 到对应节点
    final finalNodes = <MermaidFlowNode>[];
    for (final node in nodes.values) {
      MermaidStyleSpec? merged;
      final classes = nodeClasses[node.id];
      if (classes != null) {
        for (final cls in classes) {
          final def = classDefs[cls];
          if (def != null) {
            merged = merged == null ? def : merged.merge(def);
          }
        }
      }
      final explicit = explicitNodeStyles[node.id];
      if (explicit != null) {
        merged = merged == null ? explicit : merged.merge(explicit);
      }
      finalNodes.add(merged != null ? node.copyWith(style: merged) : node);
    }

    final finalSubgraphs = subgraphs
        .where((sg) => sg.nodeIds.isNotEmpty)
        .map(
          (sg) => MermaidSubgraph(
            id: sg.id,
            title: sg.title,
            nodeIds: List<String>.unmodifiable(sg.nodeIds),
            parentId: sg.parentId,
          ),
        )
        .toList(growable: false);

    final finalEdges = <MermaidFlowEdge>[];
    for (var i = 0; i < edges.length; i++) {
      var merged = defaultLinkStyle;
      final explicit = explicitLinkStyles[i];
      if (explicit != null) {
        merged = merged == null ? explicit : merged.merge(explicit);
      }
      finalEdges.add(merged != null ? edges[i].copyWith(style: merged) : edges[i]);
    }

    return MermaidFlowchartDiagram(
      direction: direction,
      nodes: List<MermaidFlowNode>.unmodifiable(finalNodes),
      edges: List<MermaidFlowEdge>.unmodifiable(finalEdges),
      subgraphs: finalSubgraphs,
    );
  }

  static MermaidFlowDirection _parseDirection(String? raw) {
    switch ((raw ?? 'TD').toUpperCase()) {
      case 'LR':
        return MermaidFlowDirection.lr;
      case 'RL':
        return MermaidFlowDirection.rl;
      case 'BT':
        return MermaidFlowDirection.bt;
      case 'TB':
      case 'TD':
      default:
        return MermaidFlowDirection.td;
    }
  }

  static ({String id, String title}) _parseSubgraphHeader(
    String rest,
    int seq,
  ) {
    if (rest.isEmpty) {
      return (id: 'sg_$seq', title: '');
    }
    // subgraph id [Title]
    final bracketMatch = RegExp(
      r'^([A-Za-z0-9_-]+)\s*\[(.+)\]$',
    ).firstMatch(rest);
    if (bracketMatch != null) {
      return (
        id: bracketMatch.group(1)!,
        title: _cleanLabel(bracketMatch.group(2)!),
      );
    }
    final cleaned = _cleanLabel(rest);
    return (id: 'sg_$seq', title: cleaned);
  }

  /// 扫描一条语句中的节点组与边操作符序列（忽略引号、节点形状括号内的符号）。
  static ({List<String> nodeGroups, List<_ParsedEdgeOp> edges})?
  _tokenizeFlowChain(String stmt) {
    final nodeGroups = <String>[];
    final edges = <_ParsedEdgeOp>[];
    var segmentStart = 0;
    var i = 0;
    var inQuote = false;
    var squareDepth = 0;
    var roundDepth = 0;
    var curlyDepth = 0;

    while (i < stmt.length) {
      final ch = stmt[i];
      if (ch == '"' && (i == 0 || stmt[i - 1] != r'\')) {
        inQuote = !inQuote;
        i++;
        continue;
      }
      if (!inQuote) {
        if (ch == '[') {
          squareDepth++;
          i++;
          continue;
        }
        if (ch == ']' && squareDepth > 0) {
          squareDepth--;
          i++;
          continue;
        }
        if (ch == '(') {
          roundDepth++;
          i++;
          continue;
        }
        if (ch == ')' && roundDepth > 0) {
          roundDepth--;
          i++;
          continue;
        }
        if (ch == '{') {
          curlyDepth++;
          i++;
          continue;
        }
        if (ch == '}' && curlyDepth > 0) {
          curlyDepth--;
          i++;
          continue;
        }

        if (squareDepth == 0 && roundDepth == 0 && curlyDepth == 0) {
          // 仅在前面已有节点文本时尝试匹配边操作符
          final before = stmt.substring(segmentStart, i).trim();
          if (before.isNotEmpty) {
            final edgeMatch = _matchEdgeOperatorAt(stmt, i);
            if (edgeMatch != null) {
              nodeGroups.add(before);
              edges.add(edgeMatch.op);
              i = edgeMatch.nextIndex;
              segmentStart = i;
              continue;
            }
          }
        }
      }
      i++;
    }

    final tail = stmt.substring(segmentStart).trim();
    if (tail.isNotEmpty) {
      nodeGroups.add(tail);
    } else if (edges.isNotEmpty) {
      // 未闭合边（如流式输出刚输出到 `A -->`），忽略不完整边
      edges.removeLast();
    }

    if (nodeGroups.isEmpty) return null;
    if (nodeGroups.length != edges.length + 1) return null;
    return (nodeGroups: nodeGroups, edges: edges);
  }

  // 有序匹配各种 Mermaid 边语法（长的/带内联标签的优先）
  static final List<RegExp> _edgePatterns = <RegExp>[
    // 带内联文本的虚线边: -. label .-> / -. label .-
    RegExp(r'^-\.\s+([^.\n]+?)\s+\.->'),
    RegExp(r'^-\.\s+([^.\n]+?)\s+\.-'),
    // 带内联文本的粗边: == label ==> / == label ===
    RegExp(r'^==\s+([^=\n]+?)\s+==>'),
    RegExp(r'^==\s+([^=\n]+?)\s+==='),
    // 带内联文本的实线边: -- label --> / -- label ---
    RegExp(r'^--\s+([^\n]+?)\s+-->'),
    RegExp(r'^--\s+([^\n]+?)\s+---'),
    // 双向 / 特殊端点
    RegExp(r'^<-\.+->'),
    RegExp(r'^<==+>'),
    RegExp(r'^<--+>'),
    RegExp(r'^o--+o'),
    RegExp(r'^x--+x'),
    // 虚线箭头/线
    RegExp(r'^-\.+->'),
    RegExp(r'^-\.+-'),
    // 粗箭头/线
    RegExp(r'^==+>'),
    RegExp(r'^===+'),
    // 实线箭头/线（支持 --> / ---> / -> / --- / --o / --x）
    RegExp(r'^--+>'),
    RegExp(r'^->'),
    RegExp(r'^--+o'),
    RegExp(r'^--+x'),
    RegExp(r'^---+'),
  ];

  static final RegExp _pipeLabelPattern = RegExp(r'^\s*\|([^|\n]+)\|');

  static ({_ParsedEdgeOp op, int nextIndex})? _matchEdgeOperatorAt(
    String stmt,
    int index,
  ) {
    final first = stmt[index];
    if (first != '-' &&
        first != '=' &&
        first != '<' &&
        first != 'o' &&
        first != 'x') {
      return null;
    }
    // 避免把节点 ID 内部的连字符（如 `my-node`）误识别为 `->` 或 `---`：
    // 若紧邻左侧是字母数字且右侧紧贴字母数字（无空格且仅单 `-`），跳过。
    if (index > 0 && (first == 'o' || first == 'x')) {
      final prev = stmt.codeUnitAt(index - 1);
      final prevIsWord =
          (prev >= 0x30 && prev <= 0x39) ||
          (prev >= 0x41 && prev <= 0x5A) ||
          (prev >= 0x61 && prev <= 0x7A) ||
          prev == 0x5F;
      if (prevIsWord) return null;
    }

    final slice = stmt.substring(index);
    for (final pattern in _edgePatterns) {
      final match = pattern.firstMatch(slice);
      if (match == null) continue;
      final token = match.group(0)!;
      var nextIndex = index + match.end;
      String? label;
      if (match.groupCount >= 1 && match.group(1) != null) {
        label = _cleanLabel(match.group(1)!);
      }

      // 检查后续是否有 `|label|` 管道标签
      if (label == null) {
        final pipeMatch = _pipeLabelPattern.firstMatch(
          stmt.substring(nextIndex),
        );
        if (pipeMatch != null) {
          label = _cleanLabel(pipeMatch.group(1)!);
          nextIndex += pipeMatch.end;
        }
      }

      // 分类线型与端点箭头
      final MermaidEdgeLineStyle lineStyle;
      if (token.contains('.')) {
        lineStyle = MermaidEdgeLineStyle.dashed;
      } else if (token.startsWith('==') || token.startsWith('<==')) {
        lineStyle = MermaidEdgeLineStyle.thick;
      } else {
        lineStyle = MermaidEdgeLineStyle.solid;
      }

      MermaidArrowHead startArrow = MermaidArrowHead.none;
      if (token.startsWith('<')) {
        startArrow = MermaidArrowHead.arrow;
      } else if (token.startsWith('o')) {
        startArrow = MermaidArrowHead.circle;
      } else if (token.startsWith('x')) {
        startArrow = MermaidArrowHead.cross;
      }

      MermaidArrowHead endArrow = MermaidArrowHead.none;
      if (token.endsWith('>')) {
        endArrow = MermaidArrowHead.arrow;
      } else if (token.endsWith('o')) {
        endArrow = MermaidArrowHead.circle;
      } else if (token.endsWith('x')) {
        endArrow = MermaidArrowHead.cross;
      }

      return (
        op: _ParsedEdgeOp(
          label: (label == null || label.isEmpty) ? null : label,
          lineStyle: lineStyle,
          startArrow: startArrow,
          endArrow: endArrow,
        ),
        nextIndex: nextIndex,
      );
    }
    return null;
  }

  static List<String> _splitAmpersandGroup(String group) {
    final parts = <String>[];
    final buf = StringBuffer();
    var inQuote = false;
    var depth = 0;

    for (var i = 0; i < group.length; i++) {
      final ch = group[i];
      if (ch == '"' && (i == 0 || group[i - 1] != r'\')) {
        inQuote = !inQuote;
        buf.write(ch);
      } else if (!inQuote && (ch == '[' || ch == '(' || ch == '{')) {
        depth++;
        buf.write(ch);
      } else if (!inQuote && (ch == ']' || ch == ')' || ch == '}')) {
        if (depth > 0) depth--;
        buf.write(ch);
      } else if (!inQuote && depth == 0 && ch == '&') {
        final item = buf.toString().trim();
        if (item.isNotEmpty) parts.add(item);
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    final tail = buf.toString().trim();
    if (tail.isNotEmpty) parts.add(tail);
    return parts;
  }

  static ({
    String id,
    String? label,
    MermaidNodeShape? shape,
    String? cssClass,
  })?
  _parseNodeToken(String raw) {
    var token = raw.trim();
    if (token.isEmpty) return null;

    // 剥离尾部 :::className
    String? cssClass;
    final classIdx = token.lastIndexOf(':::');
    if (classIdx > 0) {
      final afterClass = token.substring(classIdx + 3).trim();
      if (RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(afterClass)) {
        cssClass = afterClass;
        token = token.substring(0, classIdx).trim();
      }
    }

    // 读取节点 ID（支持字母、数字、下划线、连字符、点及中文）
    final idMatch = RegExp(r'^([^\s\[\](){}>]+)').firstMatch(token);
    if (idMatch == null) return null;
    final id = idMatch.group(1)!;
    final rest = token.substring(idMatch.end).trim();
    if (rest.isEmpty) {
      return (id: id, label: null, shape: null, cssClass: cssClass);
    }

    final shapeAndLabel = _extractShapeAndLabel(rest);
    if (shapeAndLabel == null) {
      return (id: id, label: null, shape: null, cssClass: cssClass);
    }
    return (
      id: id,
      label: _cleanLabel(shapeAndLabel.label),
      shape: shapeAndLabel.shape,
      cssClass: cssClass,
    );
  }

  static ({MermaidNodeShape shape, String label})? _extractShapeAndLabel(
    String rest,
  ) {
    const pairs = <({String open, String close, MermaidNodeShape shape})>[
      (open: '(((', close: ')))', shape: MermaidNodeShape.doubleCircle),
      (open: '([', close: '])', shape: MermaidNodeShape.stadium),
      (open: '[[', close: ']]', shape: MermaidNodeShape.subroutine),
      (open: '[(', close: ')]', shape: MermaidNodeShape.cylinder),
      (open: '((', close: '))', shape: MermaidNodeShape.circle),
      (open: '{{', close: '}}', shape: MermaidNodeShape.hexagon),
      (open: '[/', close: '/]', shape: MermaidNodeShape.parallelogram),
      (open: r'[\', close: r'\]', shape: MermaidNodeShape.parallelogramAlt),
      (open: '>', close: ']', shape: MermaidNodeShape.asymmetric),
      (open: '[', close: ']', shape: MermaidNodeShape.rectangle),
      (open: '(', close: ')', shape: MermaidNodeShape.rounded),
      (open: '{', close: '}', shape: MermaidNodeShape.diamond),
    ];

    for (final p in pairs) {
      if (rest.startsWith(p.open) &&
          rest.endsWith(p.close) &&
          rest.length >= p.open.length + p.close.length) {
        final inner = rest.substring(
          p.open.length,
          rest.length - p.close.length,
        );
        return (shape: p.shape, label: inner);
      }
    }
    return null;
  }

  static MermaidStyleSpec? _parseCssStyleSpec(String raw) {
    Color? fill;
    Color? stroke;
    Color? textColor;
    double? strokeWidth;
    List<double>? strokeDashArray;

    for (final decl in raw.split(',')) {
      final colonIdx = decl.indexOf(':');
      if (colonIdx <= 0) continue;
      final key = decl.substring(0, colonIdx).trim().toLowerCase();
      final val = decl.substring(colonIdx + 1).trim();
      if (key == 'fill') {
        fill = _parseCssColor(val) ?? fill;
      } else if (key == 'stroke') {
        stroke = _parseCssColor(val) ?? stroke;
      } else if (key == 'color') {
        textColor = _parseCssColor(val) ?? textColor;
      } else if (key == 'stroke-width') {
        final parsed = double.tryParse(
          val.toLowerCase().replaceAll('px', '').trim(),
        );
        if (parsed != null && parsed > 0 && parsed.isFinite) {
          strokeWidth = parsed.clamp(0.5, 8.0);
        }
      } else if (key == 'stroke-dasharray') {
        final nums = val
            .split(RegExp(r'[\s]+'))
            .map((s) => double.tryParse(s.replaceAll('px', '').trim()))
            .whereType<double>()
            .where((n) => n > 0 && n.isFinite)
            .map((n) => n.clamp(1.0, 24.0))
            .toList(growable: false);
        if (nums.isNotEmpty) {
          strokeDashArray = nums;
        }
      }
    }
    if (fill == null &&
        stroke == null &&
        textColor == null &&
        strokeWidth == null &&
        strokeDashArray == null) {
      return null;
    }
    return MermaidStyleSpec(
      fill: fill,
      stroke: stroke,
      textColor: textColor,
      strokeWidth: strokeWidth,
      strokeDashArray: strokeDashArray,
    );
  }

  static Color? _parseCssColor(String raw) {
    final s = raw.trim().toLowerCase();
    if (s.startsWith('#')) {
      final hex = s.substring(1);
      if (hex.length == 3) {
        final expanded =
            '${hex[0]}${hex[0]}${hex[1]}${hex[1]}${hex[2]}${hex[2]}';
        final val = int.tryParse(expanded, radix: 16);
        return val == null ? null : Color(0xFF000000 | val);
      }
      if (hex.length == 6) {
        final val = int.tryParse(hex, radix: 16);
        return val == null ? null : Color(0xFF000000 | val);
      }
      if (hex.length == 8) {
        final rgb = int.tryParse(hex.substring(0, 6), radix: 16);
        final alpha = int.tryParse(hex.substring(6, 8), radix: 16);
        if (rgb == null || alpha == null) return null;
        return Color((alpha << 24) | rgb);
      }
    }

    final rgbMatch = RegExp(
      r'^rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)(?:\s*,\s*([0-9.]+))?\s*\)$',
    ).firstMatch(s);
    if (rgbMatch != null) {
      final r = int.tryParse(rgbMatch.group(1)!)?.clamp(0, 255);
      final g = int.tryParse(rgbMatch.group(2)!)?.clamp(0, 255);
      final b = int.tryParse(rgbMatch.group(3)!)?.clamp(0, 255);
      final aRaw = rgbMatch.group(4);
      final a = aRaw == null
          ? 255
          : ((double.tryParse(aRaw) ?? 1.0).clamp(0.0, 1.0) * 255).round();
      if (r != null && g != null && b != null) {
        return Color.fromARGB(a, r, g, b);
      }
    }

    const named = <String, int>{
      'white': 0xFFFFFFFF,
      'black': 0xFF000000,
      'red': 0xFFE53935,
      'green': 0xFF43A047,
      'blue': 0xFF1E88E5,
      'orange': 0xFFFB8C00,
      'yellow': 0xFFFDD835,
      'purple': 0xFF8E24AA,
      'teal': 0xFF00897B,
      'gray': 0xFF757575,
      'grey': 0xFF757575,
      'pink': 0xFFD81B60,
      'cyan': 0xFF00ACC1,
      'indigo': 0xFF3949AB,
    };
    final namedHex = named[s];
    return namedHex == null ? null : Color(namedHex);
  }

  // Sequence Diagram Parser
  static final RegExp _participantPattern = RegExp(
    r'^(participant|actor)\s+(.+?)(?:\s+as\s+(.+))?$',
    caseSensitive: false,
  );
  static final RegExp _activatePattern = RegExp(
    r'^(activate|deactivate)\s+(.+)$',
    caseSensitive: false,
  );
  static final RegExp _notePattern = RegExp(
    r'^Note\s+(left of|right of|over)\s+([^:]+):\s*(.*)$',
    caseSensitive: false,
  );
  static final RegExp _blockStartPattern = RegExp(
    r'^(loop|alt|opt|par|critical|break|rect)(?:\s+(.*))?$',
    caseSensitive: false,
  );
  static final RegExp _blockBranchPattern = RegExp(
    r'^(else|and|option)(?:\s+(.*))?$',
    caseSensitive: false,
  );
  static final RegExp _seqMessagePattern = RegExp(
    r'^(.+?)\s*(<<-->>|<<->>|-->>|->>|-->|->|--x|-x|--\)|-\))\s*([+-])?\s*([^:]+?)\s*:\s*(.*)$',
  );

  static MermaidSequenceDiagram? _parseSequence(List<String> lines) {
    final participantsById = <String, MermaidParticipant>{};
    var autonumber = false;
    var messageSeq = 0;
    var totalItems = 0;

    final rootItems = <MermaidSequenceItem>[];
    final blockStack = <_MutableSeqBlock>[];

    List<MermaidSequenceItem> currentTargetList() {
      if (blockStack.isEmpty) return rootItems;
      return blockStack.last.sections.last.items;
    }

    String ensureParticipant(String rawId) {
      final id = rawId.trim();
      if (id.isEmpty) return id;
      if (!participantsById.containsKey(id) &&
          participantsById.length < maxSeqParticipants) {
        participantsById[id] = MermaidParticipant(id: id, label: id);
      }
      return id;
    }

    for (final line in lines) {
      if (totalItems >= maxSeqItems) break;

      final lower = line.toLowerCase();
      if (lower == 'autonumber') {
        autonumber = true;
        continue;
      }
      if (lower.startsWith('title:') ||
          lower.startsWith('acctitle') ||
          lower.startsWith('accdescr') ||
          lower.startsWith('box ') ||
          lower.startsWith('link ') ||
          lower.startsWith('links ')) {
        continue;
      }

      // participant / actor
      final partMatch = _participantPattern.firstMatch(line);
      if (partMatch != null) {
        final isActor = partMatch.group(1)!.toLowerCase() == 'actor';
        final id = partMatch.group(2)!.trim();
        final alias = partMatch.group(3);
        if (id.isNotEmpty && participantsById.length < maxSeqParticipants) {
          participantsById[id] = MermaidParticipant(
            id: id,
            label: alias != null && alias.trim().isNotEmpty
                ? _cleanLabel(alias)
                : id,
            isActor: isActor,
          );
        }
        continue;
      }

      // activate / deactivate
      final actMatch = _activatePattern.firstMatch(line);
      if (actMatch != null) {
        final activate = actMatch.group(1)!.toLowerCase() == 'activate';
        final id = ensureParticipant(actMatch.group(2)!);
        if (id.isNotEmpty) {
          currentTargetList().add(
            MermaidSequenceActivation(participantId: id, activate: activate),
          );
          totalItems++;
        }
        continue;
      }

      // Note left of / right of / over
      final noteMatch = _notePattern.firstMatch(line);
      if (noteMatch != null) {
        final placementRaw = noteMatch.group(1)!.toLowerCase();
        final placement = switch (placementRaw) {
          'left of' => MermaidNotePlacement.leftOf,
          'right of' => MermaidNotePlacement.rightOf,
          _ => MermaidNotePlacement.over,
        };
        final targetIds = noteMatch
            .group(2)!
            .split(',')
            .map(ensureParticipant)
            .where((id) => id.isNotEmpty)
            .toList(growable: false);
        if (targetIds.isNotEmpty) {
          currentTargetList().add(
            MermaidSequenceNote(
              placement: placement,
              participantIds: targetIds,
              text: _cleanLabel(noteMatch.group(3)!),
            ),
          );
          totalItems++;
        }
        continue;
      }

      // Control block end
      if (lower == 'end') {
        if (blockStack.isNotEmpty) {
          final closed = blockStack.removeLast();
          final frozen = MermaidSequenceBlock(
            keyword: closed.keyword,
            tintColor: closed.tintColor,
            sections: closed.sections
                .map(
                  (s) => MermaidSequenceBlockSection(
                    label: s.label,
                    items: List<MermaidSequenceItem>.unmodifiable(s.items),
                  ),
                )
                .toList(growable: false),
          );
          currentTargetList().add(frozen);
          totalItems++;
        }
        continue;
      }

      // Control block branch (else / and / option)
      final branchMatch = _blockBranchPattern.firstMatch(line);
      if (branchMatch != null && blockStack.isNotEmpty) {
        final label = _cleanLabel(branchMatch.group(2) ?? '');
        blockStack.last.sections.add(_MutableSeqSection(label: label));
        continue;
      }

      // Control block start (loop / alt / opt / par / critical / break / rect)
      final blockMatch = _blockStartPattern.firstMatch(line);
      if (blockMatch != null) {
        final keyword = blockMatch.group(1)!.toLowerCase();
        final rawLabel = (blockMatch.group(2) ?? '').trim();
        Color? tintColor;
        var label = _cleanLabel(rawLabel);
        if (keyword == 'rect') {
          tintColor = _parseCssColor(rawLabel);
          label = tintColor != null ? '' : label;
        }
        blockStack.add(
          _MutableSeqBlock(
            keyword: keyword,
            tintColor: tintColor,
            sections: [_MutableSeqSection(label: label)],
          ),
        );
        continue;
      }

      // Sequence message: A->>B: Hello
      final msgMatch = _seqMessagePattern.firstMatch(line);
      if (msgMatch != null) {
        final fromId = ensureParticipant(msgMatch.group(1)!);
        final arrowToken = msgMatch.group(2)!;
        final modifier = msgMatch.group(3);
        final toId = ensureParticipant(msgMatch.group(4)!);
        final text = _cleanLabel(msgMatch.group(5)!);
        if (fromId.isEmpty || toId.isEmpty) continue;

        final parsedArrow = _parseSeqArrow(arrowToken);
        messageSeq++;
        currentTargetList().add(
          MermaidSequenceMessage(
            fromId: fromId,
            toId: toId,
            text: text,
            arrow: parsedArrow.kind,
            bidirectional: parsedArrow.bidirectional,
            activateTarget: modifier == '+',
            deactivateSource: modifier == '-',
            sequenceNumber: autonumber ? messageSeq : null,
          ),
        );
        totalItems++;
      }
    }

    // 宽容闭合流式或省略 end 的外层块
    while (blockStack.isNotEmpty) {
      final closed = blockStack.removeLast();
      final frozen = MermaidSequenceBlock(
        keyword: closed.keyword,
        tintColor: closed.tintColor,
        sections: closed.sections
            .map(
              (s) => MermaidSequenceBlockSection(
                label: s.label,
                items: List<MermaidSequenceItem>.unmodifiable(s.items),
              ),
            )
            .toList(growable: false),
      );
      currentTargetList().add(frozen);
    }

    if (participantsById.isEmpty || rootItems.isEmpty) {
      return null;
    }

    return MermaidSequenceDiagram(
      participants: List<MermaidParticipant>.unmodifiable(
        participantsById.values,
      ),
      items: List<MermaidSequenceItem>.unmodifiable(rootItems),
      autonumber: autonumber,
    );
  }

  static ({MermaidSeqArrowKind kind, bool bidirectional}) _parseSeqArrow(
    String token,
  ) {
    switch (token) {
      case '<<->>':
        return (kind: MermaidSeqArrowKind.solidArrow, bidirectional: true);
      case '<<-->>':
        return (kind: MermaidSeqArrowKind.dashedArrow, bidirectional: true);
      case '->>':
        return (kind: MermaidSeqArrowKind.solidArrow, bidirectional: false);
      case '-->>':
        return (kind: MermaidSeqArrowKind.dashedArrow, bidirectional: false);
      case '->':
        return (kind: MermaidSeqArrowKind.solidLine, bidirectional: false);
      case '-->':
        return (kind: MermaidSeqArrowKind.dashedLine, bidirectional: false);
      case '-x':
        return (kind: MermaidSeqArrowKind.solidCross, bidirectional: false);
      case '--x':
        return (kind: MermaidSeqArrowKind.dashedCross, bidirectional: false);
      case '-)':
        return (kind: MermaidSeqArrowKind.solidOpen, bidirectional: false);
      case '--)':
        return (kind: MermaidSeqArrowKind.dashedOpen, bidirectional: false);
      default:
        return (kind: MermaidSeqArrowKind.solidArrow, bidirectional: false);
    }
  }
}

class _MutableSubgraph {
  _MutableSubgraph({
    required this.id,
    required this.title,
    this.parentId,
  });

  final String id;
  final String title;
  final String? parentId;
  final List<String> nodeIds = <String>[];
}

class _ParsedEdgeOp {
  const _ParsedEdgeOp({
    required this.label,
    required this.lineStyle,
    required this.startArrow,
    required this.endArrow,
  });

  final String? label;
  final MermaidEdgeLineStyle lineStyle;
  final MermaidArrowHead startArrow;
  final MermaidArrowHead endArrow;
}

class _MutableSeqSection {
  _MutableSeqSection({required this.label});

  final String label;
  final List<MermaidSequenceItem> items = <MermaidSequenceItem>[];
}

class _MutableSeqBlock {
  _MutableSeqBlock({
    required this.keyword,
    required this.sections,
    this.tintColor,
  });

  final String keyword;
  final Color? tintColor;
  final List<_MutableSeqSection> sections;
}
