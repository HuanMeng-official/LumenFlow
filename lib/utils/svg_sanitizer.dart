import 'dart:convert';

import 'package:xml/xml.dart';

/// 清洗后的安全 SVG 结果与尺寸元数据。
class SanitizedSvgData {
  const SanitizedSvgData({
    required this.svg,
    this.width,
    this.height,
    this.aspectRatio,
  });

  final String svg;
  final double? width;
  final double? height;
  final double? aspectRatio;
}

/// SVG 安全清洗器与尺寸提取器。
///
/// 防护措施：
/// 1. 限制最大字节数与最大节点数，阻断 XML 炸弹与超大载荷 DoS；
/// 2. 拒绝 DOCTYPE / ENTITY 声明（防 XXE / Billion Laughs）；
/// 3. 剥离 script / foreignObject / iframe / object / embed 等高危标签；
/// 4. 剥离所有 on* 事件属性与非本文件 `#id` 片段的 href / xlink:href / CSS url()，
///    杜绝外链 SSRF、数据外泄与脚本执行；
/// 5. 自动补全缺失的 SVG 命名空间，并解析 width/height/viewBox 供画布稳定排版。
class SvgSanitizer {
  SvgSanitizer._();

  static const int maxSvgBytes = 512 * 1024;
  static const int maxElementNodes = 5000;

  static const Set<String> _blockedElements = <String>{
    'script',
    'foreignobject',
    'iframe',
    'object',
    'embed',
    'applet',
    'audio',
    'video',
    'meta',
    'link',
    'base',
    'handler',
    'animate',
    'animatemotion',
    'animatetransform',
    'set',
  };

  static final RegExp _doctypeOrEntityPattern = RegExp(
    r'<!\s*(?:DOCTYPE|ENTITY)\b',
    caseSensitive: false,
  );
  static final RegExp _svgOpenTagPattern = RegExp(
    r'^(?:\s*<\?xml[^?]*\?>\s*)?(?:\s*<!--[\s\S]*?-->\s*)*<svg(?:\s|>|/)',
    caseSensitive: false,
  );
  static final RegExp _cssDangerousUrlPattern = RegExp(
    r'url\(\s*([^)]*)\)',
    caseSensitive: false,
  );
  static final RegExp _cssImportOrExprPattern = RegExp(
    r'@import\b|expression\s*\(|javascript\s*:|vbscript\s*:|behavior\s*:',
    caseSensitive: false,
  );
  static final RegExp _numberUnitPattern = RegExp(
    r'^\s*([+-]?(?:\d+\.?\d*|\.\d+))\s*([a-z%]*)\s*$',
    caseSensitive: false,
  );

  /// 快速判断一段代码文本是否以 `<svg` 根节点开头。
  static bool looksLikeSvgCode(String source) {
    final trimmed = source.trimLeft();
    if (trimmed.isEmpty) return false;
    return _svgOpenTagPattern.hasMatch(trimmed);
  }

  /// 解析并清洗 SVG 文本；不合法、未闭合或触发安全策略时返回 `null`。
  static SanitizedSvgData? sanitize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (utf8.encode(trimmed).length > maxSvgBytes) return null;
    if (_doctypeOrEntityPattern.hasMatch(trimmed)) return null;
    if (!looksLikeSvgCode(trimmed)) return null;

    final XmlDocument document;
    try {
      document = XmlDocument.parse(trimmed);
    } catch (_) {
      return null;
    }

    final root = document.rootElement;
    if (root.name.local.toLowerCase() != 'svg') {
      return null;
    }

    var visitedNodes = 0;
    bool sanitizeElement(XmlElement element) {
      visitedNodes++;
      if (visitedNodes > maxElementNodes) {
        return false;
      }

      // 清洗当前元素属性
      final attrsToRemove = <XmlAttribute>[];
      final attrsToUpdate = <({XmlAttribute attr, String value})>[];
      for (final attr in element.attributes) {
        final localLower = attr.name.local.toLowerCase();
        final qualifiedLower = attr.name.qualified.toLowerCase();

        // 移除所有事件处理器属性 (onload, onclick, onerror 等)
        if (localLower.startsWith('on')) {
          attrsToRemove.add(attr);
          continue;
        }

        // href / xlink:href 仅放行内部锚点引用 (#id)
        if (localLower == 'href' ||
            qualifiedLower == 'xlink:href' ||
            localLower == 'src') {
          final val = attr.value.trim();
          if (!val.startsWith('#') || val.length < 2) {
            attrsToRemove.add(attr);
          }
          continue;
        }

        // style 属性中禁止外链 url()、@import、expression()、javascript:
        if (localLower == 'style') {
          final cleaned = _sanitizeCssText(attr.value);
          if (cleaned.isEmpty) {
            attrsToRemove.add(attr);
          } else if (cleaned != attr.value) {
            attrsToUpdate.add((attr: attr, value: cleaned));
          }
          continue;
        }

        // 任何可能携带 url(...) 的绘图属性（fill/stroke/clip-path/mask/filter/marker-*）
        final val = attr.value;
        if (val.toLowerCase().contains('url(')) {
          final cleaned = _sanitizeCssUrls(val);
          if (cleaned != val) {
            if (cleaned.trim().isEmpty) {
              attrsToRemove.add(attr);
            } else {
              attrsToUpdate.add((attr: attr, value: cleaned));
            }
          }
        }
      }

      for (final attr in attrsToRemove) {
        element.attributes.remove(attr);
      }
      for (final update in attrsToUpdate) {
        update.attr.value = update.value;
      }

      // 清洗子节点
      final children = List<XmlNode>.from(element.children);
      for (final child in children) {
        if (child is XmlComment || child is XmlProcessing) {
          child.remove();
          continue;
        }
        if (child is XmlElement) {
          final tagLower = child.name.local.toLowerCase();
          if (_blockedElements.contains(tagLower)) {
            child.remove();
            continue;
          }
          if (tagLower == 'style') {
            final cleanedCss = _sanitizeCssText(child.innerText);
            if (cleanedCss.isEmpty) {
              child.remove();
            } else {
              child.children
                ..clear()
                ..add(XmlText(cleanedCss));
            }
            continue;
          }
          if (!sanitizeElement(child)) {
            return false;
          }
        }
      }
      return true;
    }

    if (!sanitizeElement(root)) {
      return null;
    }

    // 补全缺失的 SVG 命名空间，防止部分 AI 省略 xmlns 导致 flutter_svg 渲染异常。
    final hasXmlns = root.attributes.any(
      (a) => a.name.qualified.toLowerCase() == 'xmlns',
    );
    if (!hasXmlns) {
      root.attributes.add(
        XmlAttribute(XmlName.parts('xmlns'), 'http://www.w3.org/2000/svg'),
      );
    }

    final dimensions = _extractDimensions(root);

    return SanitizedSvgData(
      svg: root.toXmlString(pretty: false),
      width: dimensions.width,
      height: dimensions.height,
      aspectRatio: dimensions.aspectRatio,
    );
  }

  static String _sanitizeCssUrls(String value) {
    return value.replaceAllMapped(_cssDangerousUrlPattern, (match) {
      final inner = (match.group(1) ?? '').trim();
      final unquoted = _stripQuotes(inner).trim();
      if (unquoted.startsWith('#') && unquoted.length >= 2) {
        return 'url($unquoted)';
      }
      return 'none';
    });
  }

  static String _sanitizeCssText(String css) {
    if (css.trim().isEmpty) return '';
    var cleaned = _sanitizeCssUrls(css);
    if (_cssImportOrExprPattern.hasMatch(cleaned)) {
      cleaned = cleaned.replaceAll(_cssImportOrExprPattern, '');
    }
    return cleaned.trim();
  }

  static String _stripQuotes(String text) {
    if (text.length >= 2) {
      final first = text[0];
      final last = text[text.length - 1];
      if ((first == '"' && last == '"') || (first == "'" && last == "'")) {
        return text.substring(1, text.length - 1);
      }
    }
    return text;
  }

  static ({double? width, double? height, double? aspectRatio})
  _extractDimensions(XmlElement root) {
    final attrWidth = _parseCssLength(root.getAttribute('width'));
    final attrHeight = _parseCssLength(root.getAttribute('height'));

    double? vbWidth;
    double? vbHeight;
    final viewBox = root.getAttribute('viewBox') ?? root.getAttribute('viewbox');
    if (viewBox != null && viewBox.trim().isNotEmpty) {
      final parts = viewBox
          .trim()
          .split(RegExp(r'[\s,]+'))
          .where((s) => s.isNotEmpty)
          .toList();
      if (parts.length == 4) {
        final w = double.tryParse(parts[2]);
        final h = double.tryParse(parts[3]);
        if (w != null && h != null && w > 0 && h > 0) {
          vbWidth = w;
          vbHeight = h;
        }
      }
    }

    final width = attrWidth ?? vbWidth;
    final height = attrHeight ?? vbHeight;
    double? aspectRatio;
    if (width != null && height != null && height > 0) {
      aspectRatio = (width / height).clamp(0.15, 8.0);
    } else if (vbWidth != null && vbHeight != null && vbHeight > 0) {
      aspectRatio = (vbWidth / vbHeight).clamp(0.15, 8.0);
    }

    return (width: width, height: height, aspectRatio: aspectRatio);
  }

  static double? _parseCssLength(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final match = _numberUnitPattern.firstMatch(raw);
    if (match == null) return null;
    final value = double.tryParse(match.group(1)!);
    if (value == null || value <= 0 || !value.isFinite) return null;
    final unit = (match.group(2) ?? '').toLowerCase();
    switch (unit) {
      case '':
      case 'px':
        return value;
      case 'pt':
        return value * 1.3333;
      case 'pc':
        return value * 16.0;
      case 'in':
        return value * 96.0;
      case 'cm':
        return value * 37.795;
      case 'mm':
        return value * 3.7795;
      case 'em':
      case 'rem':
        return value * 16.0;
      case '%':
        return null;
      default:
        return null;
    }
  }
}
