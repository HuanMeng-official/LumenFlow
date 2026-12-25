import 'dart:ui' show Color;

/// Mermaid 图表类型。
enum MermaidDiagramKind { flowchart, sequence }

/// 解析后的 Mermaid 图表中间表示。
sealed class MermaidDiagram {
  const MermaidDiagram();

  MermaidDiagramKind get kind;
}

// Flowchart / Graph IR
enum MermaidFlowDirection { td, bt, lr, rl }

enum MermaidNodeShape {
  rectangle, // [label]
  rounded, // (label)
  stadium, // ([label])
  subroutine, // [[label]]
  cylinder, // [(label)]
  circle, // ((label))
  doubleCircle, // (((label)))
  diamond, // {label}
  hexagon, // {{label}}
  parallelogram, // [/label/]
  parallelogramAlt, // [\label\]
  asymmetric, // >label]
}

enum MermaidEdgeLineStyle { solid, dashed, thick }

enum MermaidArrowHead { none, arrow, circle, cross }

class MermaidStyleSpec {
  const MermaidStyleSpec({
    this.fill,
    this.stroke,
    this.textColor,
    this.strokeWidth,
    this.strokeDashArray,
  });

  final Color? fill;
  final Color? stroke;
  final Color? textColor;
  final double? strokeWidth;
  final List<double>? strokeDashArray;

  MermaidStyleSpec merge(MermaidStyleSpec other) {
    return MermaidStyleSpec(
      fill: other.fill ?? fill,
      stroke: other.stroke ?? stroke,
      textColor: other.textColor ?? textColor,
      strokeWidth: other.strokeWidth ?? strokeWidth,
      strokeDashArray: other.strokeDashArray ?? strokeDashArray,
    );
  }
}

class MermaidFlowNode {
  const MermaidFlowNode({
    required this.id,
    required this.label,
    this.shape = MermaidNodeShape.rectangle,
    this.style,
    this.subgraphId,
  });

  final String id;
  final String label;
  final MermaidNodeShape shape;
  final MermaidStyleSpec? style;
  final String? subgraphId;

  MermaidFlowNode copyWith({
    String? label,
    MermaidNodeShape? shape,
    MermaidStyleSpec? style,
    String? subgraphId,
  }) {
    return MermaidFlowNode(
      id: id,
      label: label ?? this.label,
      shape: shape ?? this.shape,
      style: style ?? this.style,
      subgraphId: subgraphId ?? this.subgraphId,
    );
  }
}

class MermaidFlowEdge {
  const MermaidFlowEdge({
    required this.from,
    required this.to,
    this.label,
    this.lineStyle = MermaidEdgeLineStyle.solid,
    this.startArrow = MermaidArrowHead.none,
    this.endArrow = MermaidArrowHead.arrow,
    this.style,
  });

  final String from;
  final String to;
  final String? label;
  final MermaidEdgeLineStyle lineStyle;
  final MermaidArrowHead startArrow;
  final MermaidArrowHead endArrow;
  final MermaidStyleSpec? style;

  MermaidFlowEdge copyWith({MermaidStyleSpec? style}) {
    return MermaidFlowEdge(
      from: from,
      to: to,
      label: label,
      lineStyle: lineStyle,
      startArrow: startArrow,
      endArrow: endArrow,
      style: style ?? this.style,
    );
  }
}

class MermaidSubgraph {
  const MermaidSubgraph({
    required this.id,
    required this.title,
    required this.nodeIds,
    this.parentId,
  });

  final String id;
  final String title;
  final List<String> nodeIds;
  final String? parentId;
}

class MermaidFlowchartDiagram extends MermaidDiagram {
  const MermaidFlowchartDiagram({
    required this.direction,
    required this.nodes,
    required this.edges,
    this.subgraphs = const [],
  });

  @override
  MermaidDiagramKind get kind => MermaidDiagramKind.flowchart;

  final MermaidFlowDirection direction;
  final List<MermaidFlowNode> nodes;
  final List<MermaidFlowEdge> edges;
  final List<MermaidSubgraph> subgraphs;
}

// Sequence Diagram IR
class MermaidParticipant {
  const MermaidParticipant({
    required this.id,
    required this.label,
    this.isActor = false,
  });

  final String id;
  final String label;
  final bool isActor;
}

enum MermaidSeqArrowKind {
  solidArrow, // ->>
  dashedArrow, // -->>
  solidLine, // ->
  dashedLine, // -->
  solidCross, // -x
  dashedCross, // --x
  solidOpen, // -)
  dashedOpen, // --)
}

sealed class MermaidSequenceItem {
  const MermaidSequenceItem();
}

class MermaidSequenceMessage extends MermaidSequenceItem {
  const MermaidSequenceMessage({
    required this.fromId,
    required this.toId,
    required this.text,
    required this.arrow,
    this.activateTarget = false,
    this.deactivateSource = false,
    this.bidirectional = false,
    this.sequenceNumber,
  });

  final String fromId;
  final String toId;
  final String text;
  final MermaidSeqArrowKind arrow;
  final bool activateTarget;
  final bool deactivateSource;
  final bool bidirectional;
  final int? sequenceNumber;
}

enum MermaidNotePlacement { leftOf, rightOf, over }

class MermaidSequenceNote extends MermaidSequenceItem {
  const MermaidSequenceNote({
    required this.placement,
    required this.participantIds,
    required this.text,
  });

  final MermaidNotePlacement placement;
  final List<String> participantIds;
  final String text;
}

class MermaidSequenceActivation extends MermaidSequenceItem {
  const MermaidSequenceActivation({
    required this.participantId,
    required this.activate,
  });

  final String participantId;
  final bool activate;
}

class MermaidSequenceBlockSection {
  const MermaidSequenceBlockSection({
    required this.label,
    required this.items,
  });

  final String label;
  final List<MermaidSequenceItem> items;
}

class MermaidSequenceBlock extends MermaidSequenceItem {
  const MermaidSequenceBlock({
    required this.keyword,
    required this.sections,
    this.tintColor,
  });

  /// `loop`, `alt`, `opt`, `par`, `critical`, `break`, `rect`
  final String keyword;
  final List<MermaidSequenceBlockSection> sections;
  final Color? tintColor;
}

class MermaidSequenceDiagram extends MermaidDiagram {
  const MermaidSequenceDiagram({
    required this.participants,
    required this.items,
    this.autonumber = false,
  });

  @override
  MermaidDiagramKind get kind => MermaidDiagramKind.sequence;

  final List<MermaidParticipant> participants;
  final List<MermaidSequenceItem> items;
  final bool autonumber;
}
