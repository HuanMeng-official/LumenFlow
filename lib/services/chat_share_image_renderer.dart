import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';

/// 单段原始 RGBA 像素切片，用于垂直拼接为完整长图 PNG。
class ShareImageRgbaSlice {
  const ShareImageRgbaSlice({
    required this.width,
    required this.height,
    required this.rgbaBytes,
  });

  final int width;
  final int height;
  final Uint8List rgbaBytes;
}

/// 分享长图的分段捕获与无纹理上限 PNG 拼接渲染器。
///
/// 移动端 GPU 单张纹理高度通常限制在 4096–8192 px，对长对话直接调用单次
/// `RenderRepaintBoundary.toImage` 容易白图、截断或 OOM。本渲染器按逻辑切片
/// （页眉、每条消息、页脚）逐段捕获为 RGBA 字节并即时释放 GPU `ui.Image`，
/// 再在后台 Isolate 中用标准 PNG（RGBA 8-bit + zlib）无损垂直拼接为单张图片。
class ChatShareImageRenderer {
  const ChatShareImageRenderer._();

  /// 单张切片安全像素高度上限（兼容老旧移动 GPU 的 4096 纹理限制）。
  static const int maxSliceTextureHeightPx = 3840;

  /// 单张导出长图的总像素预算（约 36M 像素，内存占用可控且足够清晰）。
  static const int maxTotalPixelsBudget = 36000000;

  /// 默认导出清晰度倍率。
  static const double preferredPixelRatio = 2.5;

  /// 最低可接受导出清晰度倍率。
  static const double minPixelRatio = 1.0;

  /// 根据各切片逻辑高度与画布逻辑宽度计算安全的导出 `pixelRatio`。
  static double computeSafePixelRatio({
    required double logicalWidth,
    required List<double> sliceLogicalHeights,
    double targetPixelRatio = preferredPixelRatio,
  }) {
    if (logicalWidth <= 0 || sliceLogicalHeights.isEmpty) {
      return minPixelRatio;
    }

    var maxSliceHeight = 0.0;
    var totalLogicalHeight = 0.0;
    for (final height in sliceLogicalHeights) {
      if (height <= 0) continue;
      if (height > maxSliceHeight) maxSliceHeight = height;
      totalLogicalHeight += height;
    }
    if (totalLogicalHeight <= 0 || maxSliceHeight <= 0) {
      return minPixelRatio;
    }

    var ratio = targetPixelRatio;

    // 1. 约束单张切片高度不超过 GPU 纹理上限
    final sliceCapRatio = maxSliceTextureHeightPx / maxSliceHeight;
    if (sliceCapRatio < ratio) {
      ratio = sliceCapRatio;
    }

    // 2. 约束整张拼接长图的总像素预算，防止超长对话导致内存峰值过高
    final totalLogicalArea = logicalWidth * totalLogicalHeight;
    if (totalLogicalArea > 0) {
      final budgetRatio = math.sqrt(maxTotalPixelsBudget / totalLogicalArea);
      if (budgetRatio < ratio) {
        ratio = budgetRatio;
      }
    }

    // 极罕见情况下（例如单条消息逻辑高度本身超过 3840px），允许降到低于 1.0 以避免 GPU 报错
    final lowerBound = sliceCapRatio < minPixelRatio
        ? math.max(0.5, sliceCapRatio)
        : minPixelRatio;
    return ratio.clamp(lowerBound, targetPixelRatio);
  }

  /// 依次捕获多个 [RepaintBoundary] 切片并在后台 Isolate 拼接编码为 PNG 字节。
  static Future<Uint8List> captureAndStitchSlices({
    required List<GlobalKey> sliceKeys,
    required Color backgroundColor,
    double targetPixelRatio = preferredPixelRatio,
  }) async {
    final boundaries = <RenderRepaintBoundary>[];
    final heights = <double>[];
    var logicalWidth = 0.0;

    for (final key in sliceKeys) {
      final renderObject = key.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) continue;
      final size = renderObject.size;
      if (size.width <= 0 || size.height <= 0) continue;
      boundaries.add(renderObject);
      heights.add(size.height);
      if (size.width > logicalWidth) {
        logicalWidth = size.width;
      }
    }

    if (boundaries.isEmpty) {
      throw StateError('No renderable slices found for share image capture');
    }

    final pixelRatio = computeSafePixelRatio(
      logicalWidth: logicalWidth,
      sliceLogicalHeights: heights,
      targetPixelRatio: targetPixelRatio,
    );

    final slices = <ShareImageRgbaSlice>[];
    for (final boundary in boundaries) {
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      try {
        final byteData = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        if (byteData == null) continue;
        final rgba = Uint8List.fromList(
          byteData.buffer.asUint8List(
            byteData.offsetInBytes,
            byteData.lengthInBytes,
          ),
        );
        slices.add(
          ShareImageRgbaSlice(
            width: image.width,
            height: image.height,
            rgbaBytes: rgba,
          ),
        );
      } finally {
        image.dispose();
      }
    }

    if (slices.isEmpty) {
      throw StateError('Failed to capture RGBA data from share image slices');
    }

    final bgR = (backgroundColor.r * 255.0).round().clamp(0, 255);
    final bgG = (backgroundColor.g * 255.0).round().clamp(0, 255);
    final bgB = (backgroundColor.b * 255.0).round().clamp(0, 255);
    final bgA = (backgroundColor.a * 255.0).round().clamp(0, 255);

    return Isolate.run<Uint8List>(
      () => encodeRgbaSlicesToPng(
        slices: slices,
        backgroundRgba: <int>[bgR, bgG, bgB, bgA],
      ),
    );
  }

  /// 将若干 RGBA 像素切片垂直拼接并编码为标准 8-bit RGBA PNG 字节流。
  static Uint8List encodeRgbaSlicesToPng({
    required List<ShareImageRgbaSlice> slices,
    List<int> backgroundRgba = const <int>[255, 255, 255, 255],
  }) {
    if (slices.isEmpty) {
      throw ArgumentError.value(slices, 'slices', 'Must not be empty');
    }

    var targetWidth = 0;
    var totalHeight = 0;
    for (final slice in slices) {
      if (slice.width <= 0 || slice.height <= 0) continue;
      if (slice.width > targetWidth) targetWidth = slice.width;
      totalHeight += slice.height;
    }
    if (targetWidth <= 0 || totalHeight <= 0) {
      throw ArgumentError('Slices must have positive dimensions');
    }

    final bgR = backgroundRgba.isNotEmpty ? backgroundRgba[0] & 0xFF : 255;
    final bgG = backgroundRgba.length > 1 ? backgroundRgba[1] & 0xFF : 255;
    final bgB = backgroundRgba.length > 2 ? backgroundRgba[2] & 0xFF : 255;
    final bgA = backgroundRgba.length > 3 ? backgroundRgba[3] & 0xFF : 255;

    final rowBytes = targetWidth * 4;
    final scanlineStride = rowBytes + 1; // 首字节为 PNG 滤波类型 0 (None)
    final rawScanlines = Uint8List(totalHeight * scanlineStride);

    var destRow = 0;
    for (final slice in slices) {
      if (slice.width <= 0 || slice.height <= 0) continue;
      final srcRowBytes = slice.width * 4;
      final copyBytes = math.min(srcRowBytes, rowBytes);

      for (var y = 0; y < slice.height; y++) {
        final destBase = destRow * scanlineStride;
        rawScanlines[destBase] = 0; // Filter type 0: None

        final srcStart = y * srcRowBytes;
        final srcEnd = srcStart + copyBytes;
        if (srcEnd <= slice.rgbaBytes.length) {
          rawScanlines.setRange(
            destBase + 1,
            destBase + 1 + copyBytes,
            slice.rgbaBytes,
            srcStart,
          );
        }

        // 若当前切片宽度略小于最大宽度（浮点取整差 1px），用背景色补齐右侧边缘
        for (var x = slice.width; x < targetWidth; x++) {
          final px = destBase + 1 + x * 4;
          rawScanlines[px] = bgR;
          rawScanlines[px + 1] = bgG;
          rawScanlines[px + 2] = bgB;
          rawScanlines[px + 3] = bgA;
        }
        destRow++;
      }
    }

    final compressedData = ZLibCodec(level: 6).encode(rawScanlines);

    final out = BytesBuilder(copy: false);
    // PNG 文件头魔数
    out.add(const <int>[137, 80, 78, 71, 13, 10, 26, 10]);

    // IHDR chunk (13 bytes)
    final ihdr = ByteData(13)
      ..setUint32(0, targetWidth)
      ..setUint32(4, totalHeight)
      ..setUint8(8, 8) // bit depth: 8
      ..setUint8(9, 6) // color type: RGBA (Truecolor with alpha)
      ..setUint8(10, 0) // compression method: deflate
      ..setUint8(11, 0) // filter method: adaptive
      ..setUint8(12, 0); // interlace: none
    _writePngChunk(out, 'IHDR', ihdr.buffer.asUint8List());

    // IDAT chunk
    _writePngChunk(out, 'IDAT', compressedData);

    // IEND chunk
    _writePngChunk(out, 'IEND', const <int>[]);

    return out.takeBytes();
  }

  static void _writePngChunk(
    BytesBuilder out,
    String type,
    List<int> data,
  ) {
    final typeBytes = type.codeUnits;
    final lengthBytes = ByteData(4)..setUint32(0, data.length);
    out.add(lengthBytes.buffer.asUint8List());
    out.add(typeBytes);
    if (data.isNotEmpty) {
      out.add(data);
    }
    final crc = _crc32(typeBytes, data);
    final crcBytes = ByteData(4)..setUint32(0, crc);
    out.add(crcBytes.buffer.asUint8List());
  }

  static final Uint32List _crcTable = _buildCrcTable();

  static Uint32List _buildCrcTable() {
    final table = Uint32List(256);
    for (var n = 0; n < 256; n++) {
      var c = n;
      for (var k = 0; k < 8; k++) {
        if ((c & 1) != 0) {
          c = 0xEDB88320 ^ (c >>> 1);
        } else {
          c = c >>> 1;
        }
      }
      table[n] = c;
    }
    return table;
  }

  static int _crc32(List<int> typeBytes, List<int> data) {
    var crc = 0xFFFFFFFF;
    for (final b in typeBytes) {
      crc = _crcTable[(crc ^ b) & 0xFF] ^ (crc >>> 8);
    }
    for (final b in data) {
      crc = _crcTable[(crc ^ b) & 0xFF] ^ (crc >>> 8);
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }
}
