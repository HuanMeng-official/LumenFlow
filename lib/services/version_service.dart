import 'dart:io';

/// 版本信息服务，用于获取应用版本和构建信息
class VersionService {
  VersionService({this.appVersionOverride, this.buildDateOverride});

  /// 默认应用版本号（仅在直接 `flutter run` 或未通过构建脚本注入 `--dart-define=APP_VERSION=...` 时回退使用）。
  static const String defaultAppVersion = '4.2.0';

  /*
   * 应用版本号，由构建脚本通过 --dart-define=APP_VERSION=x.y.z 注入。
   *
   * 避免将完整 pubspec.yaml 作为运行时资产打入安装包；
   * 若注入值携带 +buildNumber 后缀（如 4.2.0+420），自动剥离构建号。
   */
  static const String _injectedAppVersion =
      String.fromEnvironment('APP_VERSION', defaultValue: '');

  /*
   * 构建日期，由构建脚本通过 --dart-define=BUILD_DATE=yyyy-MM-dd 注入。
   *
   * 这是一个编译期常量。构建时刻只有构建脚本知道，运行时无从获取，
   * 因此不能用 DateTime.now() —— 那样得到的是"这次启动的时间"，
   * 每次重启都会变，看起来就像日期在每日刷新。
   *
   * 直接跑 flutter run 或不经脚本执行 flutter build 时该值为空串，
   * 此时回退到可执行文件时间戳。
   */
  static const String _injectedBuildDate =
      String.fromEnvironment('BUILD_DATE', defaultValue: '');

  final String? appVersionOverride;
  final String? buildDateOverride;

  // 构建日期缓存，避免重复读取可执行文件状态
  String? _cachedBuildDate;

  /// 解析并规范化版本号：去除空白与 `+buildNumber` 后缀，为空时回退至 [defaultAppVersion]。
  static String resolveAppVersion(String rawVersion) {
    final trimmed = rawVersion.trim();
    if (trimmed.isEmpty) {
      return defaultAppVersion;
    }
    final withoutBuild = trimmed.split('+').first.trim();
    return withoutBuild.isNotEmpty ? withoutBuild : defaultAppVersion;
  }

  /// 当前编译期解析后的应用版本号。
  static String get currentAppVersion => resolveAppVersion(_injectedAppVersion);

  /// 获取应用版本号
  Future<String> getAppVersion() async {
    final override = appVersionOverride;
    if (override != null) {
      return resolveAppVersion(override);
    }
    return currentAppVersion;
  }

  /// 获取构建日期
  /// 格式化为YYYY-MM-DD
  Future<String> getBuildDate() async {
    if (_cachedBuildDate != null) {
      return _cachedBuildDate!;
    }

    final injected = (buildDateOverride ?? _injectedBuildDate).trim();
    _cachedBuildDate = injected.isNotEmpty
        ? injected
        : await _buildDateFromExecutable();

    return _cachedBuildDate!;
  }

  /*
   * 回退方案：取可执行文件的修改时间
   *
   * 桌面平台上该文件在构建时写出，时间戳接近真实构建时间；
   * Android 上指向已解压的 libapp.so，时间戳是安装时间。
   * 仅用于未经构建脚本的开发构建。
   */
  Future<String> _buildDateFromExecutable() async {
    try {
      final stat = await File(Platform.resolvedExecutable).stat();
      return _formatDate(stat.modified);
    } catch (e) {
      return '';
    }
  }

  static String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  /// 获取完整的版本信息
  /// 包含版本号和构建日期
  Future<Map<String, String>> getVersionInfo() async {
    final version = await getAppVersion();
    final buildDate = await getBuildDate();

    return {
      'version': version,
      'buildDate': buildDate,
    };
  }
}
