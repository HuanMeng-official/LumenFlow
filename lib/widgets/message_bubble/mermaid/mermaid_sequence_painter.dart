import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../utils/mermaid/mermaid_models.dart';
import 'mermaid_theme.dart';

/// 预计算完成的时序图几何布局。
class MermaidSequenceLayout {
  const MermaidSequenceLayout._(
    this.size,
    this._participants,
    this.lifelineTopY,
    this.lifelineBottomY,
    this.showFooter,
    this._messages,
    this._notes,
    this._blocks,
    this._activations,
  );

  final Size size;
  final List<_PlacedParticipant> _participants;
  final double lifelineTopY;
  final double lifelineBottomY;
  final bool showFooter;
  final List<_PlacedSeqMessage> _messages;
  final List<_PlacedSeqNote> _notes;
  final List<_PlacedSeqBlock> _blocks;
  final List<_PlacedActivation> _activations;

  static const double _canvasPadX = 28.0;
  static const double _canvasPadY = 24.0;
  static const double _minParticipantWidth = 96.0;
  static const double _maxParticipantTextWidth = 144.0;
  static const double _minColumnGap = 152.0;
  static const double _maxMessageTextWidth = 220.0;
  static const double _maxNoteTextWidth = 180.0;
  static const double _activationWidth = 10.0;

  static MermaidSequenceLayout compute(
    MermaidSequenceDiagram diagram,
    MermaidThemePalette palette,
  ) {
    final parts = diagram.participants;
    final indexById = <String, int>{
      for (var i = 0; i < parts.length; i++) parts[i].id: i,
    };

    // 1. 测量每个参与者表头尺寸
    final headerPainters = <TextPainter>[];
    final headerSizes = <Size>[];
    var maxHeaderHeight = 0.0;

    for (final p in parts) {
      final tp = TextPainter(
        text: TextSpan(
          text: p.label,
          style: palette.nodeTextStyle(weight: FontWeight.w600),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: _maxParticipantTextWidth);

      headerPainters.add(tp);
      final w = math.max(_minParticipantWidth, tp.width + 28.0);
      final h = p.isActor
          ? math.max(66.0, tp.height + 44.0)
          : math.max(38.0, tp.height + 18.0);
      headerSizes.add(Size(w, h));
      if (h > maxHeaderHeight) maxHeaderHeight = h;
    }

    // 2. 动态扩展相邻参与者间距，避免单跳消息文字挤压重叠
    final adjacentGaps = List<double>.generate(
      math.max(0, parts.length - 1),
      (i) => math.max(
        _minColumnGap,
        headerSizes[i].width / 2 + headerSizes[i + 1].width / 2 + 34.0,
      ),
    );

    var extraLeftPad = 0.0;
    var extraRightPad = 0.0;

    void inspectItemsForWidth(List<MermaidSequenceItem> items) {
      for (final item in items) {
        if (item is MermaidSequenceMessage) {
          final fromIdx = indexById[item.fromId];
          final toIdx = indexById[item.toId];
          if (fromIdx == null || toIdx == null) continue;
          final label = _formatMessageLabel(item);
          if (label.isEmpty) continue;
          final tp = TextPainter(
            text: TextSpan(text: label, style: palette.edgeLabelTextStyle()),
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: _maxMessageTextWidth);

          if (fromIdx == toIdx) {
            if (fromIdx == parts.length - 1) {
              extraRightPad = math.max(extraRightPad, tp.width + 64.0);
            } else {
              adjacentGaps[fromIdx] = math.max(
                adjacentGaps[fromIdx],
                tp.width + 78.0,
              );
            }
          } else {
            final left = math.min(fromIdx, toIdx);
            final right = math.max(fromIdx, toIdx);
            final needed = tp.width + 48.0;
            var currentSpan = 0.0;
            for (var k = left; k < right; k++) {
              currentSpan += adjacentGaps[k];
            }
            if (needed > currentSpan) {
              final extraPerHop = (needed - currentSpan) / (right - left);
              for (var k = left; k < right; k++) {
                adjacentGaps[k] += extraPerHop;
              }
            }
          }
        } else if (item is MermaidSequenceNote) {
          final tp = TextPainter(
            text: TextSpan(
              text: item.text,
              style: palette.edgeLabelTextStyle(),
            ),
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: _maxNoteTextWidth);
          final noteW = math.max(88.0, tp.width + 24.0);
          final firstIdx = indexById[item.participantIds.first];
          if (firstIdx == null) continue;
          if (item.placement == MermaidNotePlacement.leftOf && firstIdx == 0) {
            extraLeftPad = math.max(extraLeftPad, noteW + 24.0);
          } else if (item.placement == MermaidNotePlacement.rightOf &&
              firstIdx == parts.length - 1) {
            extraRightPad = math.max(extraRightPad, noteW + 24.0);
          } else if (item.placement == MermaidNotePlacement.rightOf &&
              firstIdx < parts.length - 1) {
            adjacentGaps[firstIdx] = math.max(
              adjacentGaps[firstIdx],
              noteW + 38.0,
            );
          } else if (item.placement == MermaidNotePlacement.leftOf &&
              firstIdx > 0) {
            adjacentGaps[firstIdx - 1] = math.max(
              adjacentGaps[firstIdx - 1],
              noteW + 38.0,
            );
          }
        } else if (item is MermaidSequenceBlock) {
          for (final sec in item.sections) {
            inspectItemsForWidth(sec.items);
          }
        }
      }
    }

    inspectItemsForWidth(diagram.items);

    // 3. 计算每个参与者的中心 X 坐标
    final centerX = List<double>.filled(parts.length, 0);
    if (parts.isNotEmpty) {
      centerX[0] = _canvasPadX + extraLeftPad + headerSizes[0].width / 2;
      for (var i = 1; i < parts.length; i++) {
        centerX[i] = centerX[i - 1] + adjacentGaps[i - 1];
      }
    }

    final lifelineTopY = _canvasPadY + maxHeaderHeight;
    var cursorY = lifelineTopY + 24.0;

    final placedMessages = <_PlacedSeqMessage>[];
    final placedNotes = <_PlacedSeqNote>[];
    final placedBlocks = <_PlacedSeqBlock>[];
    final placedActivations = <_PlacedActivation>[];
    final activationStacks = <String, List<double>>{};
    var visualRowCount = 0;

    void pushActivation(String pid, double y) {
      activationStacks.putIfAbsent(pid, () => <double>[]).add(y);
    }

    void popActivation(String pid, double y) {
      final stack = activationStacks[pid];
      if (stack == null || stack.isEmpty) return;
      final startY = stack.removeLast();
      final idx = indexById[pid];
      if (idx == null) return;
      final depth = stack.length;
      placedActivations.add(
        _PlacedActivation(
          rect: Rect.fromLTRB(
            centerX[idx] - _activationWidth / 2 + depth * 3.0,
            startY,
            centerX[idx] + _activationWidth / 2 + depth * 3.0,
            math.max(startY + 14.0, y),
          ),
        ),
      );
    }

    ({double minX, double maxX}) layoutItems(
      List<MermaidSequenceItem> items,
      int depth,
    ) {
      var minX = parts.isNotEmpty ? centerX.first - 48.0 : _canvasPadX;
      var maxX = parts.isNotEmpty ? centerX.last + 48.0 : 240.0;
      var sawParticipant = false;

      void includeParticipant(int idx) {
        final left = centerX[idx] - 54.0;
        final right = centerX[idx] + 54.0;
        if (!sawParticipant) {
          minX = left;
          maxX = right;
          sawParticipant = true;
        } else {
          minX = math.min(minX, left);
          maxX = math.max(maxX, right);
        }
      }

      for (final item in items) {
        if (item is MermaidSequenceActivation) {
          if (item.activate) {
            pushActivation(item.participantId, cursorY);
          } else {
            popActivation(item.participantId, cursorY);
          }
          continue;
        }

        if (item is MermaidSequenceMessage) {
          final fromIdx = indexById[item.fromId];
          final toIdx = indexById[item.toId];
          if (fromIdx == null || toIdx == null) continue;
          includeParticipant(fromIdx);
          includeParticipant(toIdx);
          visualRowCount++;

          final label = _formatMessageLabel(item);
          TextPainter? tp;
          if (label.isNotEmpty) {
            tp = TextPainter(
              text: TextSpan(text: label, style: palette.edgeLabelTextStyle()),
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
            )..layout(maxWidth: _maxMessageTextWidth);
          }

          final isSelf = fromIdx == toIdx;
          final labelH = tp?.height ?? 0.0;
          final arrowY = cursorY + (labelH > 0 ? labelH + 10.0 : 14.0);

          placedMessages.add(
            _PlacedSeqMessage(
              message: item,
              fromX: centerX[fromIdx],
              toX: centerX[toIdx],
              y: arrowY,
              isSelf: isSelf,
              labelPainter: tp,
            ),
          );

          if (item.activateTarget) {
            pushActivation(item.toId, arrowY);
          }
          if (item.deactivateSource) {
            popActivation(item.fromId, arrowY);
          }

          cursorY = arrowY + (isSelf ? 44.0 : 26.0);
          continue;
        }

        if (item is MermaidSequenceNote) {
          final idxs = item.participantIds
              .map((id) => indexById[id])
              .whereType<int>()
              .toList(growable: false);
          if (idxs.isEmpty) continue;
          for (final idx in idxs) {
            includeParticipant(idx);
          }
          visualRowCount++;

          final tp = TextPainter(
            text: TextSpan(
              text: item.text,
              style: palette.edgeLabelTextStyle().copyWith(
                color: palette.noteText,
              ),
            ),
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: _maxNoteTextWidth);

          final w = math.max(84.0, tp.width + 24.0);
          final h = math.max(30.0, tp.height + 16.0);
          final double left;
          final double boxW;

          if (item.placement == MermaidNotePlacement.leftOf) {
            left = centerX[idxs.first] - 16.0 - w;
            boxW = w;
          } else if (item.placement == MermaidNotePlacement.rightOf) {
            left = centerX[idxs.first] + 16.0;
            boxW = w;
          } else {
            final minIdx = idxs.reduce(math.min);
            final maxIdx = idxs.reduce(math.max);
            if (minIdx == maxIdx) {
              left = centerX[minIdx] - w / 2;
              boxW = w;
            } else {
              final span = centerX[maxIdx] - centerX[minIdx] + 40.0;
              boxW = math.max(w, span);
              left = (centerX[minIdx] + centerX[maxIdx]) / 2 - boxW / 2;
            }
          }

          final rect = Rect.fromLTWH(left, cursorY, boxW, h);
          minX = math.min(minX, rect.left - 8.0);
          maxX = math.max(maxX, rect.right + 8.0);
          placedNotes.add(_PlacedSeqNote(rect: rect, textPainter: tp));
          cursorY += h + 18.0;
          continue;
        }

        if (item is MermaidSequenceBlock) {
          final blockTopY = cursorY;
          final inset = depth * 8.0;
          final dividers = <_PlacedBlockDivider>[];
          cursorY += 36.0; // 块标题栏高度与消息标签留白

          var blockMinX = parts.isNotEmpty
              ? centerX.first - 52.0
              : _canvasPadX;
          var blockMaxX = parts.isNotEmpty
              ? centerX.last + 52.0
              : 240.0;

          for (var s = 0; s < item.sections.length; s++) {
            final sec = item.sections[s];
            if (s > 0) {
              final dividerY = cursorY;
              TextPainter? branchPainter;
              if (sec.label.isNotEmpty) {
                branchPainter = TextPainter(
                  text: TextSpan(
                    text: '[${sec.label}]',
                    style: palette.edgeLabelTextStyle(),
                  ),
                  textDirection: TextDirection.ltr,
                )..layout(maxWidth: 260);
              }
              dividers.add(
                _PlacedBlockDivider(y: dividerY, labelPainter: branchPainter),
              );
              cursorY += branchPainter != null ? branchPainter.height + 20.0 : 18.0;
            }
            final childSpan = layoutItems(sec.items, depth + 1);
            blockMinX = math.min(blockMinX, childSpan.minX);
            blockMaxX = math.max(blockMaxX, childSpan.maxX);
          }

          final blockBottomY = cursorY + 6.0;
          final rect = Rect.fromLTRB(
            math.max(12.0, blockMinX - 10.0 + inset),
            blockTopY,
            blockMaxX + 10.0 - inset,
            blockBottomY,
          );

          final badgePainter = TextPainter(
            text: TextSpan(
              text: item.keyword.toUpperCase(),
              style: palette.titleTextStyle(color: palette.blockBadgeText),
            ),
            textDirection: TextDirection.ltr,
          )..layout();

          TextPainter? headerLabelPainter;
          final firstLabel = item.sections.isNotEmpty
              ? item.sections.first.label
              : '';
          if (firstLabel.isNotEmpty) {
            headerLabelPainter = TextPainter(
              text: TextSpan(
                text: '[$firstLabel]',
                style: palette.edgeLabelTextStyle(),
              ),
              textDirection: TextDirection.ltr,
            )..layout(maxWidth: math.max(80.0, rect.width - badgePainter.width - 36));
          }

          placedBlocks.add(
            _PlacedSeqBlock(
              block: item,
              rect: rect,
              badgePainter: badgePainter,
              headerLabelPainter: headerLabelPainter,
              dividers: dividers,
            ),
          );
          cursorY = blockBottomY + 14.0;
        }
      }

      return (minX: minX, maxX: maxX);
    }

    layoutItems(diagram.items, 0);

    final lifelineBottomY = cursorY + 10.0;

    // 闭合所有未显式 deactivate 的激活条
    for (final entry in activationStacks.entries) {
      final stack = entry.value;
      while (stack.isNotEmpty) {
        final startY = stack.removeLast();
        final idx = indexById[entry.key];
        if (idx == null) continue;
        final depth = stack.length;
        placedActivations.add(
          _PlacedActivation(
            rect: Rect.fromLTRB(
              centerX[idx] - _activationWidth / 2 + depth * 3.0,
              startY,
              centerX[idx] + _activationWidth / 2 + depth * 3.0,
              math.max(startY + 16.0, lifelineBottomY - 6.0),
            ),
          ),
        );
      }
    }

    final showFooter = visualRowCount >= 4;
    final placedParticipants = <_PlacedParticipant>[];
    for (var i = 0; i < parts.length; i++) {
      final sz = headerSizes[i];
      final topRect = Rect.fromLTWH(
        centerX[i] - sz.width / 2,
        lifelineTopY - sz.height,
        sz.width,
        sz.height,
      );
      final bottomRect = showFooter
          ? Rect.fromLTWH(
              centerX[i] - sz.width / 2,
              lifelineBottomY,
              sz.width,
              sz.height,
            )
          : null;
      placedParticipants.add(
        _PlacedParticipant(
          participant: parts[i],
          centerX: centerX[i],
          topRect: topRect,
          bottomRect: bottomRect,
          textPainter: headerPainters[i],
        ),
      );
    }

    // 计算总画布包围盒并保证无负坐标裁剪
    var minCanvasX = 0.0;
    var maxCanvasX = parts.isNotEmpty
        ? centerX.last + headerSizes.last.width / 2 + _canvasPadX + extraRightPad
        : 240.0;

    for (final note in placedNotes) {
      minCanvasX = math.min(minCanvasX, note.rect.left - _canvasPadX);
      maxCanvasX = math.max(maxCanvasX, note.rect.right + _canvasPadX);
    }
    for (final block in placedBlocks) {
      minCanvasX = math.min(minCanvasX, block.rect.left - 16.0);
      maxCanvasX = math.max(maxCanvasX, block.rect.right + 16.0);
    }

    final totalWidth = math.max(240.0, maxCanvasX - minCanvasX);
    final totalHeight =
        lifelineBottomY + (showFooter ? maxHeaderHeight : 0.0) + _canvasPadY;

    // 若左侧存在负偏移（如 Note left of 第一个参与者），整体右移
    if (minCanvasX < 0) {
      final dx = -minCanvasX;
      return MermaidSequenceLayout._(
        Size(totalWidth, math.max(140.0, totalHeight)),
        placedParticipants
            .map((p) => p.shiftX(dx))
            .toList(growable: false),
        lifelineTopY,
        lifelineBottomY,
        showFooter,
        placedMessages.map((m) => m.shiftX(dx)).toList(growable: false),
        placedNotes.map((n) => n.shiftX(dx)).toList(growable: false),
        placedBlocks.map((b) => b.shiftX(dx)).toList(growable: false),
        placedActivations
            .map((a) => _PlacedActivation(rect: a.rect.shift(Offset(dx, 0))))
            .toList(growable: false),
      );
    }

    return MermaidSequenceLayout._(
      Size(totalWidth, math.max(140.0, totalHeight)),
      placedParticipants,
      lifelineTopY,
      lifelineBottomY,
      showFooter,
      placedMessages,
      placedNotes,
      placedBlocks,
      placedActivations,
    );
  }

  static String _formatMessageLabel(MermaidSequenceMessage msg) {
    final text = msg.text.trim();
    if (msg.sequenceNumber != null) {
      return text.isEmpty
          ? '${msg.sequenceNumber}.'
          : '${msg.sequenceNumber}. $text';
    }
    return text;
  }
}

/// 时序图原生 Canvas 绘制器。
class MermaidSequencePainter extends CustomPainter {
  MermaidSequencePainter({
    required this.layout,
    required this.palette,
  });

  final MermaidSequenceLayout layout;
  final MermaidThemePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. 绘制控制块背景（alt / loop / opt / par / rect）
    for (final block in layout._blocks) {
      _paintBlock(canvas, block);
    }

    // 2. 绘制参与者虚线生命线
    final lifelinePaint = Paint()
      ..color = palette.lifelineStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;
    for (final p in layout._participants) {
      _drawDashedLine(
        canvas,
        Offset(p.centerX, layout.lifelineTopY),
        Offset(p.centerX, layout.lifelineBottomY),
        lifelinePaint,
        dash: 5.5,
        gap: 4.5,
      );
    }

    // 3. 绘制激活条
    final actFill = Paint()
      ..color = palette.activationFill
      ..style = PaintingStyle.fill;
    final actStroke = Paint()
      ..color = palette.activationStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final act in layout._activations) {
      final rr = RRect.fromRectAndRadius(act.rect, const Radius.circular(3));
      canvas.drawRRect(rr, actFill);
      canvas.drawRRect(rr, actStroke);
    }

    // 4. 绘制参与者表头与表尾
    for (final p in layout._participants) {
      _paintParticipantBox(canvas, p, p.topRect);
      if (p.bottomRect != null) {
        _paintParticipantBox(canvas, p, p.bottomRect!);
      }
    }

    // 5. 绘制消息箭头与文字
    for (final msg in layout._messages) {
      _paintMessage(canvas, msg);
    }

    // 6. 绘制便签
    for (final note in layout._notes) {
      _paintNote(canvas, note);
    }
  }

  void _paintParticipantBox(
    Canvas canvas,
    _PlacedParticipant placed,
    Rect rect,
  ) {
    if (placed.participant.isActor) {
      // 经典 Actor 小人图标 + 下方名称
      final cx = rect.center.dx;
      final headCenter = Offset(cx, rect.top + 9.0);
      final stroke = Paint()
        ..color = palette.nodeStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;

      canvas.drawCircle(
        headCenter,
        6.0,
        Paint()
          ..color = palette.nodeFill
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(headCenter, 6.0, stroke);
      // 躯干
      canvas.drawLine(Offset(cx, rect.top + 15), Offset(cx, rect.top + 28), stroke);
      // 手臂
      canvas.drawLine(
        Offset(cx - 10, rect.top + 20),
        Offset(cx + 10, rect.top + 20),
        stroke,
      );
      // 双腿
      canvas.drawLine(
        Offset(cx, rect.top + 28),
        Offset(cx - 8, rect.top + 38),
        stroke,
      );
      canvas.drawLine(
        Offset(cx, rect.top + 28),
        Offset(cx + 8, rect.top + 38),
        stroke,
      );

      final tp = placed.textPainter;
      tp.paint(canvas, Offset(cx - tp.width / 2, rect.top + 42));
      return;
    }

    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    canvas.save();
    canvas.translate(0, 2);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = palette.shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.restore();

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = palette.nodeFill
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = palette.nodeStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    final tp = placed.textPainter;
    tp.paint(
      canvas,
      Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2),
    );
  }

  void _paintMessage(Canvas canvas, _PlacedSeqMessage placed) {
    final msg = placed.message;
    final isDashed =
        msg.arrow == MermaidSeqArrowKind.dashedArrow ||
        msg.arrow == MermaidSeqArrowKind.dashedLine ||
        msg.arrow == MermaidSeqArrowKind.dashedCross ||
        msg.arrow == MermaidSeqArrowKind.dashedOpen;

    final linePaint = Paint()
      ..color = palette.edgeStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    if (placed.isSelf) {
      // 自调用回环消息
      final x = placed.fromX;
      final y = placed.y;
      const loopW = 34.0;
      const loopH = 26.0;
      final path = Path()
        ..moveTo(x, y)
        ..lineTo(x + loopW, y)
        ..lineTo(x + loopW, y + loopH)
        ..lineTo(x, y + loopH);

      if (isDashed) {
        _drawDashedPath(canvas, path, linePaint, dash: 5.5, gap: 3.5);
      } else {
        canvas.drawPath(path, linePaint);
      }
      _drawSeqArrowEnd(canvas, Offset(x, y + loopH), math.pi, msg.arrow);

      final tp = placed.labelPainter;
      if (tp != null) {
        _paintMessageLabelWithBackdrop(canvas, tp, Offset(x + 8, y - tp.height - 5));
      }
      return;
    }

    final start = Offset(placed.fromX, placed.y);
    final end = Offset(placed.toX, placed.y);

    if (isDashed) {
      _drawDashedLine(canvas, start, end, linePaint, dash: 6.0, gap: 4.0);
    } else {
      canvas.drawLine(start, end, linePaint);
    }

    final forwardAngle = placed.toX >= placed.fromX ? 0.0 : math.pi;
    _drawSeqArrowEnd(canvas, end, forwardAngle, msg.arrow);
    if (msg.bidirectional) {
      _drawSeqArrowEnd(canvas, start, forwardAngle + math.pi, msg.arrow);
    }

    final tp = placed.labelPainter;
    if (tp != null) {
      final midX = (placed.fromX + placed.toX) / 2;
      _paintMessageLabelWithBackdrop(
        canvas,
        tp,
        Offset(midX - tp.width / 2, placed.y - tp.height - 6),
      );
    }
  }

  void _paintMessageLabelWithBackdrop(
    Canvas canvas,
    TextPainter tp,
    Offset offset,
  ) {
    final bgRect = Rect.fromLTWH(
      offset.dx - 4,
      offset.dy - 1.5,
      tp.width + 8,
      tp.height + 3,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bgRect, const Radius.circular(4)),
      Paint()
        ..color = palette.canvasBg.withValues(alpha: 0.90)
        ..style = PaintingStyle.fill,
    );
    tp.paint(canvas, offset);
  }

  void _drawSeqArrowEnd(
    Canvas canvas,
    Offset tip,
    double angle,
    MermaidSeqArrowKind kind,
  ) {
    final color = palette.edgeStroke;
    switch (kind) {
      case MermaidSeqArrowKind.solidLine:
      case MermaidSeqArrowKind.dashedLine:
        return;
      case MermaidSeqArrowKind.solidArrow:
      case MermaidSeqArrowKind.dashedArrow:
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
        final path = Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(p1.dx, p1.dy)
          ..lineTo(p2.dx, p2.dy)
          ..close();
        canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.fill,
        );
      case MermaidSeqArrowKind.solidOpen:
      case MermaidSeqArrowKind.dashedOpen:
        const len = 9.0;
        const spread = 0.45;
        final paint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          tip,
          Offset(
            tip.dx - len * math.cos(angle - spread),
            tip.dy - len * math.sin(angle - spread),
          ),
          paint,
        );
        canvas.drawLine(
          tip,
          Offset(
            tip.dx - len * math.cos(angle + spread),
            tip.dy - len * math.sin(angle + spread),
          ),
          paint,
        );
      case MermaidSeqArrowKind.solidCross:
      case MermaidSeqArrowKind.dashedCross:
        const r = 4.5;
        final c = Offset(
          tip.dx - 5.0 * math.cos(angle),
          tip.dy - 5.0 * math.sin(angle),
        );
        final paint = Paint()
          ..color = color
          ..strokeWidth = 1.7
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(c.dx - r, c.dy - r), Offset(c.dx + r, c.dy + r), paint);
        canvas.drawLine(Offset(c.dx + r, c.dy - r), Offset(c.dx - r, c.dy + r), paint);
    }
  }

  void _paintNote(Canvas canvas, _PlacedSeqNote note) {
    final r = note.rect;
    const fold = 9.0;
    final body = Path()
      ..moveTo(r.left, r.top)
      ..lineTo(r.right - fold, r.top)
      ..lineTo(r.right, r.top + fold)
      ..lineTo(r.right, r.bottom)
      ..lineTo(r.left, r.bottom)
      ..close();

    canvas.drawPath(
      body,
      Paint()
        ..color = palette.noteFill
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      body,
      Paint()
        ..color = palette.noteStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // 折角线
    final foldPath = Path()
      ..moveTo(r.right - fold, r.top)
      ..lineTo(r.right - fold, r.top + fold)
      ..lineTo(r.right, r.top + fold);
    canvas.drawPath(
      foldPath,
      Paint()
        ..color = palette.noteStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final tp = note.textPainter;
    tp.paint(
      canvas,
      Offset(r.center.dx - tp.width / 2, r.center.dy - tp.height / 2),
    );
  }

  void _paintBlock(Canvas canvas, _PlacedSeqBlock placed) {
    final r = placed.rect;
    final fillColor = placed.block.tintColor != null
        ? placed.block.tintColor!.withValues(alpha: 0.16)
        : palette.blockFill;
    final rrect = RRect.fromRectAndRadius(r, const Radius.circular(8));

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = palette.blockStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // 左上角五边形关键字标签（rect 省略）
    if (placed.block.keyword != 'rect') {
      final badgeW = placed.badgePainter.width + 20.0;
      const badgeH = 22.0;
      const notch = 7.0;
      final badgePath = Path()
        ..moveTo(r.left, r.top)
        ..lineTo(r.left + badgeW, r.top)
        ..lineTo(r.left + badgeW, r.top + badgeH - notch)
        ..lineTo(r.left + badgeW - notch, r.top + badgeH)
        ..lineTo(r.left, r.top + badgeH)
        ..close();

      canvas.drawPath(
        badgePath,
        Paint()
          ..color = palette.blockBadgeFill
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        badgePath,
        Paint()
          ..color = palette.blockStroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      placed.badgePainter.paint(canvas, Offset(r.left + 8, r.top + 4));

      if (placed.headerLabelPainter != null) {
        placed.headerLabelPainter!.paint(
          canvas,
          Offset(r.left + badgeW + 8, r.top + 4),
        );
      }
    }

    // else / and / option 分支虚线
    final divPaint = Paint()
      ..color = palette.blockStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    for (final div in placed.dividers) {
      _drawDashedLine(
        canvas,
        Offset(r.left, div.y),
        Offset(r.right, div.y),
        divPaint,
        dash: 5.0,
        gap: 4.0,
      );
      if (div.labelPainter != null) {
        div.labelPainter!.paint(canvas, Offset(r.left + 10, div.y + 4));
      }
    }
  }

  static void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    double dash = 6.0,
    double gap = 4.0,
  }) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final total = math.sqrt(dx * dx + dy * dy);
    if (total <= 0.01) return;
    final ux = dx / total;
    final uy = dy / total;
    var dist = 0.0;
    while (dist < total) {
      final next = math.min(dist + dash, total);
      canvas.drawLine(
        Offset(start.dx + ux * dist, start.dy + uy * dist),
        Offset(start.dx + ux * next, start.dy + uy * next),
        paint,
      );
      dist += dash + gap;
    }
  }

  static void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    double dash = 5.5,
    double gap = 3.5,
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

  @override
  bool shouldRepaint(covariant MermaidSequencePainter oldDelegate) {
    return oldDelegate.layout != layout || oldDelegate.palette != palette;
  }
}

class _PlacedParticipant {
  const _PlacedParticipant({
    required this.participant,
    required this.centerX,
    required this.topRect,
    required this.bottomRect,
    required this.textPainter,
  });

  final MermaidParticipant participant;
  final double centerX;
  final Rect topRect;
  final Rect? bottomRect;
  final TextPainter textPainter;

  _PlacedParticipant shiftX(double dx) => _PlacedParticipant(
    participant: participant,
    centerX: centerX + dx,
    topRect: topRect.shift(Offset(dx, 0)),
    bottomRect: bottomRect?.shift(Offset(dx, 0)),
    textPainter: textPainter,
  );
}

class _PlacedSeqMessage {
  const _PlacedSeqMessage({
    required this.message,
    required this.fromX,
    required this.toX,
    required this.y,
    required this.isSelf,
    required this.labelPainter,
  });

  final MermaidSequenceMessage message;
  final double fromX;
  final double toX;
  final double y;
  final bool isSelf;
  final TextPainter? labelPainter;

  _PlacedSeqMessage shiftX(double dx) => _PlacedSeqMessage(
    message: message,
    fromX: fromX + dx,
    toX: toX + dx,
    y: y,
    isSelf: isSelf,
    labelPainter: labelPainter,
  );
}

class _PlacedSeqNote {
  const _PlacedSeqNote({
    required this.rect,
    required this.textPainter,
  });

  final Rect rect;
  final TextPainter textPainter;

  _PlacedSeqNote shiftX(double dx) => _PlacedSeqNote(
    rect: rect.shift(Offset(dx, 0)),
    textPainter: textPainter,
  );
}

class _PlacedBlockDivider {
  const _PlacedBlockDivider({
    required this.y,
    required this.labelPainter,
  });

  final double y;
  final TextPainter? labelPainter;
}

class _PlacedSeqBlock {
  const _PlacedSeqBlock({
    required this.block,
    required this.rect,
    required this.badgePainter,
    required this.headerLabelPainter,
    required this.dividers,
  });

  final MermaidSequenceBlock block;
  final Rect rect;
  final TextPainter badgePainter;
  final TextPainter? headerLabelPainter;
  final List<_PlacedBlockDivider> dividers;

  _PlacedSeqBlock shiftX(double dx) => _PlacedSeqBlock(
    block: block,
    rect: rect.shift(Offset(dx, 0)),
    badgePainter: badgePainter,
    headerLabelPainter: headerLabelPainter,
    dividers: dividers,
  );
}

class _PlacedActivation {
  const _PlacedActivation({required this.rect});

  final Rect rect;
}
