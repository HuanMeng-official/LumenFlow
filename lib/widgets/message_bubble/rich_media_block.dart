import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart' show Tooltip;

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/app_theme.dart';
import '../../utils/code_download.dart';
import '../../utils/code_highlight_theme.dart';
import '../../utils/file_save_utils.dart';
import '../../utils/mermaid/mermaid_models.dart';
import '../../utils/mermaid/mermaid_parser.dart';
import '../../utils/svg_sanitizer.dart';
import 'mermaid/mermaid_flowchart_painter.dart';
import 'mermaid/mermaid_sequence_painter.dart';
import 'mermaid/mermaid_theme.dart';

enum RichMediaKind { mermaid, svg }

/// Markdown 富媒体渲染卡片（支持 Mermaid 流程图/时序图与 SVG 矢量图）。
///
/// 特性：
/// - 默认居中自适应完整渲染图表，流式未闭合或暂不支持的语法自动平滑降级为语法高亮源码；
/// - 顶部工具栏采用 `SelectionContainer.disabled` 隔离外层 `SelectableRegion`，保证所有按钮点击零干扰；
/// - 支持「预览 / 源码」切换、浅色/深色画布背景切换（SVG）、全屏缩放查看、复制与下载；
/// - 全屏模式支持 0.25x–6.0x 缩放平移，并可将图表导出为高清 3x PNG 或源码文件。
class RichMediaCodeBlock extends StatefulWidget {
  const RichMediaCodeBlock({
    super.key,
    required this.kind,
    required this.codeContent,
    required this.language,
    required this.brightness,
    this.staticExport = false,
  });

  final RichMediaKind kind;
  final String codeContent;
  final String language;
  final Brightness brightness;
  final bool staticExport;

  @override
  State<RichMediaCodeBlock> createState() => _RichMediaCodeBlockState();
}

class _RichMediaCodeBlockState extends State<RichMediaCodeBlock> {
  static const double _maxInlineHeight = 520.0;
  static const double _minAutoFitScale = 0.58;

  bool _showSource = false;
  bool _isCopied = false;
  bool _svgDarkBackdrop = false;
  Timer? _copiedResetTimer;

  // 解析结果缓存（仅当源码变更时重新解析）
  String? _parsedSource;
  RichMediaKind? _parsedKind;
  MermaidDiagram? _parsedMermaid;
  MermaidDiagramKind? _detectedMermaidKind;
  SanitizedSvgData? _parsedSvg;

  // Mermaid 布局缓存（避免滚动与局部刷新重复排版文字）
  MermaidDiagram? _layoutDiagram;
  Brightness? _layoutBrightness;
  Color? _layoutAccent;
  Locale? _layoutLocale;
  MermaidThemePalette? _cachedPalette;
  MermaidFlowchartLayout? _cachedFlowLayout;
  MermaidSequenceLayout? _cachedSeqLayout;

  // 源码高亮缓存
  String? _cachedCode;
  String? _cachedLanguage;
  Brightness? _cachedCodeBrightness;
  Locale? _cachedCodeLocale;
  Widget? _cachedHighlightView;

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    super.dispose();
  }

  void _ensureParsed() {
    if (_parsedSource == widget.codeContent && _parsedKind == widget.kind) {
      return;
    }
    _parsedSource = widget.codeContent;
    _parsedKind = widget.kind;
    if (widget.kind == RichMediaKind.mermaid) {
      _detectedMermaidKind = MermaidParser.detectKind(widget.codeContent);
      _parsedMermaid = MermaidParser.parse(widget.codeContent);
      _parsedSvg = null;
    } else {
      _parsedSvg = SvgSanitizer.sanitize(widget.codeContent);
      _parsedMermaid = null;
      _detectedMermaidKind = null;
    }
  }

  bool get _hasRenderablePreview {
    if (widget.kind == RichMediaKind.mermaid) {
      return _parsedMermaid != null;
    }
    return _parsedSvg != null;
  }

  void _ensureMermaidLayout(
    MermaidDiagram diagram,
    Brightness brightness,
    Color accent,
    Locale? locale,
    List<String> cjkFallback,
  ) {
    if (identical(_layoutDiagram, diagram) &&
        _layoutBrightness == brightness &&
        _layoutAccent == accent &&
        _layoutLocale == locale &&
        _cachedPalette != null) {
      return;
    }
    _layoutDiagram = diagram;
    _layoutBrightness = brightness;
    _layoutAccent = accent;
    _layoutLocale = locale;
    final palette = MermaidThemePalette.resolve(
      brightness: brightness,
      accent: accent,
      fontFallback: cjkFallback,
    );
    _cachedPalette = palette;
    if (diagram is MermaidFlowchartDiagram) {
      _cachedFlowLayout = MermaidFlowchartLayout.compute(diagram, palette);
      _cachedSeqLayout = null;
    } else if (diagram is MermaidSequenceDiagram) {
      _cachedSeqLayout = MermaidSequenceLayout.compute(diagram, palette);
      _cachedFlowLayout = null;
    }
  }

  Widget _buildCachedHighlightView(
    Brightness brightness,
    Locale? locale,
    List<String> cjkFallback,
  ) {
    final highlightLang = widget.kind == RichMediaKind.svg ? 'xml' : 'plaintext';
    if (_cachedHighlightView != null &&
        _cachedCode == widget.codeContent &&
        _cachedLanguage == highlightLang &&
        _cachedCodeBrightness == brightness &&
        _cachedCodeLocale == locale) {
      return _cachedHighlightView!;
    }
    _cachedCode = widget.codeContent;
    _cachedLanguage = highlightLang;
    _cachedCodeBrightness = brightness;
    _cachedCodeLocale = locale;
    return _cachedHighlightView = RepaintBoundary(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: HighlightView(
          widget.codeContent,
          language: highlightLang,
          padding: EdgeInsets.zero,
          theme: codeHighlightTheme(brightness),
          textStyle: TextStyle(
            fontSize: 14,
            height: 1.45,
            fontFamily: 'JetBrains Mono',
            fontFamilyFallback: [
              'SF Mono',
              'Courier',
              'monospace',
              ...cjkFallback,
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copySource() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await Clipboard.setData(ClipboardData(text: widget.codeContent));
      if (!mounted) return;
      setState(() => _isCopied = true);
      _copiedResetTimer?.cancel();
      _copiedResetTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _isCopied = false);
      });
      showAppToast(
        context,
        message: l10n.copySuccess,
        tone: AppToastTone.success,
      );
    } catch (error) {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.copyError(error.toString()),
        tone: AppToastTone.error,
        duration: const Duration(milliseconds: 2600),
      );
    }
  }

  Future<void> _downloadSource() async {
    final l10n = AppLocalizations.of(context)!;
    final extension = widget.kind == RichMediaKind.svg
        ? 'svg'
        : codeFileExtension(widget.language);
    final prefix = widget.kind == RichMediaKind.svg ? 'diagram' : 'mermaid';
    final fileName =
        '${prefix}_${DateTime.now().millisecondsSinceEpoch}.$extension';
    try {
      final result = await saveExportBytes(
        fileName: fileName,
        bytes: utf8.encode(widget.codeContent),
      );
      if (result.isCancelled || !mounted) return;
      showAppToast(
        context,
        message: l10n.exportSaved,
        tone: AppToastTone.success,
      );
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.downloadCodeFailed,
        tone: AppToastTone.error,
      );
    }
  }

  void _openFullscreen(BuildContext context) {
    if (!_hasRenderablePreview) return;
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => RichMediaFullscreenViewer(
          kind: widget.kind,
          codeContent: widget.codeContent,
          language: widget.language,
          mermaidDiagram: _parsedMermaid,
          sanitizedSvg: _parsedSvg,
          initialSvgDarkBackdrop: _svgDarkBackdrop,
        ),
      ),
    );
  }

  String _resolveTitle(AppLocalizations l10n) {
    if (widget.kind == RichMediaKind.svg) {
      return l10n.richMediaSvgDiagram;
    }
    return switch (_detectedMermaidKind) {
      MermaidDiagramKind.flowchart => l10n.richMediaMermaidFlowchart,
      MermaidDiagramKind.sequence => l10n.richMediaMermaidSequence,
      null => 'Mermaid',
    };
  }

  IconData _resolveHeaderIcon() {
    if (widget.kind == RichMediaKind.svg) {
      return CupertinoIcons.photo_on_rectangle;
    }
    return switch (_detectedMermaidKind) {
      MermaidDiagramKind.sequence => CupertinoIcons.arrow_right_arrow_left,
      _ => CupertinoIcons.flowchart,
    };
  }

  Widget _buildHeaderAction({
    required IconData icon,
    required String tooltip,
    String? label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final foreground = color ?? AppColors.labelSecondary(context);
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AppPressable(
          onPressed: onTap,
          pressedScale: 0.94,
          radius: AppRadius.pill,
          enableHaptic: true,
          padding: EdgeInsets.symmetric(
            horizontal: label == null ? 7 : 8,
            vertical: 5,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13.5, color: foreground),
              if (label != null) ...[
                const SizedBox(width: 4),
                Text(
                  label,
                  style: AppTypography.caption(
                    context,
                    color: foreground,
                    tabularFigures: false,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeToggle(AppLocalizations l10n) {
    final isDark = widget.brightness == Brightness.dark;
    final trackBg = isDark
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.08)
        : const Color(0xFF000000).withValues(alpha: 0.055);
    final activeBg = isDark
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.17)
        : const Color(0xFFFFFFFF);

    Widget tab({
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) {
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AppPressable(
          onPressed: onTap,
          pressedScale: 0.96,
          radius: AppRadius.pill,
          enableHaptic: true,
          padding: EdgeInsets.zero,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
            decoration: BoxDecoration(
              color: selected ? activeBg : const Color(0x00000000),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: selected && !isDark
                  ? const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              label,
              style: AppTypography.caption(
                context,
                color: selected
                    ? AppColors.label(context)
                    : AppColors.labelSecondary(context),
                tabularFigures: false,
              ).copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: trackBg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          tab(
            label: l10n.richMediaPreview,
            selected: !_showSource,
            onTap: () {
              if (_showSource) setState(() => _showSource = false);
            },
          ),
          tab(
            label: l10n.richMediaSource,
            selected: _showSource,
            onTap: () {
              if (!_showSource) setState(() => _showSource = true);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewContent(
    BuildContext context,
    Brightness brightness,
    Locale? locale,
    List<String> cjkFallback,
  ) {
    if (widget.kind == RichMediaKind.mermaid) {
      final diagram = _parsedMermaid!;
      final accent = AppColors.accent(context);
      _ensureMermaidLayout(diagram, brightness, accent, locale, cjkFallback);
      final palette = _cachedPalette!;

      final Size diagramSize;
      final CustomPainter painter;
      if (diagram is MermaidFlowchartDiagram) {
        final layout = _cachedFlowLayout!;
        diagramSize = layout.size;
        painter = MermaidFlowchartPainter(
          layout: layout,
          palette: palette,
          direction: diagram.direction,
        );
      } else {
        final layout = _cachedSeqLayout!;
        diagramSize = layout.size;
        painter = MermaidSequencePainter(layout: layout, palette: palette);
      }

      return SelectionContainer.disabled(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onDoubleTap: () => _openFullscreen(context),
          child: Container(
            width: double.infinity,
            color: palette.canvasBg,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availWidth = constraints.maxWidth.isFinite
                    ? math.max(160.0, constraints.maxWidth)
                    : diagramSize.width;
                final fitW = availWidth / diagramSize.width;
                final fitH = _maxInlineHeight / diagramSize.height;
                final idealFit = math.min(1.0, math.min(fitW, fitH));

                if (idealFit >= _minAutoFitScale) {
                  final targetW = diagramSize.width * idealFit;
                  final targetH = diagramSize.height * idealFit;
                  return Center(
                    child: SizedBox(
                      width: targetW,
                      height: targetH,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: RepaintBoundary(
                          child: CustomPaint(
                            size: diagramSize,
                            painter: painter,
                          ),
                        ),
                      ),
                    ),
                  );
                }

                // 超大型图表保持可读最小缩放比并允许平滑横向滚动（避免被压成看不清的微缩图）
                final scaledW = diagramSize.width * _minAutoFitScale;
                final scaledH = diagramSize.height * _minAutoFitScale;
                final canvasWidget = SizedBox(
                  width: scaledW,
                  height: scaledH,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: diagramSize,
                        painter: painter,
                      ),
                    ),
                  ),
                );
                return ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: _maxInlineHeight,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: canvasWidget,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    // SVG 预览
    final svgData = _parsedSvg!;
    final canvasBg = _svgDarkBackdrop
        ? const Color(0xFF14161F)
        : const Color(0xFFFAFBFD);

    return SelectionContainer.disabled(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: () => _openFullscreen(context),
        child: Container(
          width: double.infinity,
          color: canvasBg,
          padding: const EdgeInsets.all(14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxW = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 360.0;
              final dims = _resolveSvgDisplaySize(
                svgData,
                maxWidth: maxW,
                maxHeight: 420.0,
              );
              return Center(
                child: SizedBox(
                  width: dims.width,
                  height: dims.height,
                  child: RepaintBoundary(
                    child: SvgPicture.string(
                      svgData.svg,
                      fit: BoxFit.contain,
                      placeholderBuilder: (_) => const Center(
                        child: AppLoadingIndicator(size: 16, strokeWidth: 2),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  static Size _resolveSvgDisplaySize(
    SanitizedSvgData data, {
    required double maxWidth,
    required double maxHeight,
  }) {
    final aspect = data.aspectRatio;
    if (data.width != null && data.height != null) {
      var w = data.width!;
      var h = data.height!;
      if (w > maxWidth) {
        final scale = maxWidth / w;
        w = maxWidth;
        h *= scale;
      }
      if (h > maxHeight) {
        final scale = maxHeight / h;
        h = maxHeight;
        w *= scale;
      }
      return Size(
        math.max(48.0, w),
        math.max(48.0, h),
      );
    }
    if (aspect != null) {
      var w = math.min(maxWidth, 360.0);
      var h = w / aspect;
      if (h > maxHeight) {
        h = maxHeight;
        w = h * aspect;
      }
      return Size(math.max(48.0, w), math.max(48.0, h));
    }
    return Size(math.min(maxWidth, 320.0), 220.0);
  }

  @override
  Widget build(BuildContext context) {
    _ensureParsed();
    final l10n = AppLocalizations.of(context)!;
    final brightness = widget.brightness;
    final locale = Localizations.maybeLocaleOf(context);
    final cjkFallback = cjkFontFallbackForLocale(locale);
    final isDark = brightness == Brightness.dark;
    final canPreview = _hasRenderablePreview;
    final showingPreview = canPreview && !_showSource;

    return AppSquircleClip(
      radius: AppRadius.md,
      child: DecoratedBox(
        decoration: AppShape.decoration(
          radius: AppRadius.md,
          color: isDark
              ? const Color(0xFF161822).withValues(alpha: 0.78)
              : const Color(0xFFFFFFFF).withValues(alpha: 0.74),
          side: BorderSide(
            color: isDark
                ? const Color(0xFFFFFFFF).withValues(alpha: 0.12)
                : const Color(0xFF000000).withValues(alpha: 0.08),
            width: 0.6,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 顶部工具栏：使用 SelectionContainer.disabled 彻底隔绝外层 SelectableRegion 抢占点击
            SelectionContainer.disabled(
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 5, 8, 5),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.hairline(context),
                      width: 0.5,
                    ),
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final showLabels = constraints.maxWidth >= 480;
                    return Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                _resolveHeaderIcon(),
                                size: 13.5,
                                color: AppColors.accent(context),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _resolveTitle(l10n),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption(
                                    context,
                                    color: AppColors.labelSecondary(context),
                                    tabularFigures: false,
                                  ).copyWith(fontWeight: FontWeight.w500),
                                ),
                              ),
                              if (canPreview && !widget.staticExport) ...[
                                const SizedBox(width: 8),
                                _buildModeToggle(l10n),
                              ],
                            ],
                          ),
                        ),
                        if (!widget.staticExport) ...[
                          const SizedBox(width: 6),
                          if (showingPreview &&
                              widget.kind == RichMediaKind.svg)
                            _buildHeaderAction(
                              icon: _svgDarkBackdrop
                                  ? CupertinoIcons.sun_max
                                  : CupertinoIcons.moon,
                              tooltip: _svgDarkBackdrop
                                  ? l10n.richMediaCanvasLight
                                  : l10n.richMediaCanvasDark,
                              onTap: () => setState(
                                () => _svgDarkBackdrop = !_svgDarkBackdrop,
                              ),
                            ),
                          if (showingPreview)
                            _buildHeaderAction(
                              icon:
                                  CupertinoIcons.arrow_up_left_arrow_down_right,
                              label: showLabels
                                  ? l10n.richMediaFullscreen
                                  : null,
                              tooltip: l10n.richMediaFullscreen,
                              onTap: () => _openFullscreen(context),
                            ),
                          _buildHeaderAction(
                            icon: _isCopied
                                ? CupertinoIcons.checkmark_alt
                                : CupertinoIcons.doc_on_clipboard,
                            label: showLabels
                                ? (_isCopied ? l10n.copied : l10n.copyCode)
                                : null,
                            tooltip: _isCopied ? l10n.copied : l10n.copyCode,
                            onTap: _copySource,
                            color: _isCopied ? AppColors.green(context) : null,
                          ),
                          _buildHeaderAction(
                            icon: CupertinoIcons.arrow_down_to_line,
                            label: showLabels ? l10n.downloadCode : null,
                            tooltip: l10n.downloadCode,
                            onTap: _downloadSource,
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
            if (showingPreview)
              _buildPreviewContent(context, brightness, locale, cjkFallback)
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: _buildCachedHighlightView(
                  brightness,
                  locale,
                  cjkFallback,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 富媒体全屏交互查看器（支持平移缩放、画布明暗切换、高清 PNG 导出与源码下载）。
class RichMediaFullscreenViewer extends StatefulWidget {
  const RichMediaFullscreenViewer({
    super.key,
    required this.kind,
    required this.codeContent,
    required this.language,
    this.mermaidDiagram,
    this.sanitizedSvg,
    this.initialSvgDarkBackdrop = false,
  });

  final RichMediaKind kind;
  final String codeContent;
  final String language;
  final MermaidDiagram? mermaidDiagram;
  final SanitizedSvgData? sanitizedSvg;
  final bool initialSvgDarkBackdrop;

  @override
  State<RichMediaFullscreenViewer> createState() =>
      _RichMediaFullscreenViewerState();
}

class _RichMediaFullscreenViewerState extends State<RichMediaFullscreenViewer> {
  final TransformationController _transformController =
      TransformationController();
  final GlobalKey _repaintKey = GlobalKey();
  late bool _svgDarkBackdrop = widget.initialSvgDarkBackdrop;
  bool _isExporting = false;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transformController.value = Matrix4.identity();
  }

  Future<void> _exportPng() async {
    if (_isExporting) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isExporting = true);
    try {
      final boundary =
          _repaintKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      try {
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) return;
        final pngBytes = byteData.buffer.asUint8List();
        final prefix = widget.kind == RichMediaKind.svg ? 'svg' : 'mermaid';
        final fileName =
            '${prefix}_${DateTime.now().millisecondsSinceEpoch}.png';
        final result = await saveExportBytes(
          fileName: fileName,
          bytes: pngBytes,
        );
        if (!mounted || result.isCancelled) return;
        showAppToast(
          context,
          message: l10n.exportSaved,
          tone: AppToastTone.success,
        );
      } finally {
        image.dispose();
      }
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.saveFailed,
        tone: AppToastTone.error,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  String _title(AppLocalizations l10n) {
    if (widget.kind == RichMediaKind.svg) {
      return l10n.richMediaSvgDiagram;
    }
    return switch (widget.mermaidDiagram?.kind) {
      MermaidDiagramKind.flowchart => l10n.richMediaMermaidFlowchart,
      MermaidDiagramKind.sequence => l10n.richMediaMermaidSequence,
      null => 'Mermaid',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = CupertinoTheme.brightnessOf(context);
    final locale = Localizations.maybeLocaleOf(context);
    final cjkFallback = cjkFontFallbackForLocale(locale);
    final accent = AppColors.accent(context);

    Widget content;
    Color surfaceBg;

    if (widget.kind == RichMediaKind.mermaid && widget.mermaidDiagram != null) {
      final diagram = widget.mermaidDiagram!;
      final palette = MermaidThemePalette.resolve(
        brightness: brightness,
        accent: accent,
        fontFallback: cjkFallback,
      );
      surfaceBg = palette.canvasBg;

      final Size size;
      final CustomPainter painter;
      if (diagram is MermaidFlowchartDiagram) {
        final layout = MermaidFlowchartLayout.compute(diagram, palette);
        size = layout.size;
        painter = MermaidFlowchartPainter(
          layout: layout,
          palette: palette,
          direction: diagram.direction,
        );
      } else {
        final layout = MermaidSequenceLayout.compute(
          diagram as MermaidSequenceDiagram,
          palette,
        );
        size = layout.size;
        painter = MermaidSequencePainter(layout: layout, palette: palette);
      }

      content = Container(
        color: surfaceBg,
        padding: const EdgeInsets.all(20),
        child: CustomPaint(size: size, painter: painter),
      );
    } else {
      final svgData = widget.sanitizedSvg;
      surfaceBg = _svgDarkBackdrop
          ? const Color(0xFF14161F)
          : const Color(0xFFFAFBFD);
      final screen = MediaQuery.sizeOf(context);
      final targetW = math.min(screen.width * 0.85, 720.0);
      final targetH = math.min(screen.height * 0.72, 640.0);
      final dims = svgData != null
          ? _RichMediaCodeBlockState._resolveSvgDisplaySize(
              svgData,
              maxWidth: targetW,
              maxHeight: targetH,
            )
          : const Size(320, 220);

      content = Container(
        color: surfaceBg,
        padding: const EdgeInsets.all(24),
        child: svgData == null
            ? const SizedBox.shrink()
            : SizedBox(
                width: dims.width,
                height: dims.height,
                child: SvgPicture.string(svgData.svg, fit: BoxFit.contain),
              ),
      );
    }

    return CupertinoPageScaffold(
      backgroundColor: surfaceBg,
      navigationBar: buildAppNavigationBar(
        context,
        middle: Text(_title(l10n)),
        leading: AppButton(
          icon: CupertinoIcons.xmark,
          iconSize: 16,
          compact: true,
          tintColor: AppColors.label(context),
          onPressed: () => Navigator.of(context).pop(),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.kind == RichMediaKind.svg)
              AppButton(
                icon: _svgDarkBackdrop
                    ? CupertinoIcons.sun_max
                    : CupertinoIcons.moon,
                iconSize: 16,
                compact: true,
                tintColor: AppColors.label(context),
                onPressed: () =>
                    setState(() => _svgDarkBackdrop = !_svgDarkBackdrop),
              ),
            AppButton(
              icon: CupertinoIcons.arrow_counterclockwise,
              iconSize: 15.5,
              compact: true,
              tintColor: AppColors.label(context),
              onPressed: _resetZoom,
            ),
            AppButton(
              icon: CupertinoIcons.arrow_down_to_line,
              iconSize: 16,
              compact: true,
              tintColor: AppColors.label(context),
              onPressed: _isExporting ? null : _exportPng,
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            return InteractiveViewer(
              transformationController: _transformController,
              boundaryMargin: const EdgeInsets.all(240),
              minScale: 0.25,
              maxScale: 6.0,
              child: SizedBox(
                width: viewport.maxWidth,
                height: viewport.maxHeight,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: RepaintBoundary(key: _repaintKey, child: content),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
