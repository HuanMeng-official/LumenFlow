/// 将 Markdown/富文本消息清洗为适合本地 TTS 自然朗读的纯文本并智能分句。
class VoiceTextProcessor {
  VoiceTextProcessor._();

  static final RegExp _fencedCodeBlock = RegExp(
    r'```[\s\S]*?```|~~~[\s\S]*?~~~',
    multiLine: true,
  );
  static final RegExp _displayMathBlock = RegExp(r'\$\$[\s\S]*?\$\$');
  static final RegExp _inlineMath = RegExp(r'\$([^$\n]+?)\$');
  static final RegExp _markdownImage = RegExp(r'!\[[^\]]*\]\([^)]*\)');
  static final RegExp _markdownLink = RegExp(r'\[([^\]]+)\]\([^)]*\)');
  static final RegExp _bareUrl = RegExp(r'https?://\S+');
  static final RegExp _htmlTag = RegExp(r'<[^>]+>');
  static final RegExp _headingPrefix = RegExp(r'^\s{0,3}#{1,6}\s+', multiLine: true);
  static final RegExp _blockquotePrefix = RegExp(r'^\s{0,3}>\s?', multiLine: true);
  static final RegExp _listMarker = RegExp(
    r'^\s*(?:[-*+]|\d+\.)\s+',
    multiLine: true,
  );
  static final RegExp _horizontalRule = RegExp(
    r'^\s*(?:[-*_]\s*){3,}$',
    multiLine: true,
  );
  static final RegExp _tableDivider = RegExp(
    r'^\s*\|?[\s:-]+\|[\s|:-]*$',
    multiLine: true,
  );
  static final RegExp _inlineFormatting = RegExp(r'(\*\*|__|~~|\*|_|`)');
  static final RegExp _multiNewlines = RegExp(r'\n{2,}');
  static final RegExp _multiSpaces = RegExp(r'[ \t]{2,}');

  /// 移除代码块、公式分隔符、Markdown 标记与裸链接，保留自然口语文本。
  static String prepareForSpeech(String markdown) {
    if (markdown.trim().isEmpty) return '';

    var text = markdown.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    text = text.replaceAll(_fencedCodeBlock, '\n');
    text = text.replaceAll(_displayMathBlock, ' ');
    text = text.replaceAllMapped(_inlineMath, (m) => m.group(1) ?? '');
    text = text.replaceAll(_markdownImage, '');
    text = text.replaceAllMapped(_markdownLink, (m) => m.group(1) ?? '');
    text = text.replaceAll(_bareUrl, '');
    text = text.replaceAll(_htmlTag, ' ');
    text = text.replaceAll(_horizontalRule, '\n');
    text = text.replaceAll(_tableDivider, '\n');
    text = text.replaceAll(_headingPrefix, '');
    text = text.replaceAll(_blockquotePrefix, '');
    text = text.replaceAll(_listMarker, '');
    text = text.replaceAll('|', '，');
    text = text.replaceAll(_inlineFormatting, '');
    text = text.replaceAll(_multiSpaces, ' ');
    text = text.replaceAll(_multiNewlines, '\n');

    final lines = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    return lines.join('\n').trim();
  }

  static final RegExp _oovQuotesAndBrackets = RegExp(r'[“”‘’"《》「」『』【】\[\]]');
  static final RegExp _oovParens = RegExp(r'[（(）)]');
  static final RegExp _wordSeparators = RegExp(r'[/\\_|·•]+');
  static final RegExp _cjkBeforeAscii = RegExp(
    r'([\u4E00-\u9FFF\u3400-\u4DBF])([A-Za-z])',
  );
  static final RegExp _asciiBeforeCjk = RegExp(
    r'([A-Za-z])([\u4E00-\u9FFF\u3400-\u4DBF])',
  );
  static final RegExp _asciiWordToken = RegExp(r'[A-Za-z]+');
  static final RegExp _camelSplitLowerUpper = RegExp(r'([a-z])([A-Z])');
  static final RegExp _camelSplitAcronymWord = RegExp(r'([A-Z]+)([A-Z][a-z])');

  /// 常见科技词与品牌词读音映射（弥补英文标准词典缺失）。
  static const Map<String, String> _techPronunciationAliases = <String, String>{
    'json': 'jason',
    'macos': 'mac o s',
    'ios': 'i o s',
    'ipados': 'i pad o s',
    'openai': 'open a i',
    'chatgpt': 'chat g p t',
    'deepseek': 'deep seek',
    'qwen': 'q wen',
    'onnx': 'o n n x',
    'wechat': 'we chat',
    'comfyui': 'comfy u i',
    'webui': 'web u i',
    'ui': 'u i',
    'ux': 'u x',
    'cli': 'c l i',
    'sdk': 's d k',
    'mcp': 'm c p',
    'tts': 't t s',
    'asr': 'a s r',
    'vad': 'v a d',
    'svg': 's v g',
    'gpt': 'g p t',
    'llm': 'l l m',
    'lan': 'l a n',
    'qr': 'q r',
    'wav': 'wave',
    'pcm': 'p c m',
    'arm64': 'arm 64',
    'lumenflow': 'lumen flow',
    'powershell': 'power shell',
  };

  /// 从 `lexicon-en-us.txt` 文本内容中提取全部英文词条（小写集合），供 OOV 拆词校验使用。
  static Set<String> parseLexiconWords(String content) {
    final words = <String>{};
    for (final line in content.split('\n')) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final sepIdx = line.indexOf(' || ');
      final key = (sepIdx > 0 ? line.substring(0, sepIdx) : line.split(' ').first)
          .trim()
          .toLowerCase();
      if (key.isNotEmpty && !key.contains(' ')) {
        words.add(key);
      }
    }
    return words;
  }

  /// 针对基于词典（无 `espeak-ng`）的中文/中英 TTS（如 Matcha ZH/EN）做文本规范化：
  /// 1. 清除/替换会触发 `OOV word skipped` 的全角括号、引号与斜杠（如 `/Visa/` -> `Visa`）；
  /// 2. 在中英文交界处补空格；
  /// 3. 将词典外英文复合词（如 `LumenFlow`、`PowerShell`、`DeepSeek`）按驼峰或词典二分拆开，
  ///    短缩写（如 `TTS`、`ASR`、`MCP`、`ONNX`）拆为逐字母朗读，避免整词被跳过。
  static String normalizeForLexiconTts(
    String text, {
    Set<String>? knownEnglishWords,
  }) {
    if (text.trim().isEmpty) return '';

    var result = text
        .replaceAll(_oovQuotesAndBrackets, ' ')
        .replaceAll(_oovParens, '，')
        .replaceAll(_wordSeparators, ' ');

    result = result
        .replaceAllMapped(_cjkBeforeAscii, (m) => '${m.group(1)} ${m.group(2)}')
        .replaceAllMapped(_asciiBeforeCjk, (m) => '${m.group(1)} ${m.group(2)}');

    result = result.replaceAllMapped(_asciiWordToken, (match) {
      final token = match.group(0)!;
      return _resolveEnglishToken(token, knownEnglishWords);
    });

    result = result
        .replaceAll(RegExp(r'，{2,}'), '，')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return result;
  }

  static String _resolveEnglishToken(
    String token,
    Set<String>? lexicon,
  ) {
    final lower = token.toLowerCase();

    // 1. 优先命中显式科技词读音别名（避免个别缩写被词典误读或漏读）
    final alias = _techPronunciationAliases[lower];
    if (alias != null) return alias;

    // 2. 已在英文词典中（且不是全大写 2-4 字母常见缩写缺失项），直接保留
    if (lexicon != null && lexicon.contains(lower)) {
      return lower;
    }

    // 3. 驼峰/帕斯卡拆分（LumenFlow -> Lumen Flow, PowerShell -> Power Shell, macOS -> mac OS）
    final camelExpanded = token
        .replaceAllMapped(_camelSplitAcronymWord, (m) => '${m.group(1)} ${m.group(2)}')
        .replaceAllMapped(_camelSplitLowerUpper, (m) => '${m.group(1)} ${m.group(2)}');
    if (camelExpanded.contains(' ')) {
      return camelExpanded
          .split(' ')
          .map((part) => _resolveEnglishToken(part, lexicon))
          .join(' ');
    }

    // 4. 若提供词典，尝试把全小写复合词二分为两个已知词（如 modelscope -> model scope, supertonic -> super tonic）
    if (lexicon != null && lower.length >= 5) {
      for (var split = 2; split <= lower.length - 2; split++) {
        final left = lower.substring(0, split);
        final right = lower.substring(split);
        if (lexicon.contains(left) && lexicon.contains(right)) {
          return '$left $right';
        }
      }
    }

    // 5. 全大写短缩写或仍未命中词典的短词（<= 5 字母，如 TTS/ASR/VAD/MCP/GPT/SVG），拆成逐字母朗读
    final isAllUpperShort =
        token.length >= 2 &&
        token.length <= 5 &&
        token == token.toUpperCase();
    final isUnknownShort =
        lexicon != null && !lexicon.contains(lower) && lower.length >= 2 && lower.length <= 5;
    if (isAllUpperShort || isUnknownShort) {
      return lower.split('').join(' ');
    }

    return lower;
  }

  /// 将清洗后的文本按句末标点与逗号切分为适合单句推理（`maxNumSentences = 1`）的短句：
  /// - 句末切分：`。！？；`、英文 `. ! ? ;`（避开小数点如 `3.14`）、阿拉伯语 `؟ ؛` 与换行；
  /// - 逗号子句切分：`，`、`,`、`、`、`:`、`：` 与阿拉伯语逗号 `،`（长句或达到短句目标长度时及时切分，降低首包延迟）。
  static List<String> splitIntoSpeechChunks(
    String cleanText, {
    int maxChunkChars = 80,
    int minChunkChars = 12,
  }) {
    final normalized = cleanText.trim();
    if (normalized.isEmpty) return const <String>[];

    // 先按句末标点与换行切分（保留句末标点，避免切开 3.14 / v1.1 中的小数点）
    final rawSentences = <String>[];
    final hardSplitPattern = RegExp(
      r'(?:[。！？；!?؟؛\n]+|(?<!\d)\.(?!\d)(?=\s|$))',
    );
    var cursor = 0;
    for (final match in hardSplitPattern.allMatches(normalized)) {
      final piece = normalized.substring(cursor, match.end).trim();
      cursor = match.end;
      if (piece.isEmpty) continue;
      if (piece.length <= maxChunkChars) {
        rawSentences.add(piece);
      } else {
        rawSentences.addAll(_splitLongSentence(piece, maxChunkChars));
      }
    }
    if (cursor < normalized.length) {
      final tail = normalized.substring(cursor).trim();
      if (tail.isNotEmpty) {
        if (tail.length <= maxChunkChars) {
          rawSentences.add(tail);
        } else {
          rawSentences.addAll(_splitLongSentence(tail, maxChunkChars));
        }
      }
    }

    if (rawSentences.isEmpty) return const <String>[];

    // 合并过短相邻碎片，防止频繁停顿；同时严格不超过 maxChunkChars
    final chunks = <String>[];
    final buffer = StringBuffer();

    for (final sentence in rawSentences) {
      if (buffer.isEmpty) {
        buffer.write(sentence);
        continue;
      }
      final candidateLength = buffer.length + 1 + sentence.length;
      if (buffer.length < minChunkChars && candidateLength <= maxChunkChars) {
        buffer.write(' ');
        buffer.write(sentence);
      } else {
        chunks.add(buffer.toString().trim());
        buffer
          ..clear()
          ..write(sentence);
      }
    }

    if (buffer.isNotEmpty) {
      chunks.add(buffer.toString().trim());
    }

    return chunks;
  }

  static List<String> _splitLongSentence(String sentence, int maxChars) {
    final parts = <String>[];
    // 覆盖中文逗号/顿号/冒号、英文逗号/冒号以及阿拉伯语逗号 `،`（U+060C）
    final clausePattern = RegExp(r'[^，,،、:：]+[，,،、:：]*');
    var current = '';

    for (final match in clausePattern.allMatches(sentence)) {
      final clause = match.group(0)?.trim() ?? '';
      if (clause.isEmpty) continue;

      if (clause.length > maxChars) {
        if (current.isNotEmpty) {
          parts.add(current.trim());
          current = '';
        }
        parts.addAll(_hardWrap(clause, maxChars));
        continue;
      }

      if (current.isEmpty) {
        current = clause;
      } else if (current.length + clause.length <= maxChars) {
        current = '$current$clause';
      } else {
        parts.add(current.trim());
        current = clause;
      }
    }

    if (current.isNotEmpty) {
      parts.add(current.trim());
    }
    return parts;
  }

  static List<String> _hardWrap(String text, int maxChars) {
    final out = <String>[];
    var start = 0;
    while (start < text.length) {
      var end = (start + maxChars).clamp(0, text.length);
      if (end < text.length) {
        final spaceIdx = text.lastIndexOf(' ', end);
        if (spaceIdx > start + (maxChars ~/ 2)) {
          end = spaceIdx;
        }
      }
      final slice = text.substring(start, end).trim();
      if (slice.isNotEmpty) {
        out.add(slice);
      }
      start = end == start ? end + maxChars : end;
      while (start < text.length && text[start] == ' ') {
        start++;
      }
    }
    return out;
  }
}
