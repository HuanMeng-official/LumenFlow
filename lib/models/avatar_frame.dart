/// 头像框预设风格分类。
enum AvatarFrameCategory {
  /// 精致克制风（液态棱镜）
  refined,

  /// 个性/二次元风（樱花物语、软萌猫耳、幻蝶轻舞）
  expressive,
}

/// 全局内置动态头像框预设。
///
/// 全部采用纯 Flutter `CustomPainter` 矢量绘制，无需额外位图资源，
/// 在任意尺寸（侧栏、聊天气泡、设置页、个人资料页）均保持清晰锐利。
enum AvatarFrame {
  none(
    id: 'none',
    category: AvatarFrameCategory.refined,
    isAnimated: false,
  ),
  liquidGlass(
    id: 'liquid_glass',
    category: AvatarFrameCategory.refined,
    isAnimated: true,
  ),
  sakura(
    id: 'sakura',
    category: AvatarFrameCategory.expressive,
    isAnimated: true,
  ),
  catEars(
    id: 'cat_ears',
    category: AvatarFrameCategory.expressive,
    isAnimated: true,
  ),
  butterfly(
    id: 'butterfly',
    category: AvatarFrameCategory.expressive,
    isAnimated: true,
  );

  const AvatarFrame({
    required this.id,
    required this.category,
    required this.isAnimated,
  });

  final String id;
  final AvatarFrameCategory category;
  final bool isAnimated;

  static AvatarFrame fromId(String? id) {
    if (id == null || id.isEmpty) return AvatarFrame.none;
    for (final frame in AvatarFrame.values) {
      if (frame.id == id) return frame;
    }
    return AvatarFrame.none;
  }
}
