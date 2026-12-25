import 'package:cupertino_ui/cupertino_ui.dart';

/// Mermaid 原生 Canvas 渲染配色方案（与 LumenFlow 浅色/深色主题统一）。
class MermaidThemePalette {
  const MermaidThemePalette({
    required this.brightness,
    required this.accent,
    required this.canvasBg,
    required this.nodeFill,
    required this.nodeStroke,
    required this.nodeText,
    required this.decisionFill,
    required this.decisionStroke,
    required this.edgeStroke,
    required this.edgeLabelBg,
    required this.edgeLabelBorder,
    required this.edgeLabelText,
    required this.subgraphFill,
    required this.subgraphStroke,
    required this.subgraphTitle,
    required this.lifelineStroke,
    required this.activationFill,
    required this.activationStroke,
    required this.noteFill,
    required this.noteStroke,
    required this.noteText,
    required this.blockFill,
    required this.blockStroke,
    required this.blockBadgeFill,
    required this.blockBadgeText,
    required this.shadowColor,
    required this.fontFallback,
  });

  final Brightness brightness;
  final Color accent;
  final Color canvasBg;
  final Color nodeFill;
  final Color nodeStroke;
  final Color nodeText;
  final Color decisionFill;
  final Color decisionStroke;
  final Color edgeStroke;
  final Color edgeLabelBg;
  final Color edgeLabelBorder;
  final Color edgeLabelText;
  final Color subgraphFill;
  final Color subgraphStroke;
  final Color subgraphTitle;
  final Color lifelineStroke;
  final Color activationFill;
  final Color activationStroke;
  final Color noteFill;
  final Color noteStroke;
  final Color noteText;
  final Color blockFill;
  final Color blockStroke;
  final Color blockBadgeFill;
  final Color blockBadgeText;
  final Color shadowColor;
  final List<String> fontFallback;

  factory MermaidThemePalette.resolve({
    required Brightness brightness,
    required Color accent,
    required List<String> fontFallback,
  }) {
    final isDark = brightness == Brightness.dark;
    if (isDark) {
      return MermaidThemePalette(
        brightness: brightness,
        accent: accent,
        canvasBg: const Color(0xFF14161F),
        nodeFill: const Color(0xFF1F2333),
        nodeStroke: accent.withValues(alpha: 0.72),
        nodeText: const Color(0xFFF2F4F8),
        decisionFill: Color.lerp(const Color(0xFF1F2333), accent, 0.16)!,
        decisionStroke: accent.withValues(alpha: 0.88),
        edgeStroke: const Color(0xFF94A3B8),
        edgeLabelBg: const Color(0xFF1A1E2C),
        edgeLabelBorder: const Color(0xFF334155),
        edgeLabelText: const Color(0xFFE2E8F0),
        subgraphFill: accent.withValues(alpha: 0.08),
        subgraphStroke: accent.withValues(alpha: 0.36),
        subgraphTitle: const Color(0xFFCBD5E1),
        lifelineStroke: const Color(0xFF475569),
        activationFill: accent.withValues(alpha: 0.24),
        activationStroke: accent.withValues(alpha: 0.80),
        noteFill: const Color(0xFF2D2818),
        noteStroke: const Color(0xFFB48C2C),
        noteText: const Color(0xFFFDE68A),
        blockFill: accent.withValues(alpha: 0.06),
        blockStroke: const Color(0xFF475569),
        blockBadgeFill: accent.withValues(alpha: 0.26),
        blockBadgeText: const Color(0xFFF1F5F9),
        shadowColor: const Color(0x40000000),
        fontFallback: fontFallback,
      );
    }

    return MermaidThemePalette(
      brightness: brightness,
      accent: accent,
      canvasBg: const Color(0xFFF9FAFC),
      nodeFill: const Color(0xFFFFFFFF),
      nodeStroke: accent.withValues(alpha: 0.65),
      nodeText: const Color(0xFF1E293B),
      decisionFill: Color.lerp(const Color(0xFFFFFFFF), accent, 0.08)!,
      decisionStroke: accent.withValues(alpha: 0.82),
      edgeStroke: const Color(0xFF64748B),
      edgeLabelBg: const Color(0xFFFFFFFF),
      edgeLabelBorder: const Color(0xFFCBD5E1),
      edgeLabelText: const Color(0xFF334155),
      subgraphFill: accent.withValues(alpha: 0.05),
      subgraphStroke: accent.withValues(alpha: 0.32),
      subgraphTitle: const Color(0xFF475569),
      lifelineStroke: const Color(0xFFCBD5E1),
      activationFill: accent.withValues(alpha: 0.16),
      activationStroke: accent.withValues(alpha: 0.72),
      noteFill: const Color(0xFFFFFBEB),
      noteStroke: const Color(0xFFD97706).withValues(alpha: 0.55),
      noteText: const Color(0xFF78350F),
      blockFill: accent.withValues(alpha: 0.04),
      blockStroke: const Color(0xFF94A3B8),
      blockBadgeFill: accent.withValues(alpha: 0.14),
      blockBadgeText: const Color(0xFF1E293B),
      shadowColor: const Color(0x140F172A),
      fontFallback: fontFallback,
    );
  }

  TextStyle nodeTextStyle({Color? color, FontWeight weight = FontWeight.w500}) {
    return TextStyle(
      fontSize: 13.5,
      height: 1.35,
      fontWeight: weight,
      color: color ?? nodeText,
      fontFamilyFallback: fontFallback,
    );
  }

  TextStyle edgeLabelTextStyle() {
    return TextStyle(
      fontSize: 11.5,
      height: 1.25,
      fontWeight: FontWeight.w500,
      color: edgeLabelText,
      fontFamilyFallback: fontFallback,
    );
  }

  TextStyle titleTextStyle({Color? color}) {
    return TextStyle(
      fontSize: 12,
      height: 1.25,
      fontWeight: FontWeight.w600,
      color: color ?? subgraphTitle,
      fontFamilyFallback: fontFallback,
    );
  }
}
