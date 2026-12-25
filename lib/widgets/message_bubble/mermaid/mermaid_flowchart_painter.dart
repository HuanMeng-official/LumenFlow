import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../utils/mermaid/mermaid_models.dart';
import 'mermaid_theme.dart';

enum _PortSide { left, right, top, bottom }

/// 预计算完成的 Flowchart 几何布局，避免每次重绘重复排版文字、端口与曲线。
class MermaidFlowchartLayout {
  const MermaidFlowchartLayout._(
    this.size,
    this._nodes,
    this._edges,
    this._subgraphs,
  );

  final Size size;
  final Map<String, _PlacedFlowNode> _nodes;
  final List<_PlacedFlowEdge> _edges;
  final List<_PlacedSubgraph> _subgraphs;

  static const double _canvasPadding = 22.0;
  static const double _maxNodeTextWidth = 196.0;
  static const double _maxEdgeTextWidth = 150.0;
  static const double _intraLayerGap = 24.0;
  static const double _interLayerGap = 58.0;
  static const double _labeledInterLayerGap = 76.0;
  static const double _subgraphPadX = 18.0;
  static const double _subgraphPadTop = 34.0;
  static const double _subgraphPadBottom = 18.0;

  static MermaidFlowchartLayout compute(
    MermaidFlowchartDiagram diagram,
    MermaidThemePalette palette,
  ) {
    final nodeById = <String, MermaidFlowNode>{
      for (final n in diagram.nodes) n.id: n,
    };

    // 1. 测量每个节点的文字与几何尺寸（若自定义了 fill 但未指定 color，按背景亮度自动选深/浅高对比度文字色）
    final measured = <String, ({Size size, TextPainter painter})>{};
    for (final node in diagram.nodes) {
      final resolvedTextColor = _resolveNodeTextColor(node, palette);
      final tp = TextPainter(
        text: TextSpan(
          text: node.label,
          style: palette.nodeTextStyle(color: resolvedTextColor),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: _maxNodeTextWidth);

      final boxSize = _sizeForShape(node.shape, tp.size);
      measured[node.id] = (size: boxSize, painter: tp);
    }

    // 2. DFS 破环：记录反向边用于绘制回环曲线，同时得到无环 DAG 用于拓扑分层
    final adj = <String, List<String>>{
      for (final n in diagram.nodes) n.id: <String>[],
    };
    final backEdgeIndices = <int>{};
    final dagAdj = <String, List<String>>{
      for (final n in diagram.nodes) n.id: <String>[],
    };
    final inDegree = <String, int>{
      for (final n in diagram.nodes) n.id: 0,
    };

    final edgeList = diagram.edges;
    for (var i = 0; i < edgeList.length; i++) {
      final e = edgeList[i];
      if (!nodeById.containsKey(e.from) || !nodeById.containsKey(e.to)) {
        continue;
      }
      adj[e.from]!.add(e.to);
    }

    final visitState = <String, int>{}; // 0=unvisited, 1=visiting, 2=visited
    final backPairs = <String>{};
    void dfs(String u) {
      visitState[u] = 1;
      for (final v in adj[u]!) {
        if (u == v) continue;
        final state = visitState[v] ?? 0;
        if (state == 1) {
          backPairs.add('$u->$v');
        } else if (state == 0) {
          dfs(v);
        }
      }
      visitState[u] = 2;
    }

    for (final n in diagram.nodes) {
      if ((visitState[n.id] ?? 0) == 0) {
        dfs(n.id);
      }
    }

    for (var i = 0; i < edgeList.length; i++) {
      final e = edgeList[i];
      if (!nodeById.containsKey(e.from) || !nodeById.containsKey(e.to)) {
        continue;
      }
      if (e.from == e.to) continue;
      if (backPairs.contains('${e.from}->${e.to}')) {
        backEdgeIndices.add(i);
        continue;
      }
      dagAdj[e.from]!.add(e.to);
      inDegree[e.to] = (inDegree[e.to] ?? 0) + 1;
    }

    // 3. 最长路径拓扑分层
    final rank = <String, int>{
      for (final n in diagram.nodes) n.id: 0,
    };
    final queue = <String>[
      for (final n in diagram.nodes)
        if ((inDegree[n.id] ?? 0) == 0) n.id,
    ];
    final remainingIn = Map<String, int>.from(inDegree);
    final topoOrder = <String>[];

    while (queue.isNotEmpty) {
      final u = queue.removeAt(0);
      topoOrder.add(u);
      for (final v in dagAdj[u]!) {
        final nextRank = rank[u]! + 1;
        if (nextRank > rank[v]!) {
          rank[v] = nextRank;
        }
        remainingIn[v] = remainingIn[v]! - 1;
        if (remainingIn[v] == 0) {
          queue.add(v);
        }
      }
    }
    for (final n in diagram.nodes) {
      if (!topoOrder.contains(n.id)) {
        topoOrder.add(n.id);
      }
    }

    final maxRank = rank.values.fold<int>(0, math.max);
    final layers = List<List<String>>.generate(maxRank + 1, (_) => <String>[]);
    for (final n in diagram.nodes) {
      layers[rank[n.id]!].add(n.id);
    }

    // 4. 重心法减少层间交叉（4 轮往返扫描）
    final dagParents = <String, List<String>>{
      for (final n in diagram.nodes) n.id: <String>[],
    };
    for (final entry in dagAdj.entries) {
      for (final v in entry.value) {
        dagParents[v]!.add(entry.key);
      }
    }

    final orderIndex = <String, int>{};
    void refreshOrderIndex() {
      for (final layer in layers) {
        for (var i = 0; i < layer.length; i++) {
          orderIndex[layer[i]] = i;
        }
      }
    }

    refreshOrderIndex();
    for (var sweep = 0; sweep < 4; sweep++) {
      for (var r = 1; r < layers.length; r++) {
        final layer = layers[r];
        layer.sort((a, b) {
          final ba = _barycenter(dagParents[a]!, orderIndex, orderIndex[a]!);
          final bb = _barycenter(dagParents[b]!, orderIndex, orderIndex[b]!);
          final cmp = ba.compareTo(bb);
          return cmp != 0 ? cmp : orderIndex[a]!.compareTo(orderIndex[b]!);
        });
        refreshOrderIndex();
      }
      for (var r = layers.length - 2; r >= 0; r--) {
        final layer = layers[r];
        layer.sort((a, b) {
          final ba = _barycenter(dagAdj[a]!, orderIndex, orderIndex[a]!);
          final bb = _barycenter(dagAdj[b]!, orderIndex, orderIndex[b]!);
          final cmp = ba.compareTo(bb);
          return cmp != 0 ? cmp : orderIndex[a]!.compareTo(orderIndex[b]!);
        });
        refreshOrderIndex();
      }
    }

    // 5. 计算节点坐标（支持 TD / BT / LR / RL）
    final isHorizontal =
        diagram.direction == MermaidFlowDirection.lr ||
        diagram.direction == MermaidFlowDirection.rl;
    final isReversed =
        diagram.direction == MermaidFlowDirection.bt ||
        diagram.direction == MermaidFlowDirection.rl;

    final layerHasLabeledOutgoing = List<bool>.filled(layers.length, false);
    for (final e in edgeList) {
      if (e.label == null || e.label!.isEmpty) continue;
      final rFrom = rank[e.from];
      if (rFrom != null && rFrom >= 0 && rFrom < layers.length) {
        layerHasLabeledOutgoing[rFrom] = true;
      }
    }

    final layerPrimaryExtent = List<double>.filled(layers.length, 0);
    final layerCrossSpan = List<double>.filled(layers.length, 0);
    for (var r = 0; r < layers.length; r++) {
      final layer = layers[r];
      var maxPrimary = 0.0;
      var totalCross = 0.0;
      for (var i = 0; i < layer.length; i++) {
        final sz = measured[layer[i]]!.size;
        final primary = isHorizontal ? sz.width : sz.height;
        final cross = isHorizontal ? sz.height : sz.width;
        if (primary > maxPrimary) maxPrimary = primary;
        totalCross += cross;
        if (i > 0) totalCross += _intraLayerGap;
      }
      layerPrimaryExtent[r] = maxPrimary;
      layerCrossSpan[r] = totalCross;
    }

    final maxCrossSpan = layerCrossSpan.fold<double>(0, math.max);

    final layerPrimaryOffset = List<double>.filled(layers.length, 0);
    var cursorPrimary = _canvasPadding;
    final orderedRanks = isReversed
        ? List<int>.generate(layers.length, (i) => layers.length - 1 - i)
        : List<int>.generate(layers.length, (i) => i);

    for (var idx = 0; idx < orderedRanks.length; idx++) {
      final r = orderedRanks[idx];
      layerPrimaryOffset[r] = cursorPrimary;
      final gap = layerHasLabeledOutgoing[r]
          ? _labeledInterLayerGap
          : _interLayerGap;
      cursorPrimary +=
          layerPrimaryExtent[r] + (idx < orderedRanks.length - 1 ? gap : 0);
    }

    final rawNodeRects = <String, Rect>{};
    for (var r = 0; r < layers.length; r++) {
      final layer = layers[r];
      final primaryStart = layerPrimaryOffset[r];
      final primaryExtent = layerPrimaryExtent[r];
      var cursorCross = _canvasPadding + (maxCrossSpan - layerCrossSpan[r]) / 2;

      for (final id in layer) {
        final sz = measured[id]!.size;
        if (isHorizontal) {
          final left = primaryStart + (primaryExtent - sz.width) / 2;
          final top = cursorCross;
          rawNodeRects[id] = Rect.fromLTWH(left, top, sz.width, sz.height);
          cursorCross += sz.height + _intraLayerGap;
        } else {
          final left = cursorCross;
          final top = primaryStart + (primaryExtent - sz.height) / 2;
          rawNodeRects[id] = Rect.fromLTWH(left, top, sz.width, sz.height);
          cursorCross += sz.width + _intraLayerGap;
        }
      }
    }

    // 6. 计算子图外框（从内层向外层递归包裹）
    final subgraphRects = <String, Rect>{};
    final subgraphsReversed = diagram.subgraphs.reversed.toList();
    for (final sg in subgraphsReversed) {
      Rect? bounds;
      for (final nodeId in sg.nodeIds) {
        final nr = rawNodeRects[nodeId];
        if (nr == null) continue;
        bounds = bounds == null ? nr : bounds.expandToInclude(nr);
      }
      for (final child in diagram.subgraphs) {
        if (child.parentId == sg.id && subgraphRects.containsKey(child.id)) {
          final cr = subgraphRects[child.id]!;
          bounds = bounds == null ? cr : bounds.expandToInclude(cr);
        }
      }
      if (bounds != null) {
        subgraphRects[sg.id] = Rect.fromLTRB(
          bounds.left - _subgraphPadX,
          bounds.top - _subgraphPadTop,
          bounds.right + _subgraphPadX,
          bounds.bottom + _subgraphPadBottom,
        );
      }
    }

    // 7. 规范化整体平移，保证所有元素与外绕回边完整落在画布内
    Rect? totalBounds;
    for (final rect in rawNodeRects.values) {
      totalBounds =
          totalBounds == null ? rect : totalBounds.expandToInclude(rect);
    }
    for (final rect in subgraphRects.values) {
      totalBounds =
          totalBounds == null ? rect : totalBounds.expandToInclude(rect);
    }

    final hasSelfLoop = edgeList.any((e) => e.from == e.to);
    final hasBackEdge = backEdgeIndices.isNotEmpty;
    final extraSideMargin = (hasSelfLoop || hasBackEdge) ? 48.0 : 0.0;

    final shiftX =
        totalBounds != null ? _canvasPadding - totalBounds.left : 0.0;
    final shiftY =
        totalBounds != null ? _canvasPadding - totalBounds.top : 0.0;

    final placedNodes = <String, _PlacedFlowNode>{};
    for (final node in diagram.nodes) {
      final raw = rawNodeRects[node.id]!;
      placedNodes[node.id] = _PlacedFlowNode(
        node: node,
        rect: raw.shift(Offset(shiftX, shiftY)),
        textPainter: measured[node.id]!.painter,
      );
    }

    final placedSubgraphs = <_PlacedSubgraph>[];
    for (final sg in diagram.subgraphs) {
      final raw = subgraphRects[sg.id];
      if (raw == null) continue;
      TextPainter? titlePainter;
      if (sg.title.isNotEmpty) {
        titlePainter = TextPainter(
          text: TextSpan(text: sg.title, style: palette.titleTextStyle()),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: math.max(80.0, raw.width - 24));
      }
      placedSubgraphs.add(
        _PlacedSubgraph(
          subgraph: sg,
          rect: raw.shift(Offset(shiftX, shiftY)),
          titlePainter: titlePainter,
        ),
      );
    }

    // 8. 预计算所有边的侧边端口与平滑贝塞尔曲线（按流向严格对齐侧边，同侧多边均匀扇出防重叠）
    final pairCounts = <String, int>{};
    final pairSeen = <String, int>{};
    String pairKey(String a, String b) =>
        a.compareTo(b) <= 0 ? '$a|$b' : '$b|$a';
    for (final e in edgeList) {
      final key = pairKey(e.from, e.to);
      pairCounts[key] = (pairCounts[key] ?? 0) + 1;
    }

    final validEdgeIndices = <int>[];
    final edgeSides = <int, ({_PortSide start, _PortSide end})>{};
    final sideAssignments = <String, List<_SidePortRequest>>{};

    void addPortReq(
      String nodeId,
      _PortSide side,
      int edgeIndex,
      bool isStart,
      double sortCoord,
    ) {
      final key = '$nodeId:${side.name}';
      sideAssignments
          .putIfAbsent(key, () => <_SidePortRequest>[])
          .add(
            _SidePortRequest(
              edgeIndex: edgeIndex,
              isStart: isStart,
              sortCoord: sortCoord,
            ),
          );
    }

    for (var i = 0; i < edgeList.length; i++) {
      final e = edgeList[i];
      final fromNode = placedNodes[e.from];
      final toNode = placedNodes[e.to];
      if (fromNode == null || toNode == null) continue;
      validEdgeIndices.add(i);
      if (e.from == e.to) continue;

      final sides = _pickPortSides(
        fromRect: fromNode.rect,
        toRect: toNode.rect,
        isHorizontal: isHorizontal,
        isBackEdge: backEdgeIndices.contains(i),
      );
      edgeSides[i] = sides;

      final startSort =
          (sides.start == _PortSide.left || sides.start == _PortSide.right)
          ? toNode.rect.center.dy
          : toNode.rect.center.dx;
      final endSort =
          (sides.end == _PortSide.left || sides.end == _PortSide.right)
          ? fromNode.rect.center.dy
          : fromNode.rect.center.dx;

      addPortReq(e.from, sides.start, i, true, startSort);
      addPortReq(e.to, sides.end, i, false, endSort);
    }

    // 为每条边在对应侧边分配精准端口坐标
    final startPortByEdge = <int, Offset>{};
    final endPortByEdge = <int, Offset>{};

    for (final entry in sideAssignments.entries) {
      final parts = entry.key.split(':');
      final sideName = parts.last;
      final nodeId = entry.key.substring(0, entry.key.length - sideName.length - 1);
      final side = _PortSide.values.firstWhere((s) => s.name == sideName);
      final node = placedNodes[nodeId]!;
      final reqs = entry.value;
      reqs.sort((a, b) => a.sortCoord.compareTo(b.sortCoord));

      for (var k = 0; k < reqs.length; k++) {
        final t = reqs.length == 1
            ? 0.5
            : 0.24 + 0.52 * (k / (reqs.length - 1));
        final point = _portOnNodeSide(node, side, t);
        if (reqs[k].isStart) {
          startPortByEdge[reqs[k].edgeIndex] = point;
        } else {
          endPortByEdge[reqs[k].edgeIndex] = point;
        }
      }
    }

    final placedEdges = <_PlacedFlowEdge>[];
    var maxEdgeX = (totalBounds?.width ?? 200) + _canvasPadding;
    var maxEdgeY = (totalBounds?.height ?? 120) + _canvasPadding;

    for (final i in validEdgeIndices) {
      final e = edgeList[i];
      final fromNode = placedNodes[e.from]!;
      final isSelfLoop = e.from == e.to;
      final isBackEdge = backEdgeIndices.contains(i);

      final key = pairKey(e.from, e.to);
      final idxInPair = pairSeen[key] ?? 0;
      pairSeen[key] = idxInPair + 1;
      final totalInPair = pairCounts[key] ?? 1;

      TextPainter? labelPainter;
      if (e.label != null && e.label!.isNotEmpty) {
        labelPainter = TextPainter(
          text: TextSpan(text: e.label!, style: palette.edgeLabelTextStyle()),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: _maxEdgeTextWidth);
      }

      final _EdgeGeometry geometry;
      if (isSelfLoop) {
        final r = fromNode.rect;
        final start = Offset(r.right, r.center.dy - 8);
        final end = Offset(r.right, r.center.dy + 8);
        final c1 = Offset(r.right + 44, r.top - 12);
        final c2 = Offset(r.right + 44, r.bottom + 12);
        final mid = _cubicPoint(start, c1, c2, end, 0.5);
        geometry = _EdgeGeometry(
          start: start,
          c1: c1,
          c2: c2,
          end: end,
          labelCenter: mid,
        );
      } else {
        final sides = edgeSides[i]!;
        final start = startPortByEdge[i]!;
        final end = endPortByEdge[i]!;
        geometry = _buildBezierGeometry(
          start: start,
          end: end,
          startSide: sides.start,
          endSide: sides.end,
          isBackEdge: isBackEdge,
          curveIndex: idxInPair,
          curveTotal: totalInPair,
        );
      }

      maxEdgeX = math.max(
        maxEdgeX,
        math.max(
          math.max(geometry.c1.dx, geometry.c2.dx),
          geometry.labelCenter.dx + (labelPainter?.width ?? 0) / 2 + 12,
        ),
      );
      maxEdgeY = math.max(
        maxEdgeY,
        math.max(
          math.max(geometry.c1.dy, geometry.c2.dy),
          geometry.labelCenter.dy + (labelPainter?.height ?? 0) / 2 + 12,
        ),
      );

      placedEdges.add(
        _PlacedFlowEdge(
          edge: e,
          geometry: geometry,
          labelPainter: labelPainter,
        ),
      );
    }

    final canvasWidth = math.max(
      (totalBounds?.width ?? 200) + _canvasPadding * 2 + (isHorizontal ? 0 : extraSideMargin),
      maxEdgeX + _canvasPadding,
    );
    final canvasHeight = math.max(
      (totalBounds?.height ?? 120) + _canvasPadding * 2 + (isHorizontal ? extraSideMargin : 0),
      maxEdgeY + _canvasPadding,
    );

    return MermaidFlowchartLayout._(
      Size(math.max(220, canvasWidth), math.max(120, canvasHeight)),
      placedNodes,
      placedEdges,
      placedSubgraphs,
    );
  }

  static ({_PortSide start, _PortSide end}) _pickPortSides({
    required Rect fromRect,
    required Rect toRect,
    required bool isHorizontal,
    required bool isBackEdge,
  }) {
    if (isBackEdge) {
      // 回边从外侧优雅绕回，避免横穿中间节点
      if (isHorizontal) {
        return (start: _PortSide.bottom, end: _PortSide.bottom);
      }
      return (start: _PortSide.right, end: _PortSide.right);
    }

    if (isHorizontal) {
      if (toRect.left >= fromRect.right - 8) {
        return (start: _PortSide.right, end: _PortSide.left);
      }
      if (fromRect.left >= toRect.right - 8) {
        return (start: _PortSide.left, end: _PortSide.right);
      }
      return toRect.center.dy >= fromRect.center.dy
          ? (start: _PortSide.bottom, end: _PortSide.top)
          : (start: _PortSide.top, end: _PortSide.bottom);
    }

    if (toRect.top >= fromRect.bottom - 8) {
      return (start: _PortSide.bottom, end: _PortSide.top);
    }
    if (fromRect.top >= toRect.bottom - 8) {
      return (start: _PortSide.top, end: _PortSide.bottom);
    }
    return toRect.center.dx >= fromRect.center.dx
        ? (start: _PortSide.right, end: _PortSide.left)
        : (start: _PortSide.left, end: _PortSide.right);
  }

  static Offset _portOnNodeSide(
    _PlacedFlowNode node,
    _PortSide side,
    double t,
  ) {
    final r = node.rect;
    final shape = node.node.shape;

    // 菱形/圆/六边形的尖端或弧线收束到中点附近，确保端口紧贴真实轮廓线
    if (shape == MermaidNodeShape.diamond ||
        shape == MermaidNodeShape.circle ||
        shape == MermaidNodeShape.doubleCircle) {
      switch (side) {
        case _PortSide.left:
          return Offset(r.left, r.center.dy);
        case _PortSide.right:
          return Offset(r.right, r.center.dy);
        case _PortSide.top:
          return Offset(r.center.dx, r.top);
        case _PortSide.bottom:
          return Offset(r.center.dx, r.bottom);
      }
    }

    final clampedT = shape == MermaidNodeShape.hexagon ||
            shape == MermaidNodeShape.stadium ||
            shape == MermaidNodeShape.parallelogram ||
            shape == MermaidNodeShape.parallelogramAlt
        ? 0.5
        : t;

    switch (side) {
      case _PortSide.left:
        return Offset(r.left, r.top + r.height * clampedT);
      case _PortSide.right:
        return Offset(r.right, r.top + r.height * clampedT);
      case _PortSide.top:
        return Offset(r.left + r.width * clampedT, r.top);
      case _PortSide.bottom:
        return Offset(r.left + r.width * clampedT, r.bottom);
    }
  }

  static Offset _sideNormal(_PortSide side) {
    switch (side) {
      case _PortSide.left:
        return const Offset(-1, 0);
      case _PortSide.right:
        return const Offset(1, 0);
      case _PortSide.top:
        return const Offset(0, -1);
      case _PortSide.bottom:
        return const Offset(0, 1);
    }
  }

  static _EdgeGeometry _buildBezierGeometry({
    required Offset start,
    required Offset end,
    required _PortSide startSide,
    required _PortSide endSide,
    required bool isBackEdge,
    required int curveIndex,
    required int curveTotal,
  }) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final nStart = _sideNormal(startSide);
    final nEnd = _sideNormal(endSide);

    if (isBackEdge) {
      // 同侧外绕曲线（底部或右侧平滑拱形）
      final span = (startSide == _PortSide.right || startSide == _PortSide.left)
          ? dy.abs()
          : dx.abs();
      final bow = math.max(46.0, math.min(96.0, span * 0.25 + 36.0));
      final c1 = start + nStart * bow;
      final c2 = end + nEnd * bow;
      final labelCenter = _cubicPoint(start, c1, c2, end, 0.5);
      return _EdgeGeometry(
        start: start,
        c1: c1,
        c2: c2,
        end: end,
        labelCenter: labelCenter,
      );
    }

    final primarySpan =
        (startSide == _PortSide.left || startSide == _PortSide.right)
        ? dx.abs()
        : dy.abs();
    final handle = primarySpan.clamp(28.0, 110.0) * 0.52;

    var c1 = start + nStart * handle;
    var c2 = end + nEnd * handle;

    // 同对节点之间存在多条/双向边时，施加垂直法向偏移防止重叠
    if (curveTotal > 1) {
      final centered = curveIndex - (curveTotal - 1) / 2.0;
      final dist = math.sqrt(dx * dx + dy * dy).clamp(1.0, 10000.0);
      final perp = Offset(-dy / dist, dx / dist) * (centered * 22.0);
      c1 = c1 + perp;
      c2 = c2 + perp;
    }

    final labelCenter = _cubicPoint(start, c1, c2, end, 0.5);
    return _EdgeGeometry(
      start: start,
      c1: c1,
      c2: c2,
      end: end,
      labelCenter: labelCenter,
    );
  }

  static Offset _cubicPoint(
    Offset p0,
    Offset p1,
    Offset p2,
    Offset p3,
    double t,
  ) {
    final mt = 1 - t;
    final x =
        mt * mt * mt * p0.dx +
        3 * mt * mt * t * p1.dx +
        3 * mt * t * t * p2.dx +
        t * t * t * p3.dx;
    final y =
        mt * mt * mt * p0.dy +
        3 * mt * mt * t * p1.dy +
        3 * mt * t * t * p2.dy +
        t * t * t * p3.dy;
    return Offset(x, y);
  }

  static double _barycenter(
    List<String> neighbors,
    Map<String, int> orderIndex,
    int fallback,
  ) {
    if (neighbors.isEmpty) return fallback.toDouble();
    var sum = 0.0;
    var count = 0;
    for (final n in neighbors) {
      final idx = orderIndex[n];
      if (idx != null) {
        sum += idx;
        count++;
      }
    }
    return count == 0 ? fallback.toDouble() : sum / count;
  }

  static Color _resolveNodeTextColor(
    MermaidFlowNode node,
    MermaidThemePalette palette,
  ) {
    final explicit = node.style?.textColor;
    if (explicit != null) return explicit;
    final customFill = node.style?.fill;
    if (customFill != null) {
      return customFill.computeLuminance() > 0.45
          ? const Color(0xFF1E293B)
          : const Color(0xFFF8FAFC);
    }
    return palette.nodeText;
  }

  static Size _sizeForShape(MermaidNodeShape shape, Size textSize) {
    switch (shape) {
      case MermaidNodeShape.diamond:
        return Size(
          math.max(96, textSize.width * 1.48 + 38),
          math.max(66, textSize.height * 1.55 + 34),
        );
      case MermaidNodeShape.hexagon:
        return Size(
          math.max(92, textSize.width + 52),
          math.max(42, textSize.height + 22),
        );
      case MermaidNodeShape.circle:
      case MermaidNodeShape.doubleCircle:
        final d = math.max(
          58.0,
          math.sqrt(
                textSize.width * textSize.width +
                    textSize.height * textSize.height,
              ) +
              (shape == MermaidNodeShape.doubleCircle ? 30.0 : 22.0),
        );
        return Size(d, d);
      case MermaidNodeShape.cylinder:
        return Size(
          math.max(84, textSize.width + 36),
          math.max(54, textSize.height + 34),
        );
      case MermaidNodeShape.parallelogram:
      case MermaidNodeShape.parallelogramAlt:
      case MermaidNodeShape.asymmetric:
        return Size(
          math.max(90, textSize.width + 48),
          math.max(40, textSize.height + 20),
        );
      case MermaidNodeShape.subroutine:
        return Size(
          math.max(88, textSize.width + 46),
          math.max(40, textSize.height + 20),
        );
      case MermaidNodeShape.stadium:
        return Size(
          math.max(84, textSize.width + 40),
          math.max(38, textSize.height + 20),
        );
      case MermaidNodeShape.rectangle:
      case MermaidNodeShape.rounded:
        return Size(
          math.max(76, textSize.width + 30),
          math.max(38, textSize.height + 18),
        );
    }
  }
}

/// Flowchart 原生 Canvas 绘制器。
class MermaidFlowchartPainter extends CustomPainter {
  MermaidFlowchartPainter({
    required this.layout,
    required this.palette,
    required this.direction,
  });

  final MermaidFlowchartLayout layout;
  final MermaidThemePalette palette;
  final MermaidFlowDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. 子图外框
    for (final sg in layout._subgraphs) {
      _paintSubgraph(canvas, sg);
    }

    // 2. 边与箭头
    for (final edge in layout._edges) {
      _paintEdge(canvas, edge);
    }

    // 3. 节点（置顶于边线之上）
    for (final placed in layout._nodes.values) {
      _paintNode(canvas, placed);
    }

    // 4. 边标签胶囊（置顶防遮挡）
    for (final edge in layout._edges) {
      if (edge.labelPainter != null) {
        _paintEdgeLabel(canvas, edge);
      }
    }
  }

  void _paintSubgraph(Canvas canvas, _PlacedSubgraph sg) {
    final rrect = RRect.fromRectAndRadius(sg.rect, const Radius.circular(12));
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = palette.subgraphFill
        ..style = PaintingStyle.fill,
    );
    _drawDashedRRect(
      canvas,
      rrect,
      Paint()
        ..color = palette.subgraphStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final titlePainter = sg.titlePainter;
    if (titlePainter != null) {
      titlePainter.paint(
        canvas,
        Offset(sg.rect.left + 12, sg.rect.top + 9),
      );
    }
  }

  void _paintNode(Canvas canvas, _PlacedFlowNode placed) {
    final node = placed.node;
    final rect = placed.rect;
    final isDecision = node.shape == MermaidNodeShape.diamond;

    final fillColor =
        node.style?.fill ??
        (isDecision ? palette.decisionFill : palette.nodeFill);
    final strokeColor =
        node.style?.stroke ??
        (isDecision ? palette.decisionStroke : palette.nodeStroke);
    final strokeWidth = node.style?.strokeWidth ?? 1.5;
    final dashArray = node.style?.strokeDashArray;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final shadowPaint = Paint()
      ..color = palette.shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = _buildNodePath(node.shape, rect);
    canvas.save();
    canvas.translate(0, 2);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    canvas.drawPath(path, fillPaint);
    if (dashArray != null && dashArray.isNotEmpty) {
      _drawDashedPath(
        canvas,
        path,
        strokePaint,
        dash: dashArray.first,
        gap: dashArray.length > 1 ? dashArray[1] : dashArray.first,
      );
    } else {
      canvas.drawPath(path, strokePaint);
    }

    if (node.shape == MermaidNodeShape.subroutine) {
      canvas.drawLine(
        Offset(rect.left + 9, rect.top),
        Offset(rect.left + 9, rect.bottom),
        strokePaint,
      );
      canvas.drawLine(
        Offset(rect.right - 9, rect.top),
        Offset(rect.right - 9, rect.bottom),
        strokePaint,
      );
    } else if (node.shape == MermaidNodeShape.doubleCircle) {
      canvas.drawCircle(
        rect.center,
        math.max(4, rect.width / 2 - 4.5),
        strokePaint,
      );
    } else if (node.shape == MermaidNodeShape.cylinder) {
      const capH = 12.0;
      final topOval = Rect.fromLTWH(rect.left, rect.top, rect.width, capH);
      canvas.drawOval(topOval, fillPaint);
      canvas.drawOval(topOval, strokePaint);
    }

    final tp = placed.textPainter;
    final textOffset = Offset(
      rect.center.dx - tp.width / 2,
      rect.center.dy -
          tp.height / 2 +
          (node.shape == MermaidNodeShape.cylinder ? 3.5 : 0.0),
    );
    tp.paint(canvas, textOffset);
  }

  Path _buildNodePath(MermaidNodeShape shape, Rect rect) {
    final path = Path();
    switch (shape) {
      case MermaidNodeShape.rectangle:
        path.addRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        );
      case MermaidNodeShape.rounded:
        path.addRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(14)),
        );
      case MermaidNodeShape.stadium:
        path.addRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
        );
      case MermaidNodeShape.subroutine:
        path.addRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(5)),
        );
      case MermaidNodeShape.circle:
      case MermaidNodeShape.doubleCircle:
        path.addOval(rect);
      case MermaidNodeShape.diamond:
        path
          ..moveTo(rect.center.dx, rect.top)
          ..lineTo(rect.right, rect.center.dy)
          ..lineTo(rect.center.dx, rect.bottom)
          ..lineTo(rect.left, rect.center.dy)
          ..close();
      case MermaidNodeShape.hexagon:
        final inset = math.min(18.0, rect.width * 0.18);
        path
          ..moveTo(rect.left + inset, rect.top)
          ..lineTo(rect.right - inset, rect.top)
          ..lineTo(rect.right, rect.center.dy)
          ..lineTo(rect.right - inset, rect.bottom)
          ..lineTo(rect.left + inset, rect.bottom)
          ..lineTo(rect.left, rect.center.dy)
          ..close();
      case MermaidNodeShape.parallelogram:
        final skew = math.min(16.0, rect.width * 0.16);
        path
          ..moveTo(rect.left + skew, rect.top)
          ..lineTo(rect.right, rect.top)
          ..lineTo(rect.right - skew, rect.bottom)
          ..lineTo(rect.left, rect.bottom)
          ..close();
      case MermaidNodeShape.parallelogramAlt:
        final skew = math.min(16.0, rect.width * 0.16);
        path
          ..moveTo(rect.left, rect.top)
          ..lineTo(rect.right - skew, rect.top)
          ..lineTo(rect.right, rect.bottom)
          ..lineTo(rect.left + skew, rect.bottom)
          ..close();
      case MermaidNodeShape.asymmetric:
        final notch = math.min(14.0, rect.width * 0.16);
        path
          ..moveTo(rect.left, rect.top)
          ..lineTo(rect.right, rect.top)
          ..lineTo(rect.right, rect.bottom)
          ..lineTo(rect.left, rect.bottom)
          ..lineTo(rect.left + notch, rect.center.dy)
          ..close();
      case MermaidNodeShape.cylinder:
        const capH = 12.0;
        final topMidY = rect.top + capH / 2;
        final botMidY = rect.bottom - capH / 2;
        path
          ..moveTo(rect.left, topMidY)
          ..lineTo(rect.left, botMidY)
          ..arcTo(
            Rect.fromLTWH(rect.left, rect.bottom - capH, rect.width, capH),
            math.pi,
            -math.pi,
            false,
          )
          ..lineTo(rect.right, topMidY)
          ..arcTo(
            Rect.fromLTWH(rect.left, rect.top, rect.width, capH),
            0,
            -math.pi,
            false,
          )
          ..close();
    }
    return path;
  }

  void _paintEdge(Canvas canvas, _PlacedFlowEdge placed) {
    final geom = placed.geometry;
    final edge = placed.edge;

    final defaultWidth = switch (edge.lineStyle) {
      MermaidEdgeLineStyle.thick => 2.5,
      _ => 1.5,
    };
    final strokeColor = edge.style?.stroke ?? palette.edgeStroke;
    final strokeWidth = edge.style?.strokeWidth ?? defaultWidth;
    final dashArray = edge.style?.strokeDashArray;
    final paint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // 留出箭头尖端退缩距离，避免粗线帽探出三角形箭头外缘
    final endAngle = math.atan2(
      geom.end.dy - geom.c2.dy,
      geom.end.dx - geom.c2.dx,
    );
    final startAngle = math.atan2(
      geom.start.dy - geom.c1.dy,
      geom.start.dx - geom.c1.dx,
    );

    final lineEnd = edge.endArrow == MermaidArrowHead.arrow
        ? Offset(
            geom.end.dx - 5.5 * math.cos(endAngle),
            geom.end.dy - 5.5 * math.sin(endAngle),
          )
        : geom.end;
    final lineStart = edge.startArrow == MermaidArrowHead.arrow
        ? Offset(
            geom.start.dx - 5.5 * math.cos(startAngle),
            geom.start.dy - 5.5 * math.sin(startAngle),
          )
        : geom.start;

    final path = Path()
      ..moveTo(lineStart.dx, lineStart.dy)
      ..cubicTo(
        geom.c1.dx,
        geom.c1.dy,
        geom.c2.dx,
        geom.c2.dy,
        lineEnd.dx,
        lineEnd.dy,
      );

    if (dashArray != null && dashArray.isNotEmpty) {
      _drawDashedPath(
        canvas,
        path,
        paint,
        dash: dashArray.first,
        gap: dashArray.length > 1 ? dashArray[1] : dashArray.first,
      );
    } else if (edge.lineStyle == MermaidEdgeLineStyle.dashed) {
      _drawDashedPath(canvas, path, paint, dash: 6, gap: 4);
    } else {
      canvas.drawPath(path, paint);
    }

    if (edge.endArrow != MermaidArrowHead.none) {
      _drawArrowHead(
        canvas,
        geom.end,
        endAngle,
        edge.endArrow,
        strokeColor,
      );
    }
    if (edge.startArrow != MermaidArrowHead.none) {
      _drawArrowHead(
        canvas,
        geom.start,
        startAngle,
        edge.startArrow,
        strokeColor,
      );
    }
  }

  void _paintEdgeLabel(Canvas canvas, _PlacedFlowEdge placed) {
    final tp = placed.labelPainter!;
    final geom = placed.geometry;
    const padX = 7.0;
    const padY = 3.0;
    final pillRect = Rect.fromCenter(
      center: geom.labelCenter,
      width: tp.width + padX * 2,
      height: tp.height + padY * 2,
    );
    final rrect = RRect.fromRectAndRadius(pillRect, const Radius.circular(6));
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = palette.edgeLabelBg
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = palette.edgeLabelBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    tp.paint(
      canvas,
      Offset(
        geom.labelCenter.dx - tp.width / 2,
        geom.labelCenter.dy - tp.height / 2,
      ),
    );
  }

  void _drawArrowHead(
    Canvas canvas,
    Offset tip,
    double angle,
    MermaidArrowHead head,
    Color color,
  ) {
    switch (head) {
      case MermaidArrowHead.none:
        return;
      case MermaidArrowHead.arrow:
        const len = 9.0;
        const spread = 0.42;
        final p1 = Offset(
          tip.dx - len * math.cos(angle - spread),
          tip.dy - len * math.sin(angle - spread),
        );
        final p2 = Offset(
          tip.dx - len * math.cos(angle + spread),
          tip.dy - len * math.sin(angle + spread),
        );
        final arrowPath = Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(p1.dx, p1.dy)
          ..lineTo(p2.dx, p2.dy)
          ..close();
        canvas.drawPath(
          arrowPath,
          Paint()
            ..color = color
            ..style = PaintingStyle.fill,
        );
      case MermaidArrowHead.circle:
        final center = Offset(
          tip.dx - 4.5 * math.cos(angle),
          tip.dy - 4.5 * math.sin(angle),
        );
        canvas.drawCircle(
          center,
          4.0,
          Paint()
            ..color = palette.canvasBg
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          center,
          4.0,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      case MermaidArrowHead.cross:
        final center = Offset(
          tip.dx - 6.0 * math.cos(angle),
          tip.dy - 6.0 * math.sin(angle),
        );
        const r = 4.5;
        final paint = Paint()
          ..color = color
          ..strokeWidth = 1.7
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(center.dx - r, center.dy - r),
          Offset(center.dx + r, center.dy + r),
          paint,
        );
        canvas.drawLine(
          Offset(center.dx + r, center.dy - r),
          Offset(center.dx - r, center.dy + r),
          paint,
        );
    }
  }

  static void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    double dash = 6.0,
    double gap = 4.0,
  }) {
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final next = math.min(dist + dash, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist += dash + gap;
      }
    }
  }

  static void _drawDashedRRect(Canvas canvas, RRect rrect, Paint paint) {
    final path = Path()..addRRect(rrect);
    _drawDashedPath(canvas, path, paint, dash: 6.0, gap: 4.0);
  }

  @override
  bool shouldRepaint(covariant MermaidFlowchartPainter oldDelegate) {
    return oldDelegate.layout != layout ||
        oldDelegate.palette != palette ||
        oldDelegate.direction != direction;
  }
}

class _SidePortRequest {
  const _SidePortRequest({
    required this.edgeIndex,
    required this.isStart,
    required this.sortCoord,
  });

  final int edgeIndex;
  final bool isStart;
  final double sortCoord;
}

class _PlacedFlowNode {
  const _PlacedFlowNode({
    required this.node,
    required this.rect,
    required this.textPainter,
  });

  final MermaidFlowNode node;
  final Rect rect;
  final TextPainter textPainter;
}

class _PlacedFlowEdge {
  const _PlacedFlowEdge({
    required this.edge,
    required this.geometry,
    required this.labelPainter,
  });

  final MermaidFlowEdge edge;
  final _EdgeGeometry geometry;
  final TextPainter? labelPainter;
}

class _PlacedSubgraph {
  const _PlacedSubgraph({
    required this.subgraph,
    required this.rect,
    required this.titlePainter,
  });

  final MermaidSubgraph subgraph;
  final Rect rect;
  final TextPainter? titlePainter;
}

class _EdgeGeometry {
  const _EdgeGeometry({
    required this.start,
    required this.c1,
    required this.c2,
    required this.end,
    required this.labelCenter,
  });

  final Offset start;
  final Offset c1;
  final Offset c2;
  final Offset end;
  final Offset labelCenter;
}
