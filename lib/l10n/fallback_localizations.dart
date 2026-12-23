import 'package:cupertino_ui/cupertino_ui.dart';
/*
 * liquid_glass_widgets 1.26.x 内部仍使用 package:flutter/cupertino.dart，
 * 需保留对应的文言文 CupertinoLocalizations 兜底委托。
 */
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' as flutter_cupertino;
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_l10n;
import 'package:material_ui/material_ui.dart';

class FallbackMaterialLocalizationsDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'lzh';

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    return await GlobalMaterialLocalizations.delegate.load(const Locale('zh', 'TW'));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<MaterialLocalizations> old) => false;
}

class FallbackCupertinoLocalizationsDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'lzh';

  @override
  Future<CupertinoLocalizations> load(Locale locale) async {
    return await GlobalCupertinoLocalizations.delegate.load(const Locale('zh', 'TW'));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<CupertinoLocalizations> old) => false;
}

/// 为 liquid_glass_widgets 内部引用的 package:flutter/cupertino.dart 提供文言文（lzh）本地化兜底。
class FallbackFlutterCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<flutter_cupertino.CupertinoLocalizations> {
  const FallbackFlutterCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'lzh';

  @override
  Future<flutter_cupertino.CupertinoLocalizations> load(Locale locale) {
    // ignore: deprecated_member_use
    return flutter_l10n.GlobalCupertinoLocalizations.delegate
        .load(const Locale('zh', 'TW'));
  }

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<flutter_cupertino.CupertinoLocalizations>
        old,
  ) =>
      false;
}

