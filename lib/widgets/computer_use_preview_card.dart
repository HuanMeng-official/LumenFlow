import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PointerDeviceKind;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart'
    show PointerScrollEvent, PointerSignalEvent;
import 'package:flutter/services.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/message.dart';
import '../services/background_compute_worker.dart';
import '../utils/path_utils.dart';
import '../utils/platform_utils.dart';

/// 解析自单次 Computer Use 工具调用的可视化桌面帧。
class ComputerUsePreviewFrame {
  const ComputerUsePreviewFrame({
    required this.stepIndex,
    required this.toolCall,
    this.imageBase64 = '',
    this.imagePath,
    required this.mimeType,
    required this.action,
    required this.activeWindow,
    required this.imageWidth,
    required this.imageHeight,
    this.pointerX,
    this.pointerY,
    this.isClickAction = false,
    required this.arguments,
  });

  final int stepIndex;
  final MessageToolCall toolCall;
  final String imageBase64;
  final String? imagePath;
  final String mimeType;

  bool get hasDiskFile => imagePath != null && imagePath!.isNotEmpty;
  final String action;
  final String activeWindow;
  final int imageWidth;
  final int imageHeight;
  final int? pointerX;
  final int? pointerY;
  final bool isClickAction;
  final Map<String, dynamic> arguments;

  double get aspectRatio {
    if (imageWidth <= 0 || imageHeight <= 0) return 16 / 9;
    return (imageWidth / imageHeight).clamp(1.15, 2.4);
  }

  double? get normalizedPointerX {
    if (pointerX == null || imageWidth <= 0) return null;
    return (pointerX! / imageWidth).clamp(0.0, 1.0);
  }

  double? get normalizedPointerY {
    if (pointerY == null || imageHeight <= 0) return null;
    return (pointerY! / imageHeight).clamp(0.0, 1.0);
  }

  /// 从一条消息的 toolCalls 列表中提取全部含桌面截屏预览的帧。
  static List<ComputerUsePreviewFrame> extractFromToolCalls(
    List<MessageToolCall> toolCalls,
  ) {
    final frames = <ComputerUsePreviewFrame>[];
    for (var i = 0; i < toolCalls.length; i++) {
      final call = toolCalls[i];
      if (!call.hasPreviewImage) continue;

      Map<String, dynamic> meta = const {};
      final rawResult = call.result;
      if (rawResult != null && rawResult.trim().startsWith('{')) {
        try {
          final decoded = jsonDecode(rawResult);
          if (decoded is Map<String, dynamic>) meta = decoded;
        } catch (_) {}
      }

      Map<String, dynamic> args = const {};
      if (call.argumentsJson.trim().startsWith('{')) {
        try {
          final decoded = jsonDecode(call.argumentsJson);
          if (decoded is Map<String, dynamic>) args = decoded;
        } catch (_) {}
      }

      final action =
          meta['action']?.toString() ?? args['action']?.toString() ?? 'screenshot';
      final activeWindow = (meta['activeWindow']?.toString() ?? '').trim();
      final imageWidth = (meta['imageWidth'] as num?)?.toInt() ?? 1280;
      final imageHeight = (meta['imageHeight'] as num?)?.toInt() ?? 720;

      int? readInt(Map<String, dynamic> m, String key) {
        final v = m[key];
        if (v is num) return v.round();
        if (v is String) return int.tryParse(v.trim());
        return null;
      }

      final isClick = action.contains('click') || action == 'mouse_move';
      final pointerX =
          readInt(args, 'end_x') ??
          readInt(args, 'x') ??
          readInt(meta, 'cursorX');
      final pointerY =
          readInt(args, 'end_y') ??
          readInt(args, 'y') ??
          readInt(meta, 'cursorY');

      frames.add(
        ComputerUsePreviewFrame(
          stepIndex: i + 1,
          toolCall: call,
          imageBase64: call.previewImageBase64 ?? '',
          imagePath: call.previewImagePath,
          mimeType: call.previewMimeType ?? 'image/png',
          action: action,
          activeWindow: activeWindow,
          imageWidth: imageWidth,
          imageHeight: imageHeight,
          pointerX: pointerX,
          pointerY: pointerY,
          isClickAction: isClick,
          arguments: args,
        ),
      );
    }
    return frames;
  }

  /// 生成贴近自然语言的步骤说明（用于卡片底部字幕）。
  String buildCaption(AppLocalizations l10n) {
    final x = arguments['x'];
    final y = arguments['y'];
    switch (action) {
      case 'screenshot':
        return l10n.computerUseActionScreenshot;
      case 'left_click':
      case 'double_click':
      case 'triple_click':
      case 'right_click':
      case 'middle_click':
        return x != null && y != null
            ? '${l10n.computerUseActionClick} ($x, $y)'
            : l10n.computerUseActionClick;
      case 'left_click_drag':
        return l10n.computerUseActionDrag;
      case 'mouse_move':
        return x != null && y != null
            ? '${l10n.computerUseActionMove} ($x, $y)'
            : l10n.computerUseActionMove;
      case 'scroll':
        return l10n.computerUseActionScroll;
      case 'type_text':
        final rawText = (arguments['text']?.toString() ?? '').trim();
        if (rawText.isEmpty) return l10n.computerUseActionType;
        final chars = rawText.characters;
        final clipped = chars.length > 28
            ? '${chars.take(28)}…'
            : rawText;
        return '${l10n.computerUseActionType}「$clipped」';
      case 'key_press':
        final key = arguments['key']?.toString() ?? '';
        return key.isNotEmpty
            ? '${l10n.computerUseActionKey} $key'
            : l10n.computerUseActionKey;
      case 'hotkey':
        final rawKeys = arguments['keys'];
        if (rawKeys is List && rawKeys.isNotEmpty) {
          return '${l10n.computerUseActionHotkey} ${rawKeys.join(' + ')}';
        }
        return l10n.computerUseActionHotkey;
      case 'wait':
        return l10n.computerUseActionWait;
      default:
        return action;
    }
  }
}

/// 聊天消息内嵌的 Computer Use 实时桌面画面卡片（对齐 LumenFlow Liquid Glass 设计语言）。
class ComputerUsePreviewCard extends StatefulWidget {
  const ComputerUsePreviewCard({
    super.key,
    required this.frames,
    required this.isActive,
    this.onTakeControl,
  });

  final List<ComputerUsePreviewFrame> frames;
  final bool isActive;
  final VoidCallback? onTakeControl;

  @override
  State<ComputerUsePreviewCard> createState() => _ComputerUsePreviewCardState();
}

class _PreviewCardScrollBehavior extends CupertinoScrollBehavior {
  const _PreviewCardScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
  };
}

class _ComputerUsePreviewCardState extends State<ComputerUsePreviewCard> {
  static const int _syncDecodeMaxBase64Chars = 4096;
  static const int _sharedDecodedCacheLimit = 24;
  static final LinkedHashMap<String, Uint8List> _sharedDecodedCache =
      LinkedHashMap<String, Uint8List>();
  static final Map<String, Future<Uint8List?>> _inFlightDecodes =
      <String, Future<Uint8List?>>{};

  int _selectedIndex = 0;
  bool _followLatest = true;
  late PageController _pageController;
  Uint8List? _lastRenderedBytes;
  DateTime? _lastWheelStepAt;

  static String _cacheKeyFor(ComputerUsePreviewFrame frame) =>
      frame.hasDiskFile
          ? 'file:${frame.imagePath}'
          : '${frame.imageBase64.length}_${frame.imageBase64.hashCode}';

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.frames.isEmpty ? 0 : widget.frames.length - 1;
    _pageController = PageController(initialPage: _selectedIndex);
    _ensurePreviewsDirResolved();
    _prefetchAround(_selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ComputerUsePreviewCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.frames.isEmpty) {
      _selectedIndex = 0;
      return;
    }
    var targetIndex = _selectedIndex;
    if (_followLatest) {
      targetIndex = widget.frames.length - 1;
    } else if (_selectedIndex >= widget.frames.length) {
      targetIndex = widget.frames.length - 1;
    }
    if (targetIndex != _selectedIndex) {
      _selectedIndex = targetIndex;
      if (_pageController.hasClients) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_pageController.hasClients) return;
          final current = _pageController.page?.round();
          if (current != _selectedIndex &&
              _selectedIndex < widget.frames.length) {
            _pageController.jumpToPage(_selectedIndex);
          }
        });
      }
    }
    _prefetchAround(_selectedIndex);
  }

  void _storeDecoded(String key, Uint8List bytes) {
    _sharedDecodedCache.remove(key);
    if (_sharedDecodedCache.length >= _sharedDecodedCacheLimit) {
      _sharedDecodedCache.remove(_sharedDecodedCache.keys.first);
    }
    _sharedDecodedCache[key] = bytes;
  }

  void _prefetchAround(int centerIndex) {
    if (widget.frames.isEmpty) return;
    for (final offset in const [0, -1, 1]) {
      final idx = centerIndex + offset;
      if (idx < 0 || idx >= widget.frames.length) continue;
      _requestAsyncDecode(widget.frames[idx]);
    }
  }

  Future<Uint8List?> _requestAsyncDecode(ComputerUsePreviewFrame frame) {
    if (frame.hasDiskFile || frame.imageBase64.isEmpty) {
      return Future<Uint8List?>.value(null);
    }
    final key = _cacheKeyFor(frame);
    final cached = _sharedDecodedCache[key];
    if (cached != null) return Future<Uint8List?>.value(cached);
    if (frame.imageBase64.length <= _syncDecodeMaxBase64Chars) {
      return Future<Uint8List?>.value(_decodeFrame(frame));
    }
    final existing = _inFlightDecodes[key];
    if (existing != null) return existing;

    final future = BackgroundComputeWorker.instance
        .decodeBase64(frame.imageBase64)
        .then<Uint8List?>((bytes) {
          _storeDecoded(key, bytes);
          if (mounted) {
            setState(() {});
          }
          return bytes;
        })
        .catchError((Object _) => null)
        .whenComplete(() {
          _inFlightDecodes.remove(key);
        });
    _inFlightDecodes[key] = future;
    return future;
  }

  Uint8List? _decodeFrame(ComputerUsePreviewFrame frame) {
    if (frame.hasDiskFile || frame.imageBase64.isEmpty) return null;
    final key = _cacheKeyFor(frame);
    final cached = _sharedDecodedCache.remove(key);
    if (cached != null) {
      _sharedDecodedCache[key] = cached;
      return cached;
    }
    if (frame.imageBase64.length <= _syncDecodeMaxBase64Chars) {
      try {
        final bytes = base64Decode(frame.imageBase64);
        _storeDecoded(key, bytes);
        return bytes;
      } catch (_) {
        return null;
      }
    }
    // 大尺寸桌面截屏交由常驻后台 Worker Isolate 解码，彻底避免主线程掉帧。
    unawaited(_requestAsyncDecode(frame));
    return null;
  }

  String? _previewsDirPath;

  void _ensurePreviewsDirResolved() {
    if (_previewsDirPath != null) return;
    unawaited(
      PathUtils.getComputerUsePreviewsDirPath().then((dir) {
        if (!mounted || _previewsDirPath == dir) return;
        setState(() {
          _previewsDirPath = dir;
        });
      }).catchError((Object _) {}),
    );
  }

  bool _isSafePreviewPath(String? filePath) {
    if (filePath == null || filePath.trim().isEmpty) return false;
    final root = _previewsDirPath;
    if (root == null || root.isEmpty) return false;
    return PathUtils.isPathWithinDirectorySync(filePath, root);
  }

  Widget? _buildPreviewImage(
    ComputerUsePreviewFrame frame, {
    required int cacheWidth,
    Uint8List? fallbackBytes,
  }) {
    if (frame.hasDiskFile) {
      if (_previewsDirPath == null) {
        _ensurePreviewsDirResolved();
      } else if (_isSafePreviewPath(frame.imagePath)) {
        return Image.file(
          File(frame.imagePath!),
          fit: BoxFit.cover,
          cacheWidth: cacheWidth,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, error, stackTrace) {
            if (fallbackBytes != null) {
              return Image.memory(
                fallbackBytes,
                fit: BoxFit.cover,
                cacheWidth: cacheWidth,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
              );
            }
            return const Center(
              child: Icon(CupertinoIcons.photo, size: 22),
            );
          },
        );
      }
    }
    final resolvedBytes = _decodeFrame(frame) ?? fallbackBytes;
    if (resolvedBytes == null) return null;
    return Image.memory(
      resolvedBytes,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
    );
  }

  void _selectIndex(int next, {bool animate = true}) {
    if (next < 0 || next >= widget.frames.length) return;
    if (next != _selectedIndex) {
      setState(() {
        _selectedIndex = next;
        _followLatest = next == widget.frames.length - 1;
      });
    }
    if (_pageController.hasClients) {
      final current = _pageController.page?.round();
      if (current != next) {
        if (animate && !SwiftMotion.reduced(context)) {
          _pageController.animateToPage(
            next,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
          );
        } else {
          _pageController.jumpToPage(next);
        }
      }
    }
  }

  void _handleHorizontalWheel(PointerSignalEvent event) {
    if (widget.frames.length <= 1 || event is! PointerScrollEvent) return;
    final dx = event.scrollDelta.dx;
    final dy = event.scrollDelta.dy;
    // 仅处理横向滚轮/触控板横滑（或按住 Shift 的滚轮），绝不拦截纵向聊天列表滚动。
    final shiftPressed = HardwareKeyboard.instance.isShiftPressed;
    final delta = dx.abs() > dy.abs()
        ? dx
        : (shiftPressed && dy.abs() > 0 ? dy : 0.0);
    if (delta.abs() < 12) return;

    final now = DateTime.now();
    if (_lastWheelStepAt != null &&
        now.difference(_lastWheelStepAt!) < const Duration(milliseconds: 220)) {
      return;
    }
    _lastWheelStepAt = now;
    _selectIndex(_selectedIndex + (delta > 0 ? 1 : -1));
  }

  Future<void> _openExpandedViewer(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final isWide = useWideLayout(size);

    if (isWide) {
      await showSwiftModalWindow<void>(
        context: context,
        maxWidth: (size.width * 0.86).clamp(640.0, 1120.0),
        maxHeight: (size.height * 0.86).clamp(480.0, 780.0),
        showCloseButton: false,
        builder: (modalContext) => _ComputerUseExpandedViewer(
          frames: widget.frames,
          initialIndex: _selectedIndex,
          isActive: widget.isActive,
          onTakeControl: widget.onTakeControl,
          decodeFrame: _decodeFrame,
          decodeFrameAsync: _requestAsyncDecode,
          l10n: l10n,
          embeddedInModal: true,
        ),
      );
      return;
    }

    await Navigator.of(context).push<void>(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (routeContext) => _ComputerUseExpandedViewer(
          frames: widget.frames,
          initialIndex: _selectedIndex,
          isActive: widget.isActive,
          onTakeControl: widget.onTakeControl,
          decodeFrame: _decodeFrame,
          decodeFrameAsync: _requestAsyncDecode,
          l10n: l10n,
          embeddedInModal: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.frames.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final frame =
        widget.frames[_selectedIndex.clamp(0, widget.frames.length - 1)];
    final bytes = _decodeFrame(frame);
    if (bytes != null) {
      _lastRenderedBytes = bytes;
    }
    final displayBytes = bytes ?? _lastRenderedBytes;

    final isDark = SwiftColors.isDark(context);
    final label = SwiftColors.label(context);
    final muted = SwiftColors.labelSecondary(context);
    final accent = SwiftColors.accent(context);
    final titleText = frame.activeWindow.isNotEmpty
        ? frame.activeWindow
        : l10n.computerUsePreviewTitle;

    final previewCacheWidth =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(480, 1440);

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部窗口信息栏
          Row(
            children: [
              Expanded(
                child: SwiftPressable(
                  onPressed: () => _openExpandedViewer(context),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  radius: SwiftRadius.sm,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          CupertinoIcons.desktopcomputer,
                          size: 12.5,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          titleText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SwiftTypography.footnote(
                            context,
                            color: label,
                          ).copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        CupertinoIcons.chevron_right,
                        size: 13,
                        color: muted,
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.frames.length > 1) ...[
                const SizedBox(width: 6),
                _StepPager(
                  current: _selectedIndex + 1,
                  total: widget.frames.length,
                  onPrevious: _selectedIndex > 0
                      ? () => _selectIndex(_selectedIndex - 1)
                      : null,
                  onNext: _selectedIndex < widget.frames.length - 1
                      ? () => _selectIndex(_selectedIndex + 1)
                      : null,
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),

          // 圆角桌面实时预览画面卡片
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: AspectRatio(
              aspectRatio: frame.aspectRatio,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(SwiftRadius.lg),
                  border: Border.all(
                    color: isDark
                        ? CupertinoColors.white.withValues(alpha: 0.14)
                        : CupertinoColors.black.withValues(alpha: 0.08),
                    width: 0.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: CupertinoColors.black.withValues(
                        alpha: isDark ? 0.34 : 0.10,
                      ),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: SwiftSquircleClip(
                  radius: SwiftRadius.lg,
                  child: Listener(
                    onPointerSignal: _handleHorizontalWheel,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // 桌面画面（多帧时支持手势与鼠标横向滑动切帧，纵向滚动完全透传给聊天列表）
                        if (widget.frames.length > 1)
                          ScrollConfiguration(
                            behavior: const _PreviewCardScrollBehavior(),
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: widget.frames.length,
                              physics: const BouncingScrollPhysics(
                                parent: PageScrollPhysics(),
                              ),
                              onPageChanged: (index) {
                                if (index == _selectedIndex) return;
                                setState(() {
                                  _selectedIndex = index;
                                  _followLatest =
                                      index == widget.frames.length - 1;
                                });
                                _prefetchAround(index);
                              },
                              itemBuilder: (context, index) {
                                final pageFrame = widget.frames[index];
                                final pageImage = _buildPreviewImage(
                                  pageFrame,
                                  cacheWidth: previewCacheWidth,
                                  fallbackBytes: displayBytes,
                                );
                                if (pageImage == null) {
                                  return const Center(
                                    child: SwiftLoadingIndicator(size: 18),
                                  );
                                }
                                return Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    GestureDetector(
                                      behavior: HitTestBehavior.translucent,
                                      onTap: () => _openExpandedViewer(context),
                                      child: pageImage,
                                    ),
                                    if (pageFrame.normalizedPointerX != null &&
                                        pageFrame.normalizedPointerY != null)
                                      _PositionedCursorOverlay(
                                        normalizedX:
                                            pageFrame.normalizedPointerX!,
                                        normalizedY:
                                            pageFrame.normalizedPointerY!,
                                        accent: accent,
                                        isClick: pageFrame.isClickAction,
                                      ),
                                  ],
                                );
                              },
                            ),
                          )
                        else if (frame.hasDiskFile || displayBytes != null) ...[
                          Builder(
                            builder: (context) {
                              final singleImage = _buildPreviewImage(
                                frame,
                                cacheWidth: previewCacheWidth,
                                fallbackBytes: displayBytes,
                              );
                              if (singleImage == null) {
                                return const Center(
                                  child: SwiftLoadingIndicator(size: 18),
                                );
                              }
                              return GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () => _openExpandedViewer(context),
                                child: singleImage,
                              );
                            },
                          ),
                          if (frame.normalizedPointerX != null &&
                              frame.normalizedPointerY != null)
                            _PositionedCursorOverlay(
                              normalizedX: frame.normalizedPointerX!,
                              normalizedY: frame.normalizedPointerY!,
                              accent: accent,
                              isClick: frame.isClickAction,
                            ),
                        ] else
                          const Center(
                            child: SwiftLoadingIndicator(size: 18),
                          ),

                        // 左上角 Liquid Glass 展开按钮
                        Positioned(
                          top: 10,
                          left: 10,
                          child: SwiftMaterialSurface(
                            tier: SwiftMaterialTier.elevated,
                            radius: SwiftRadius.pill,
                            showBorder: true,
                            showShadow: true,
                            child: SwiftPressable(
                              onPressed: () => _openExpandedViewer(context),
                              radius: SwiftRadius.pill,
                              padding: const EdgeInsets.all(7),
                              child: Icon(
                                CupertinoIcons.arrow_up_left_arrow_down_right,
                                size: 13.5,
                                color: label,
                              ),
                            ),
                          ),
                        ),

                        // 底部居中「接管控制」Liquid Glass 悬浮胶囊按钮
                        if (widget.isActive && widget.onTakeControl != null)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 14,
                            child: Center(
                              child: _TakeControlGlassPill(
                                label: l10n.computerUseTakeControl,
                                onPressed: widget.onTakeControl!,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 底部步骤说明文字
          const SizedBox(height: 6),
          Text(
            frame.buildCaption(l10n),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: SwiftTypography.footnote(
              context,
              color: muted,
            ).copyWith(fontSize: 12.5),
          ),
          ],
        ),
      ),
    );
  }
}

class _PositionedCursorOverlay extends StatelessWidget {
  const _PositionedCursorOverlay({
    required this.normalizedX,
    required this.normalizedY,
    required this.accent,
    required this.isClick,
  });

  final double normalizedX;
  final double normalizedY;
  final Color accent;
  final bool isClick;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final px = normalizedX * constraints.maxWidth;
          final py = normalizedY * constraints.maxHeight;
          return Stack(
            children: [
              Positioned(
                left: (px - 18).clamp(
                  0.0,
                  (constraints.maxWidth - 36).clamp(0.0, double.infinity),
                ),
                top: (py - 18).clamp(
                  0.0,
                  (constraints.maxHeight - 36).clamp(0.0, double.infinity),
                ),
                child: _CursorReticleOverlay(
                  accent: accent,
                  isClick: isClick,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CursorReticleOverlay extends StatelessWidget {
  const _CursorReticleOverlay({
    required this.accent,
    required this.isClick,
  });

  final Color accent;
  final bool isClick;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isClick)
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.24),
                border: Border.all(
                  color: accent.withValues(alpha: 0.85),
                  width: 1.8,
                ),
              ),
            ),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CupertinoColors.black.withValues(alpha: 0.88),
              border: Border.all(
                color: CupertinoColors.white,
                width: 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: CupertinoColors.black.withValues(alpha: 0.35),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TakeControlGlassPill extends StatelessWidget {
  const _TakeControlGlassPill({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final accent = SwiftColors.accent(context);
    final isDark = SwiftColors.isDark(context);
    final fg = isDark ? CupertinoColors.white : SwiftColors.label(context);

    return SwiftMaterialSurface(
      tier: SwiftMaterialTier.elevated,
      radius: SwiftRadius.pill,
      showBorder: true,
      showShadow: true,
      child: SwiftPressable(
        onPressed: onPressed,
        radius: SwiftRadius.pill,
        backgroundColor: accent.withValues(alpha: isDark ? 0.28 : 0.16),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CupertinoIcons.hand_raised_fill,
              size: 14,
              color: isDark ? CupertinoColors.white : accent,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: SwiftTypography.footnote(
                context,
                color: fg,
              ).copyWith(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepPager extends StatelessWidget {
  const _StepPager({
    required this.current,
    required this.total,
    this.onPrevious,
    this.onNext,
  });

  final int current;
  final int total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final muted = SwiftColors.labelSecondary(context);
    final label = SwiftColors.label(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SwiftPressable(
          onPressed: onPrevious,
          radius: SwiftRadius.sm,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          child: Icon(
            CupertinoIcons.chevron_left,
            size: 13,
            color: onPrevious != null ? label : muted.withValues(alpha: 0.32),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            '$current/$total',
            style: SwiftTypography.caption(context, color: muted).copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SwiftPressable(
          onPressed: onNext,
          radius: SwiftRadius.sm,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          child: Icon(
            CupertinoIcons.chevron_right,
            size: 13,
            color: onNext != null ? label : muted.withValues(alpha: 0.32),
          ),
        ),
      ],
    );
  }
}

/*
 * 液态玻璃风格的 Computer Use 展开预览视图。
 *
 * 1. 桌面宽屏嵌入 showSwiftModalWindow 液态玻璃悬浮窗，带弹簧动效与键盘左右键/Esc 快捷操作；
 * 2. 移动端窄屏采用大气底纹 + 悬浮液态玻璃胶囊顶栏/底栏，与全应用视觉体系完全统一。
 */
class _ComputerUseExpandedViewer extends StatefulWidget {
  const _ComputerUseExpandedViewer({
    required this.frames,
    required this.initialIndex,
    required this.isActive,
    required this.decodeFrame,
    required this.decodeFrameAsync,
    required this.l10n,
    required this.embeddedInModal,
    this.onTakeControl,
  });

  final List<ComputerUsePreviewFrame> frames;
  final int initialIndex;
  final bool isActive;
  final Uint8List? Function(ComputerUsePreviewFrame) decodeFrame;
  final Future<Uint8List?> Function(ComputerUsePreviewFrame) decodeFrameAsync;
  final AppLocalizations l10n;
  final bool embeddedInModal;
  final VoidCallback? onTakeControl;

  @override
  State<_ComputerUseExpandedViewer> createState() =>
      _ComputerUseExpandedViewerState();
}

class _ComputerUseExpandedViewerState
    extends State<_ComputerUseExpandedViewer> {
  late int _index;
  final TransformationController _transformController =
      TransformationController();
  bool _isZoomed = false;
  DateTime? _lastWheelStepAt;
  String? _previewsDirPath;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.frames.length - 1);
    _transformController.addListener(_onTransformChanged);
    _ensureDecoded(_index);
    unawaited(
      PathUtils.getComputerUsePreviewsDirPath().then((dir) {
        if (!mounted || _previewsDirPath == dir) return;
        setState(() {
          _previewsDirPath = dir;
        });
      }).catchError((Object _) {}),
    );
  }

  bool _isSafeGalleryPreviewPath(String? filePath) {
    if (filePath == null || filePath.trim().isEmpty) return false;
    final root = _previewsDirPath;
    if (root == null || root.isEmpty) return false;
    return PathUtils.isPathWithinDirectorySync(filePath, root);
  }

  void _ensureDecoded(int index) {
    if (index < 0 || index >= widget.frames.length) return;
    final frame = widget.frames[index];
    if (widget.decodeFrame(frame) != null) return;
    unawaited(
      widget.decodeFrameAsync(frame).then((_) {
        if (mounted) setState(() {});
      }),
    );
  }

  @override
  void dispose() {
    _transformController.removeListener(_onTransformChanged);
    _transformController.dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    final zoomed = _transformController.value.getMaxScaleOnAxis() > 1.02;
    if (zoomed != _isZoomed && mounted) {
      setState(() => _isZoomed = zoomed);
    }
  }

  void _stepTo(int next) {
    if (next < 0 || next >= widget.frames.length) return;
    setState(() {
      _index = next;
      _isZoomed = false;
      _transformController.value = Matrix4.identity();
    });
    _ensureDecoded(next);
  }

  void _handleExpandedWheel(PointerSignalEvent event) {
    if (widget.frames.length <= 1 || _isZoomed || event is! PointerScrollEvent) {
      return;
    }
    final dx = event.scrollDelta.dx;
    final dy = event.scrollDelta.dy;
    final shiftPressed = HardwareKeyboard.instance.isShiftPressed;
    final delta = dx.abs() > dy.abs()
        ? dx
        : (shiftPressed && dy.abs() > 0 ? dy : 0.0);
    if (delta.abs() < 12) return;
    final now = DateTime.now();
    if (_lastWheelStepAt != null &&
        now.difference(_lastWheelStepAt!) < const Duration(milliseconds: 220)) {
      return;
    }
    _lastWheelStepAt = now;
    _stepTo(_index + (delta > 0 ? 1 : -1));
  }

  @override
  Widget build(BuildContext context) {
    final frame = widget.frames[_index];
    final bytes = widget.decodeFrame(frame);
    final isDark = SwiftColors.isDark(context);
    final label = SwiftColors.label(context);
    final muted = SwiftColors.labelSecondary(context);
    final accent = SwiftColors.accent(context);
    final title = frame.activeWindow.isNotEmpty
        ? frame.activeWindow
        : widget.l10n.computerUsePreviewTitle;

    final body = CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _stepTo(_index - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _stepTo(_index + 1),
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).maybePop(),
      },
      child: Focus(
        autofocus: true,
        child: Column(
          children: [
            // 顶部液态玻璃标题栏（无错位返回箭头，右置原生玻璃关闭按钮）
            Container(
              padding: EdgeInsets.fromLTRB(
                20,
                widget.embeddedInModal
                    ? 14
                    : MediaQuery.paddingOf(context).top + 10,
                16,
                12,
              ),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: SwiftColors.hairline(context),
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      CupertinoIcons.desktopcomputer,
                      size: 15,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SwiftTypography.headline(context),
                        ),
                        Text(
                          '${frame.imageWidth} × ${frame.imageHeight}',
                          style: SwiftTypography.caption(
                            context,
                            color: muted,
                          ).copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  SwiftButton(
                    icon: CupertinoIcons.xmark,
                    iconSize: 14.5,
                    compact: true,
                    style: SwiftButtonStyle.glass,
                    radius: SwiftRadius.pill,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),

            // 中央画面画布 + 底部悬浮液态玻璃控制胶囊
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // 柔和画布背景，衬托圆角屏幕截屏
                  Listener(
                    onPointerSignal: _handleExpandedWheel,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onHorizontalDragEnd:
                          widget.frames.length > 1 && !_isZoomed
                              ? (details) {
                                  final v = details.primaryVelocity ?? 0;
                                  if (v.abs() < 160) return;
                                  _stepTo(_index + (v < 0 ? 1 : -1));
                                }
                              : null,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 84),
                        child: Center(
                          child: (!frame.hasDiskFile && bytes == null)
                              ? const SizedBox.shrink()
                              : InteractiveViewer(
                                  transformationController:
                                      _transformController,
                                  panEnabled:
                                      _isZoomed || widget.frames.length <= 1,
                                  minScale: 0.85,
                                  maxScale: 4.0,
                                  boundaryMargin: const EdgeInsets.all(80),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    SwiftRadius.lg,
                                  ),
                                  border: Border.all(
                                    color: isDark
                                        ? CupertinoColors.white.withValues(
                                            alpha: 0.14,
                                          )
                                        : CupertinoColors.black.withValues(
                                            alpha: 0.08,
                                          ),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: CupertinoColors.black.withValues(
                                        alpha: isDark ? 0.36 : 0.14,
                                      ),
                                      blurRadius: 28,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: SwiftSquircleClip(
                                  radius: SwiftRadius.lg,
                                  child: AspectRatio(
                                    aspectRatio: frame.aspectRatio,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        if (frame.hasDiskFile &&
                                            _isSafeGalleryPreviewPath(
                                              frame.imagePath,
                                            ))
                                          Image.file(
                                            File(frame.imagePath!),
                                            fit: BoxFit.contain,
                                            gaplessPlayback: true,
                                            filterQuality: FilterQuality.high,
                                          )
                                        else if (bytes != null)
                                          Image.memory(
                                            bytes,
                                            fit: BoxFit.contain,
                                            gaplessPlayback: true,
                                            filterQuality: FilterQuality.high,
                                          )
                                        else
                                          const Center(
                                            child: Icon(
                                              CupertinoIcons.photo,
                                              size: 32,
                                            ),
                                          ),
                                        if (frame.normalizedPointerX != null &&
                                            frame.normalizedPointerY != null)
                                          _PositionedCursorOverlay(
                                            normalizedX:
                                                frame.normalizedPointerX!,
                                            normalizedY:
                                                frame.normalizedPointerY!,
                                            accent: accent,
                                            isClick: frame.isClickAction,
                                          ),
                                      ],
                                    ),
                                    ),
                                  ),
                                ),
                              ),
                        ),
                      ),
                    ),
                  ),

                  // 底部悬浮液态玻璃控制胶囊（步骤字幕 + 切步器 + 可选接管控制）
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: widget.embeddedInModal
                        ? 18
                        : MediaQuery.paddingOf(context).bottom + 16,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: SwiftMaterialSurface(
                          tier: SwiftMaterialTier.elevated,
                          radius: SwiftRadius.pill,
                          showBorder: true,
                          showShadow: true,
                          padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  frame.buildCaption(widget.l10n),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SwiftTypography.footnote(
                                    context,
                                    color: label,
                                  ).copyWith(fontWeight: FontWeight.w500),
                                ),
                              ),
                              if (widget.frames.length > 1) ...[
                                const SizedBox(width: 12),
                                _StepPager(
                                  current: _index + 1,
                                  total: widget.frames.length,
                                  onPrevious: _index > 0
                                      ? () => _stepTo(_index - 1)
                                      : null,
                                  onNext: _index < widget.frames.length - 1
                                      ? () => _stepTo(_index + 1)
                                      : null,
                                ),
                              ],
                              if (widget.isActive &&
                                  widget.onTakeControl != null) ...[
                                const SizedBox(width: 10),
                                SwiftButton(
                                  label: widget.l10n.computerUseTakeControl,
                                  icon: CupertinoIcons.hand_raised_fill,
                                  iconSize: 13,
                                  compact: true,
                                  style: SwiftButtonStyle.filled,
                                  radius: SwiftRadius.pill,
                                  onPressed: () {
                                    widget.onTakeControl!();
                                    Navigator.of(context).maybePop();
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (widget.embeddedInModal) {
      return body;
    }

    return CupertinoPageScaffold(
      backgroundColor: SwiftColors.groupedCanvas(context),
      child: DecoratedBox(
        decoration: SwiftColors.atmosphericDecoration(context),
        child: body,
      ),
    );
  }
}
