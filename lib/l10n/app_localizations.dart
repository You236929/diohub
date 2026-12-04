import 'dart:convert';

import 'package:diohub/app/settings/base.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 支持的语言列表，顺序决定系统语言协商时的优先级。
const List<Locale> supportedAppLocales = <Locale>[
  Locale('en'),
  Locale('zh', 'CN'),
  Locale('zh', 'TW'),
];

/// 语言偏好：`system` / `en` / `zh_CN` / `zh_TW`，存在 shared_prefs 里。
class AppLocaleSettings extends Settings<String> {
  AppLocaleSettings()
      : super('app_locale', defaultSetting: 'system', formatVer: 0);

  /// `null` 表示跟随系统。
  Locale? get locale => switch (currentSetting) {
        'en' => const Locale('en'),
        'zh_CN' => const Locale('zh', 'CN'),
        'zh_TW' => const Locale('zh', 'TW'),
        _ => null,
      };

  @override
  String toType(final String data) => data;

  @override
  String toPrefData() => currentSetting;
}

/// 极简 JSON 文案表：`assets/i18n/<code>.json`，值为扁平的 key-value。
class AppLocalizations {
  AppLocalizations(this.locale, this._values);

  final Locale locale;
  final Map<String, String> _values;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(final BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizations(const Locale('en'), const <String, String>{});

  /// 取文案；缺键时回退到 key 本身，便于渐进式替换硬编码文案。
  String t(final String key, [final Map<String, String>? args]) {
    var value = _values[key] ?? key;
    if (args != null) {
      args.forEach((final String k, final String v) {
        value = value.replaceAll('{$k}', v);
      });
    }
    return value;
  }

  static String assetFor(final Locale locale) {
    if (locale.languageCode == 'zh') {
      final String script = locale.scriptCode ?? '';
      final String country = locale.countryCode ?? '';
      if (script == 'Hant' ||
          country == 'TW' ||
          country == 'HK' ||
          country == 'MO') {
        return 'zh_TW';
      }
      return 'zh_CN';
    }
    return 'en';
  }

  static Future<AppLocalizations> load(final Locale locale) async {
    final String code = assetFor(locale);
    final Map<String, String> values = <String, String>{};
    try {
      final String data = await rootBundle.loadString('assets/i18n/$code.json');
      values.addAll(
        Map<String, String>.from(jsonDecode(data) as Map<dynamic, dynamic>),
      );
    } on Object {
      // 资源缺失时保持空表，走 key 回退。
    }
    if (code != 'en') {
      try {
        final String data = await rootBundle.loadString('assets/i18n/en.json');
        final Map<String, String> en = Map<String, String>.from(
          jsonDecode(data) as Map<dynamic, dynamic>,
        );
        en.forEach((final String k, final String v) {
          values.putIfAbsent(k, () => v);
        });
      } on Object {
        // 忽略：英文回退表缺失不影响启动。
      }
    }
    return AppLocalizations(locale, values);
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(final Locale locale) => supportedAppLocales
      .any((final Locale l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(final Locale locale) =>
      AppLocalizations.load(locale);

  @override
  bool shouldReload(final _AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
