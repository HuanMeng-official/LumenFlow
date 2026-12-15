import 'package:flutter/widgets.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;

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

final RegExp _fencedCodePattern = RegExp(
  r'(^```[\s\S]*?^```|^~~~[\s\S]*?^~~~)',
  multiLine: true,
);
final RegExp _blockMathPattern = RegExp(
  r'(?<!\\)\$\$([\s\S]+?)(?<!\\)\$\$',
);
final RegExp _inlineMathPattern = RegExp(
  r'(?<!\\)\$(?!\$)([^\n$]+?)(?<!\\)\$(?!\$)',
);

/// 把 `$...$` / `$$...$$` 替换成占位符，代码围栏和行内代码里的内容不动。
MarkdownMathData prepareMarkdownMath(String markdown) {
  final inlineMath = <int, String>{};
  final blockMath = <int, String>{};
  final buffer = StringBuffer();
  var cursor = 0;

  for (final match in _fencedCodePattern.allMatches(markdown)) {
    buffer.write(
      _processNonCode(
        markdown.substring(cursor, match.start),
        inlineMath,
        blockMath,
      ),
    );
    buffer.write(match.group(0));
    cursor = match.end;
  }
  buffer.write(
    _processNonCode(markdown.substring(cursor), inlineMath, blockMath),
  );

  return MarkdownMathData(
    markdown: buffer.toString(),
    inlineMath: inlineMath,
    blockMath: blockMath,
  );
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

String _processMath(
  String text,
  Map<int, String> inlineMath,
  Map<int, String> blockMath,
) {
  var result = text.replaceAllMapped(_blockMathPattern, (match) {
    final tex = match.group(1)!.trim();
    if (tex.isEmpty) return match.group(0)!;
    final index = blockMath.length;
    blockMath[index] = tex;
    return '\n\n@@LFMBLOCK$index@@\n\n';
  });
  result = result.replaceAllMapped(_inlineMathPattern, (match) {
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

/// 渲染带公式的 Markdown。
class MathMarkdownBody extends StatelessWidget {
  const MathMarkdownBody({
    super.key,
    required this.data,
    this.builders = const {},
    this.styleSheet,
    this.clearCodeBlockWrapper = true,
  });

  final String data;
  final Map<String, MarkdownElementBuilder> builders;
  final MarkdownStyleSheet? styleSheet;

  /// 是否清掉 MarkdownBody 给 `pre` 自动加的背景和内边距。
  ///
  /// 聊天消息由自定义 `CodeBlockBuilder` 渲染代码块，需要清掉；只读预览
  /// 直接使用样式表时则应保留，否则代码块会失去背景。
  final bool clearCodeBlockWrapper;

  @override
  Widget build(BuildContext context) {
    final math = prepareMarkdownMath(data);
    final baseStyleSheet = styleSheet ?? MarkdownStyleSheet();
    final effectiveStyleSheet = clearCodeBlockWrapper
        ? baseStyleSheet.copyWith(
            codeblockDecoration: const BoxDecoration(),
            codeblockPadding: EdgeInsets.zero,
          )
        : baseStyleSheet;
    return MarkdownBody(
      data: math.markdown,
      inlineSyntaxes: mathInlineSyntaxes(math),
      blockSyntaxes: mathBlockSyntaxes(math),
      builders: {...builders, ...mathMarkdownBuilders()},
      styleSheet: effectiveStyleSheet,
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
