import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:url_launcher/url_launcher.dart';

import '../ai/providers/markdown_image_stream_extractor.dart'
    show detectRasterImageMimeType;
import 'svg_sanitizer.dart';

final RegExp _invalidHostCharsPattern = RegExp(r'[\s*<>"`{}|\\^]');

/// 仅放行允许外部打开的安全协议（防止 AI 输出 file://、javascript: 等危险链接）。
Uri? parseSafeExternalUri(String? rawHref) {
  final trimmed = rawHref?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  final uri = Uri.tryParse(trimmed);
  if (uri == null || !uri.hasScheme) return null;
  final scheme = uri.scheme.toLowerCase();
  if (scheme == 'http' || scheme == 'https') {
    if (uri.host.isEmpty || _invalidHostCharsPattern.hasMatch(uri.host)) {
      return null;
    }
    return uri;
  }
  if (scheme == 'mailto') {
    return uri.path.trim().isNotEmpty ? uri : null;
  }
  return null;
}

/// 通过系统默认浏览器或邮件应用打开 Markdown 中的外部安全链接。
Future<bool> launchExternalMarkdownLink(String? rawHref) async {
  final uri = parseSafeExternalUri(rawHref);
  if (uri == null) return false;
  try {
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (launched) return true;
    return await launchUrl(uri, mode: LaunchMode.platformDefault);
  } catch (_) {
    return false;
  }
}

/// 适配中文与加粗或标点混排的 GFM 扩展集。
///
/// 替换 markdown 默认的 AutolinkExtensionSyntax：原版按 ASCII 空白截断，
/// 遇到被星号加粗包裹的网址后紧接中文标点时，会把星号与后续中文吞进 URL，
/// 既破坏加粗渲染又导致 href 含非法字符无法打开。
final md.ExtensionSet cjkSafeMarkdownExtensionSet = md.ExtensionSet(
  md.ExtensionSet.gitHubFlavored.blockSyntaxes,
  List<md.InlineSyntax>.unmodifiable(<md.InlineSyntax>[
    md.InlineHtmlSyntax(),
    md.StrikethroughSyntax(),
    _CjkSafeAutolinkSyntax(),
  ]),
);

/// 预处理后的 Markdown 与公式表。
class MarkdownMathData {
  const MarkdownMathData({
    required this.markdown,
    required this.inlineMath,
    required this.blockMath,
  });

  final String markdown;
  final Map<int, String> inlineMath;
  final Map<int, String> blockMath;
}

final RegExp _inlineMathPattern = RegExp(
  r'(?<!\\)\$(?!\$|\s)([^\n$]+?)(?<!\\|\s)\$(?!\$|[0-9])',
);

final LinkedHashMap<String, MarkdownMathData> _mathPrepCache =
    LinkedHashMap<String, MarkdownMathData>();
const int _mathPrepCacheMaxEntries = 96;

/// 把 $...$ / $$...$$ 替换成占位符，代码围栏（含 4 反引号、缩进围栏、流式未闭合围栏）和行内代码里的内容不动。
MarkdownMathData prepareMarkdownMath(String markdown) {
  // 绝大多数消息不含 $ 公式定界符，直接走 O(1) 零正则快路径。
  if (!markdown.contains(r'$')) {
    return MarkdownMathData(
      markdown: markdown,
      inlineMath: const {},
      blockMath: const {},
    );
  }

  final cached = _mathPrepCache.remove(markdown);
  if (cached != null) {
    _mathPrepCache[markdown] = cached;
    return cached;
  }

  final inlineMath = <int, String>{};
  final blockMath = <int, String>{};
  final buffer = StringBuffer();
  final plainSegment = StringBuffer();

  final lines = markdown.split('\n');
  String? activeFenceChar;
  var activeFenceLen = 0;

  void flushPlain() {
    if (plainSegment.isEmpty) return;
    buffer.write(_processNonCode(plainSegment.toString(), inlineMath, blockMath));
    plainSegment.clear();
  }

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final suffix = i + 1 < lines.length ? '\n' : '';

    if (activeFenceChar != null) {
      buffer.write(line);
      buffer.write(suffix);
      final fenceMatch = _fenceOpenPattern.firstMatch(line);
      if (fenceMatch != null) {
        final marker = fenceMatch.group(1)!;
        final rest = line.substring(fenceMatch.end).trim();
        if (marker[0] == activeFenceChar &&
            marker.length >= activeFenceLen &&
            rest.isEmpty) {
          activeFenceChar = null;
          activeFenceLen = 0;
        }
      }
      continue;
    }

    final fenceMatch = _fenceOpenPattern.firstMatch(line);
    if (fenceMatch != null) {
      final marker = fenceMatch.group(1)!;
      // CommonMark：反引号围栏的 info string 中不能再包含反引号（否则只是行内代码）。
      final infoRest = line.substring(fenceMatch.end);
      final isBacktickFenceWithTicksInInfo =
          marker[0] == '`' && infoRest.contains('`');
      if (!isBacktickFenceWithTicksInInfo) {
        flushPlain();
        activeFenceChar = marker[0];
        activeFenceLen = marker.length;
        buffer.write(line);
        buffer.write(suffix);
        continue;
      }
    }

    plainSegment.write(line);
    plainSegment.write(suffix);
  }
  flushPlain();

  final prepared = MarkdownMathData(
    markdown: buffer.toString(),
    inlineMath: inlineMath,
    blockMath: blockMath,
  );
  if (_mathPrepCache.length >= _mathPrepCacheMaxEntries) {
    _mathPrepCache.remove(_mathPrepCache.keys.first);
  }
  _mathPrepCache[markdown] = prepared;
  return prepared;
}

String _processNonCode(
  String text,
  Map<int, String> inlineMath,
  Map<int, String> blockMath,
) {
  if (!text.contains('`')) {
    return _processMath(text, inlineMath, blockMath);
  }
  // 遵循 CommonMark 行内代码规范：用相同长度的反引号串配对闭合，避免多反引号或未闭合反引号错位。
  final out = StringBuffer();
  var index = 0;
  var plainStart = 0;
  while (index < text.length) {
    if (text.codeUnitAt(index) != 0x60 /* ` */) {
      index++;
      continue;
    }
    var runEnd = index;
    while (runEnd < text.length && text.codeUnitAt(runEnd) == 0x60) {
      runEnd++;
    }
    final tickLen = runEnd - index;
    var search = runEnd;
    var closingStart = -1;
    while (search < text.length) {
      if (text.codeUnitAt(search) != 0x60) {
        search++;
        continue;
      }
      var closeEnd = search;
      while (closeEnd < text.length && text.codeUnitAt(closeEnd) == 0x60) {
        closeEnd++;
      }
      if (closeEnd - search == tickLen) {
        closingStart = search;
        search = closeEnd;
        break;
      }
      search = closeEnd;
    }

    if (closingStart != -1) {
      if (index > plainStart) {
        out.write(
          _processMath(
            text.substring(plainStart, index),
            inlineMath,
            blockMath,
          ),
        );
      }
      out.write(text.substring(index, search));
      index = search;
      plainStart = search;
    } else {
      index = runEnd;
    }
  }
  if (plainStart < text.length) {
    out.write(
      _processMath(text.substring(plainStart), inlineMath, blockMath),
    );
  }
  return out.toString();
}

bool _isEscapedAt(String text, int index) {
  var backslashes = 0;
  var pos = index - 1;
  while (pos >= 0 && text.codeUnitAt(pos) == 0x5C /* \ */) {
    backslashes++;
    pos--;
  }
  return backslashes.isOdd;
}

String _replaceBlockMath(String text, Map<int, String> blockMath) {
  if (!text.contains(r'$$')) return text;
  final out = StringBuffer();
  var cursor = 0;
  while (cursor < text.length) {
    final open = text.indexOf(r'$$', cursor);
    if (open == -1) {
      out.write(text.substring(cursor));
      break;
    }
    if (_isEscapedAt(text, open)) {
      out.write(text.substring(cursor, open + 2));
      cursor = open + 2;
      continue;
    }

    var search = open + 2;
    var close = -1;
    while (search < text.length) {
      final candidate = text.indexOf(r'$$', search);
      if (candidate == -1) break;
      // 正确统计前导反斜杠奇偶性，允许矩阵末尾 `\\$$` 正常闭合。
      if (!_isEscapedAt(text, candidate)) {
        close = candidate;
        break;
      }
      search = candidate + 2;
    }

    if (close == -1) {
      out.write(text.substring(cursor));
      break;
    }

    out.write(text.substring(cursor, open));
    final rawInner = text.substring(open + 2, close);
    // 检查是否位于引用块（> $$ ...）内，剥离每行前导 `> ` 再交给 KaTeX。
    final lineStart = text.lastIndexOf('\n', open - 1) + 1;
    final linePrefix = text.substring(lineStart, open);
    final quotePrefixMatch = RegExp(r'^(\s*(?:>\s?)+)').firstMatch(linePrefix);
    final cleanedInner = quotePrefixMatch != null
        ? rawInner
              .split('\n')
              .map((l) => l.replaceFirst(RegExp(r'^\s*(?:>\s?)+'), ''))
              .join('\n')
              .trim()
        : rawInner.trim();

    if (cleanedInner.isEmpty) {
      out.write(text.substring(open, close + 2));
    } else {
      final index = blockMath.length;
      blockMath[index] = cleanedInner;
      if (quotePrefixMatch != null) {
        final qp = quotePrefixMatch.group(1)!;
        out.write('\n$qp\n$qp@@LFMBLOCK$index@@\n$qp\n');
      } else {
        out.write('\n\n@@LFMBLOCK$index@@\n\n');
      }
    }
    cursor = close + 2;
  }
  return out.toString();
}

String _processMath(
  String text,
  Map<int, String> inlineMath,
  Map<int, String> blockMath,
) {
  var result = _replaceBlockMath(text, blockMath);
  result = result.replaceAllMapped(_inlineMathPattern, (match) {
    if (_isEscapedAt(result, match.start)) return match.group(0)!;
    final tex = match.group(1)!.trim();
    if (tex.isEmpty) return match.group(0)!;
    final index = inlineMath.length;
    inlineMath[index] = tex;
    return '@@LFMATH$index@@';
  });
  return result;
}

List<md.InlineSyntax> mathInlineSyntaxes(MarkdownMathData data) {
  return [_MathInlineSyntax(data.inlineMath)];
}

List<md.BlockSyntax> mathBlockSyntaxes(MarkdownMathData data) {
  return [_MathBlockSyntax(data.blockMath)];
}

/// 供 MarkdownBody 使用的公式 builders。
Map<String, MarkdownElementBuilder> mathMarkdownBuilders() {
  return {
    'mathinline': _MathElementBuilder(block: false),
    'mathblock': _MathElementBuilder(block: true),
  };
}

final RegExp _referenceLinkDefPattern = RegExp(
  r'^\s{0,3}\[[^\]]+\]:\s*\S',
  multiLine: true,
);
final RegExp _fenceOpenPattern = RegExp(r'^\s{0,3}(`{3,}|~{3,})');
final RegExp _orderedListPattern = RegExp(r'^\s{0,3}\d+[.)]\s');

/// 将长 Markdown 按安全块边界拆分为前缀稳定的增量块，供流式输出复用已定稿段落。
///
/// 安全约束：
/// 1. 短文本（少于 600 字）或包含引用式链接定义时不拆分；
/// 2. 绝不在未闭合的代码围栏或未闭合的块级公式内部拆分；
/// 3. 绝不在缩进续行或连续有序列表项之间拆分，避免编号重置或破坏列表结构；
/// 4. 前缀稳定性：每个已提交块仅由其自身及紧随其后的首行决定，末尾继续追加流式文本时
///    已定稿前缀块的字符串保持完全不变，从而使缓存 Widget 100% 命中（O(1) 刷新）。
List<String> splitMarkdownIntoIncrementalBlocks(
  String markdown, {
  int minChunkChars = 480,
}) {
  if (markdown.length < 600) {
    return <String>[markdown];
  }
  if (_referenceLinkDefPattern.hasMatch(markdown)) {
    return <String>[markdown];
  }

  final lines = markdown.split('\n');
  if (lines.length < 4) {
    return <String>[markdown];
  }

  // 预先定位每个索引之后的下一条非空行索引，便于 O(1) 前瞻。
  final nextNonBlank = List<int>.filled(lines.length, -1);
  var lastSeenNonBlank = -1;
  for (var i = lines.length - 1; i >= 0; i--) {
    nextNonBlank[i] = lastSeenNonBlank;
    if (lines[i].trim().isNotEmpty) {
      lastSeenNonBlank = i;
    }
  }

  final chunks = <String>[];
  final buffer = StringBuffer();
  String? activeFenceChar;
  var activeFenceLen = 0;
  var inMathBlock = false;
  var inSvgBlock = false;
  var justClosedFence = false;
  var lastNonBlankWasOrderedList = false;

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final trimmed = line.trim();

    if (activeFenceChar != null) {
      if (buffer.isNotEmpty) buffer.write('\n');
      buffer.write(line);
      // 检查是否为合法的代码围栏闭合行。
      final fenceMatch = _fenceOpenPattern.firstMatch(line);
      if (fenceMatch != null) {
        final marker = fenceMatch.group(1)!;
        final rest = line.substring(fenceMatch.end).trim();
        if (marker[0] == activeFenceChar &&
            marker.length >= activeFenceLen &&
            rest.isEmpty) {
          activeFenceChar = null;
          activeFenceLen = 0;
          justClosedFence = true;
        }
      }
      continue;
    }

    // 检查是否进入代码围栏（不在 $$ 公式块内时）。
    if (!inMathBlock) {
      final fenceMatch = _fenceOpenPattern.firstMatch(line);
      if (fenceMatch != null) {
        final marker = fenceMatch.group(1)!;
        if (buffer.isNotEmpty) buffer.write('\n');
        buffer.write(line);
        activeFenceChar = marker[0];
        activeFenceLen = marker.length;
        justClosedFence = false;
        lastNonBlankWasOrderedList = false;
        continue;
      }
    }

    // 追踪独立或未闭合的 $$ 公式块。
    if (!inSvgBlock && trimmed.contains(r'$$')) {
      final count = _countUnescapedDoubleDollar(trimmed);
      if (count.isOdd) {
        inMathBlock = !inMathBlock;
      }
    }

    // 追踪独立的多行 <svg ...>...</svg> 块，防止内部空行将其截断。
    if (!inMathBlock) {
      final lowerTrimmed = trimmed.toLowerCase();
      if (!inSvgBlock && _svgBlockStartPattern.hasMatch(trimmed)) {
        if (!lowerTrimmed.contains('</svg>')) {
          inSvgBlock = true;
        }
      } else if (inSvgBlock && lowerTrimmed.contains('</svg>')) {
        inSvgBlock = false;
      }
    }

    if (trimmed.isEmpty) {
      if (inMathBlock || inSvgBlock) {
        if (buffer.isNotEmpty) buffer.write('\n');
        buffer.write(line);
        continue;
      }

      final nextIdx = nextNonBlank[i];
      final hasFollowingBlock = nextIdx != -1;
      if (hasFollowingBlock &&
          (buffer.length >= minChunkChars || justClosedFence)) {
        final nextLine = lines[nextIdx];
        final nextIsIndented =
            nextLine.startsWith('  ') || nextLine.startsWith('\t');
        final nextContinuesOrderedList =
            lastNonBlankWasOrderedList && _orderedListPattern.hasMatch(nextLine);
        if (!nextIsIndented && !nextContinuesOrderedList) {
          final settled = buffer.toString().trimRight();
          if (settled.isNotEmpty) {
            chunks.add(settled);
            buffer.clear();
            justClosedFence = false;
            lastNonBlankWasOrderedList = false;
            // 跳过连续空行，下一个非空行将开启新块。
            while (i + 1 < lines.length && lines[i + 1].trim().isEmpty) {
              i++;
            }
            continue;
          }
        }
      }

      if (buffer.isNotEmpty) buffer.write('\n');
      buffer.write(line);
      continue;
    }

    if (buffer.isNotEmpty) buffer.write('\n');
    buffer.write(line);
    justClosedFence = false;
    lastNonBlankWasOrderedList = _orderedListPattern.hasMatch(line);
  }

  final tail = buffer.toString().trimRight();
  if (tail.isNotEmpty) {
    chunks.add(tail);
  }
  return chunks.isEmpty ? <String>[markdown] : chunks;
}

int _countUnescapedDoubleDollar(String line) {
  var count = 0;
  var i = 0;
  while (i < line.length) {
    final ch = line.codeUnitAt(i);
    // 跳过行内反引号代码段（如 `$$`），避免正文中的代码字面量误翻转块级公式状态。
    if (ch == 0x60 /* ` */) {
      var runEnd = i;
      while (runEnd < line.length && line.codeUnitAt(runEnd) == 0x60) {
        runEnd++;
      }
      final tickLen = runEnd - i;
      var search = runEnd;
      var closed = false;
      while (search < line.length) {
        if (line.codeUnitAt(search) != 0x60) {
          search++;
          continue;
        }
        var closeEnd = search;
        while (closeEnd < line.length && line.codeUnitAt(closeEnd) == 0x60) {
          closeEnd++;
        }
        if (closeEnd - search == tickLen) {
          i = closeEnd;
          closed = true;
          break;
        }
        search = closeEnd;
      }
      if (!closed) {
        i = runEnd;
      }
      continue;
    }
    if (ch == 0x5C /* \ */) {
      i += 2;
      continue;
    }
    if (ch == 0x24 /* $ */ &&
        i + 1 < line.length &&
        line.codeUnitAt(i + 1) == 0x24 /* $ */) {
      count++;
      i += 2;
      continue;
    }
    i++;
  }
  return count;
}

/// 渲染带公式的 Markdown，长正文自动启用前缀稳定的增量分块缓存以将流式刷新降至 O(1)。
class MathMarkdownBody extends StatelessWidget {
  const MathMarkdownBody({
    super.key,
    required this.data,
    this.builders = const {},
    this.styleSheet,
    this.clearCodeBlockWrapper = true,
    this.onTapLink,
    this.incrementalBlocks = true,
    this.softLineBreak = true,
  });

  final String data;
  final Map<String, MarkdownElementBuilder> builders;
  final MarkdownStyleSheet? styleSheet;
  final MarkdownTapLinkCallback? onTapLink;

  /// 是否启用长文本增量分块缓存（流式长回复时已定稿前缀块零重建）。
  final bool incrementalBlocks;

  /// 是否将段落内的单个换行符 `\n` 直接渲染为换行（聊天场景默认开启）。
  final bool softLineBreak;

  /// 是否清掉 MarkdownBody 给 pre 自动加的背景和内边距。
  ///
  /// 聊天消息由自定义 CodeBlockBuilder 渲染代码块，需要清掉；只读预览
  /// 直接使用样式表时则应保留，否则代码块会失去背景。
  final bool clearCodeBlockWrapper;

  @override
  Widget build(BuildContext context) {
    final baseStyleSheet = styleSheet ?? MarkdownStyleSheet();
    final effectiveStyleSheet = clearCodeBlockWrapper
        ? baseStyleSheet.copyWith(
            codeblockDecoration: const BoxDecoration(),
            codeblockPadding: EdgeInsets.zero,
          )
        : baseStyleSheet;

    if (incrementalBlocks) {
      final chunks = splitMarkdownIntoIncrementalBlocks(data);
      if (chunks.length > 1) {
        final blockSpacing = effectiveStyleSheet.blockSpacing ?? 8.0;
        final children = <Widget>[];
        for (var i = 0; i < chunks.length; i++) {
          if (i > 0 && blockSpacing > 0) {
            children.add(SizedBox(height: blockSpacing));
          }
          children.add(
            _CachedMarkdownBlock(
              key: ValueKey<int>(i),
              data: chunks[i],
              builders: builders,
              styleSheet: effectiveStyleSheet,
              onTapLink: onTapLink,
              softLineBreak: softLineBreak,
            ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        );
      }
    }

    return _buildSingleMarkdownBody(
      data: data,
      builders: builders,
      effectiveStyleSheet: effectiveStyleSheet,
      onTapLink: onTapLink,
      softLineBreak: softLineBreak,
    );
  }
}

const int _maxInlineMarkdownDataImageBytes = 4 * 1024 * 1024;

Widget _buildSafeMarkdownImage(Uri uri, String? title, String? rawAlt) {
  final scheme = uri.scheme.toLowerCase();
  final alt = (rawAlt ?? title ?? '').trim();

  // 1. 内联 data:image/*（放行合法栅格图与经 SvgSanitizer 清洗的 SVG，严格限制体积防 OOM/XSS）。
  if (scheme == 'data') {
    final data = uri.data;
    final mime = data?.mimeType.toLowerCase() ?? '';
    if (data != null && mime == 'image/svg+xml') {
      const maxEncodedSvgChars = (SvgSanitizer.maxSvgBytes * 4) ~/ 3 + 256;
      if (data.contentText.length <= maxEncodedSvgChars) {
        try {
          final bytes = data.contentAsBytes();
          if (bytes.isNotEmpty && bytes.length <= SvgSanitizer.maxSvgBytes) {
            final rawSvg = utf8.decode(bytes, allowMalformed: true);
            final sanitized = SvgSanitizer.sanitize(rawSvg);
            if (sanitized != null) {
              return _buildSanitizedSvgWidget(sanitized);
            }
          }
        } catch (_) {}
      }
      return const SizedBox.shrink();
    }
    if (data != null && mime.startsWith('image/')) {
      // 解码前先校验原始编码长度，避免对超大 data URI 做无效内存分配。
      const maxEncodedChars = (_maxInlineMarkdownDataImageBytes * 4) ~/ 3 + 256;
      if (data.contentText.length <= maxEncodedChars) {
        try {
          final bytes = data.contentAsBytes();
          if (bytes.isNotEmpty &&
              bytes.length <= _maxInlineMarkdownDataImageBytes &&
              detectRasterImageMimeType(bytes) != null) {
            return Image.memory(
              bytes,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            );
          }
        } catch (_) {}
      }
    }
    return const SizedBox.shrink();
  }

  // 2. 远程 http(s) 图片：禁止零点击自动发起 Image.network（阻断提示词注入数据外泄与盲 SSRF），
  //    改为可点击外链占位，由用户显式点击后再经 parseSafeExternalUri 打开。
  if (scheme == 'http' || scheme == 'https') {
    final safeUri = parseSafeExternalUri(uri.toString());
    if (safeUri == null) return const SizedBox.shrink();
    final label = alt.isNotEmpty ? '$alt (${safeUri.host})' : safeUri.host;
    return GestureDetector(
      onTap: () => unawaited(launchExternalMarkdownLink(safeUri.toString())),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0x14888888),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0x33888888), width: 0.75),
        ),
        child: Text(
          '[$label]',
          style: const TextStyle(
            fontSize: 13,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }

  // 3. 严禁自动加载 file://、resource:、smb:// 或任意本地路径，防止本地图片读取与 Windows UNC NTLM 泄露。
  return const SizedBox.shrink();
}

Widget _buildSanitizedSvgWidget(SanitizedSvgData sanitized) {
  final targetW = (sanitized.width ?? 280.0).clamp(48.0, 360.0);
  final targetH = sanitized.height != null
      ? sanitized.height!.clamp(48.0, 320.0)
      : (sanitized.aspectRatio != null
            ? (targetW / sanitized.aspectRatio!).clamp(48.0, 320.0)
            : 200.0);
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 6),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFBFD),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0x1F000000), width: 0.6),
    ),
    child: SizedBox(
      width: targetW,
      height: targetH,
      child: SvgPicture.string(sanitized.svg, fit: BoxFit.contain),
    ),
  );
}

final RegExp _svgBlockStartPattern = RegExp(
  r'^\s*(?:<\?xml[^?]*\?>\s*)?<svg(?:\s|>|/)',
  caseSensitive: false,
);

Widget _buildSingleMarkdownBody({
  required String data,
  required Map<String, MarkdownElementBuilder> builders,
  required MarkdownStyleSheet effectiveStyleSheet,
  required MarkdownTapLinkCallback? onTapLink,
  required bool softLineBreak,
}) {
  final math = prepareMarkdownMath(data);
  final hasMath = math.inlineMath.isNotEmpty || math.blockMath.isNotEmpty;
  final hasRawSvg = data.contains('<svg') || data.contains('<SVG');

  final blockSyntaxes = <md.BlockSyntax>[
    if (hasMath) ...mathBlockSyntaxes(math),
    if (hasRawSvg) _SvgBlockSyntax(),
  ];
  final effectiveBuilders = <String, MarkdownElementBuilder>{
    if (hasRawSvg) 'svgblock': _SvgBlockBuilder(),
    ...builders,
    if (hasMath) ...mathMarkdownBuilders(),
  };

  return MarkdownBody(
    data: math.markdown,
    extensionSet: cjkSafeMarkdownExtensionSet,
    inlineSyntaxes: hasMath ? mathInlineSyntaxes(math) : const [],
    blockSyntaxes: blockSyntaxes,
    builders: effectiveBuilders,
    imageBuilder: _buildSafeMarkdownImage,
    styleSheet: effectiveStyleSheet,
    softLineBreak: softLineBreak,
    onTapLink:
        onTapLink ??
        (text, href, title) {
          unawaited(launchExternalMarkdownLink(href ?? text));
        },
  );
}

// 缓存已定稿的单个 Markdown 块子树：只要文本、样式表与环境未变，跳过 AST 解析与重排。
class _CachedMarkdownBlock extends StatefulWidget {
  const _CachedMarkdownBlock({
    super.key,
    required this.data,
    required this.builders,
    required this.styleSheet,
    required this.onTapLink,
    required this.softLineBreak,
  });

  final String data;
  final Map<String, MarkdownElementBuilder> builders;
  final MarkdownStyleSheet styleSheet;
  final MarkdownTapLinkCallback? onTapLink;
  final bool softLineBreak;

  @override
  State<_CachedMarkdownBlock> createState() => _CachedMarkdownBlockState();
}

class _CachedMarkdownBlockState extends State<_CachedMarkdownBlock> {
  String? _cachedData;
  MarkdownStyleSheet? _cachedStyleSheet;
  TextStyle? _cachedDefaultTextStyle;
  Locale? _cachedLocale;
  Brightness? _cachedBrightness;
  MarkdownTapLinkCallback? _cachedOnTapLink;
  bool? _cachedSoftLineBreak;
  int _cachedBuilderKeysHash = 0;
  Widget? _cachedChild;

  @override
  Widget build(BuildContext context) {
    final defaultTextStyle = DefaultTextStyle.of(context).style;
    final locale = Localizations.maybeLocaleOf(context);
    final brightness = MediaQuery.maybePlatformBrightnessOf(context);
    final builderKeysHash = Object.hashAll(widget.builders.keys);

    final canReuse =
        _cachedChild != null &&
        _cachedData == widget.data &&
        _cachedStyleSheet == widget.styleSheet &&
        _cachedDefaultTextStyle == defaultTextStyle &&
        _cachedLocale == locale &&
        _cachedBrightness == brightness &&
        _cachedOnTapLink == widget.onTapLink &&
        _cachedSoftLineBreak == widget.softLineBreak &&
        _cachedBuilderKeysHash == builderKeysHash;

    if (canReuse) {
      return _cachedChild!;
    }

    _cachedData = widget.data;
    _cachedStyleSheet = widget.styleSheet;
    _cachedDefaultTextStyle = defaultTextStyle;
    _cachedLocale = locale;
    _cachedBrightness = brightness;
    _cachedOnTapLink = widget.onTapLink;
    _cachedSoftLineBreak = widget.softLineBreak;
    _cachedBuilderKeysHash = builderKeysHash;

    return _cachedChild = RepaintBoundary(
      child: _buildSingleMarkdownBody(
        data: widget.data,
        builders: widget.builders,
        effectiveStyleSheet: widget.styleSheet,
        onTapLink: widget.onTapLink,
        softLineBreak: widget.softLineBreak,
      ),
    );
  }
}

class _MathInlineSyntax extends md.InlineSyntax {
  _MathInlineSyntax(this.values)
    : super(r'@@LFMATH(\d+)@@', startCharacter: 0x40);

  final Map<int, String> values;

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final index = int.tryParse(match.group(1)!);
    final tex = values[index];
    if (tex == null) return false;
    parser.addNode(md.Element.text('mathinline', tex));
    return true;
  }
}

class _MathBlockSyntax extends md.BlockSyntax {
  _MathBlockSyntax(this.values);

  final Map<int, String> values;

  static final RegExp _blockPlaceholderPattern = RegExp(
    r'^@@LFMBLOCK(\d+)@@\s*$',
  );

  @override
  RegExp get pattern => _blockPlaceholderPattern;

  @override
  md.Node? parse(md.BlockParser parser) {
    final match = pattern.firstMatch(parser.current.content);
    if (match == null) return null;
    final index = int.tryParse(match.group(1)!);
    final tex = values[index] ?? '';
    parser.advance();
    return md.Element.text('mathblock', tex);
  }
}

class _MathElementBuilder extends MarkdownElementBuilder {
  _MathElementBuilder({required this.block});

  final bool block;

  @override
  bool isBlockElement() => block;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    dynamic element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final tex = (element.textContent as String).trim();
    if (tex.isEmpty) return null;

    final style = parentStyle ?? preferredStyle;
    final math = Math.tex(
      tex,
      mathStyle: block ? MathStyle.display : MathStyle.text,
      textStyle: style,
      onErrorFallback: (_) => Text(
        block ? '\$\$$tex\$\$' : '\$$tex\$',
        style: style,
      ),
    );
    if (!block) return math;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: math,
      ),
    );
  }
}

class _SvgBlockSyntax extends md.BlockSyntax {
  @override
  RegExp get pattern => _svgBlockStartPattern;

  @override
  md.Node? parse(md.BlockParser parser) {
    final buffer = StringBuffer();
    var foundClose = false;
    while (!parser.isDone) {
      final line = parser.current.content;
      if (buffer.isNotEmpty) buffer.write('\n');
      buffer.write(line);
      parser.advance();
      if (line.toLowerCase().contains('</svg>')) {
        foundClose = true;
        break;
      }
      if (buffer.length > SvgSanitizer.maxSvgBytes) {
        break;
      }
    }
    if (!foundClose) {
      return md.Element.text('p', buffer.toString());
    }
    return md.Element.text('svgblock', buffer.toString());
  }
}

class _SvgBlockBuilder extends MarkdownElementBuilder {
  @override
  bool isBlockElement() => true;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    dynamic element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final rawSvg = (element.textContent as String?)?.trim() ?? '';
    final sanitized = SvgSanitizer.sanitize(rawSvg);
    if (sanitized == null) return null;
    return _buildSanitizedSvgWidget(sanitized);
  }
}

/*
 * 兼容中文语境与 Markdown 强调符号的自动链接解析器。
 *
 * 相比默认 GFM AutolinkExtensionSyntax：
 * 1. 允许紧跟中文字符或全角标点开始（如 官网是https://...、（https://...））。
 * 2. 域名之后仅允许合法端口 :port 或以 /、?、# 引导的路径/查询/锚点，
 *    绝不把紧跟域名后的 **、中文标点或正文吞入 URL。
 * 3. 路径段遇 Markdown 定界符（*、  、|、[、]、{、}、<、>、"）
 *    或全角/CJK 标点即停止，并剥离末尾多余标点与未配对右括号。
 */
class _CjkSafeAutolinkSyntax extends md.InlineSyntax {
  static const String _linkPattern =
      r'(?:https?:\/\/|www\.)'
      r'(?:[-_a-z0-9]{1,63}\.){0,125}(?:[-a-z0-9]{1,63}\.[-a-z0-9]{1,63})'
      r'(?::\d{1,5})?'
      r'(?:[/?#][^\s<>"`*\[\]{}|\u2000-\u206F\u3000-\u303F\uFE10-\uFE1F\uFE30-\uFE6F\uFF00-\uFFEF]*)?';

  static const String _emailPattern =
      r'[-_.+a-z0-9]{1,64}@(?:[-_a-z0-9]{1,63}\.)+[-_a-z0-9]{0,63}[a-z0-9]';

  _CjkSafeAutolinkSyntax()
    : super('($_linkPattern)|($_emailPattern)', caseSensitive: false);

  static final RegExp _linkOnly = RegExp(
    _linkPattern,
    multiLine: true,
    caseSensitive: false,
  );
  static final RegExp _emailOnly = RegExp(
    _emailPattern,
    multiLine: true,
    caseSensitive: false,
  );
  static final RegExp _percentEscapePattern = RegExp(r'%[0-9A-Fa-f]{2}');
  static final RegExp _trailingHtmlEntityPattern = RegExp(r'&[0-9a-zA-Z]+;$');

  static const Set<int> _validAsciiLinkPrecedingChars = {
    0x0A, // \n
    0x0D, // \r
    0x09, // \t
    0x20, // space
    0x2A, // *
    0x5F, // _
    0x7E, // ~
    0x28, // (
    0x3E, // >
    0x3A, // :
    0x3B, // ;
    0x2C, // ,
    0x7C, // |
  };

  static const Set<int> _trailingTrimChars = {
    0x2E, // .
    0x2C, // ,
    0x3B, // ;
    0x3A, // :
    0x21, // !
    0x3F, // ?
    0x7E, // ~
    0x5F, // _
    0x27, // '
  };

  static bool _isValidLinkPrecedingChar(int codeUnit) {
    if (codeUnit >= 0x80) return true;
    return _validAsciiLinkPrecedingChars.contains(codeUnit);
  }

  static bool _isEmailLocalChar(int codeUnit) {
    return (codeUnit >= 0x30 && codeUnit <= 0x39) || // 0-9
        (codeUnit >= 0x41 && codeUnit <= 0x5A) || // A-Z
        (codeUnit >= 0x61 && codeUnit <= 0x7A) || // a-z
        codeUnit == 0x2D || // -
        codeUnit == 0x5F || // _
        codeUnit == 0x2E || // .
        codeUnit == 0x2B; // +
  }

  @override
  bool tryMatch(md.InlineParser parser, [int? startMatchPos]) {
    startMatchPos ??= parser.pos;
    final firstChar = parser.charAt(startMatchPos);

    Match? startMatch;
    var isEmailLink = false;

    final maybeUrl =
        firstChar == 0x68 || // h
        firstChar == 0x48 || // H
        firstChar == 0x77 || // w
        firstChar == 0x57; // W
    if (maybeUrl) {
      final validLinkStart =
          startMatchPos == 0 ||
          _isValidLinkPrecedingChar(parser.charAt(startMatchPos - 1));
      if (validLinkStart) {
        startMatch = _linkOnly.matchAsPrefix(parser.source, startMatchPos);
      }
    }

    if (startMatch == null && _isEmailLocalChar(firstChar)) {
      final validEmailStart =
          startMatchPos == 0 ||
          !_isEmailLocalChar(parser.charAt(startMatchPos - 1));
      if (validEmailStart) {
        startMatch = _emailOnly.matchAsPrefix(parser.source, startMatchPos);
        isEmailLink = startMatch != null;
      }
    }

    if (startMatch == null) {
      return false;
    }

    // 与 GFM 规范一致：邮箱后紧跟 _ 或 - 时不识别为邮箱自动链接。
    if (isEmailLink && parser.source.length > startMatch.end) {
      final nextChar = parser.charAt(startMatch.end);
      if (nextChar == 0x5F /* _ */ || nextChar == 0x2D /* - */) {
        return false;
      }
    }

    parser.writeText();
    return _emitLink(parser, startMatch.group(0)!, isEmailLink: isEmailLink);
  }

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final isEmailLink = match.group(2) != null;
    return _emitLink(parser, match.group(0)!, isEmailLink: isEmailLink);
  }

  bool _emitLink(
    md.InlineParser parser,
    String matched, {
    required bool isEmailLink,
  }) {
    final consumeLength = isEmailLink
        ? matched.length
        : _getConsumeLength(matched);
    if (consumeLength <= 0) return false;

    final rawText = matched.substring(0, consumeLength);
    final displayText = parser.encodeHtml
        ? const HtmlEscape(HtmlEscapeMode.element).convert(rawText)
        : rawText;

    var destination = rawText;
    if (isEmailLink) {
      destination = 'mailto:$destination';
    } else if (destination.toLowerCase().startsWith('www.')) {
      destination = 'https://$destination';
    }

    final anchor = md.Element.text('a', displayText)
      ..attributes['href'] = _encodeHref(destination);

    parser
      ..addNode(anchor)
      ..consume(consumeLength);
    return true;
  }

  static String _encodeHref(String destination) {
    return destination.splitMapJoin(
      _percentEscapePattern,
      onMatch: (match) => match.group(0)!,
      onNonMatch: Uri.encodeFull,
    );
  }

  static int _getConsumeLength(String text) {
    var end = text.length;
    while (end > 0) {
      final last = text.codeUnitAt(end - 1);
      if (last == 0x3B /* ; */) {
        final entity = _trailingHtmlEntityPattern.firstMatch(
          text.substring(0, end),
        );
        if (entity != null) {
          end -= entity.group(0)!.length;
          continue;
        }
        end--;
        continue;
      }
      if (_trailingTrimChars.contains(last)) {
        end--;
        continue;
      }
      if (last == 0x29 /* ) */) {
        var balance = 0;
        for (var i = 0; i < end; i++) {
          final c = text.codeUnitAt(i);
          if (c == 0x28 /* ( */) {
            balance++;
          } else if (c == 0x29 /* ) */) {
            balance--;
          }
        }
        if (balance < 0) {
          end--;
          continue;
        }
      }
      break;
    }
    return end;
  }
}
