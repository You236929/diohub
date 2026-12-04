import 'package:diohub/l10n/app_localizations.dart';
import 'package:diohub/common/misc/app_dialog.dart';
import 'package:diohub/common/misc/info_card.dart';
import 'package:diohub/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// 语言切换卡片：系统 / English / 简体中文 / 繁體中文。
class LocaleSettingCard extends StatelessWidget {
  const LocaleSettingCard({super.key});

  static const Map<String, String> _options = <String, String>{
    'system': 'language_system',
    'en': 'language_en',
    'zh_CN': 'language_zh_cn',
    'zh_TW': 'language_zh_tw',
  };

  @override
  Widget build(final BuildContext context) {
    final AppLocaleSettings settings = Provider.of<AppLocaleSettings>(context);
    final String currentLabel =
        context.l10n.t(_options[settings.currentSetting] ?? 'language_system');

    return InfoCard(
      title: context.l10n.t('settings_app_language'),
      trailing: const Icon(Icons.translate_rounded),
      onTap: () async {
        await showDialog<Object>(
          context: context,
          builder: (final BuildContext dialogContext) => AppDialog(
            title: dialogContext.l10n.t('settings_app_language'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final MapEntry<String, String> entry in _options.entries)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Divider(),
                      RadioListTile<String>.adaptive(
                        value: entry.key,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 8),
                        title: Text(dialogContext.l10n.t(entry.value)),
                        groupValue: settings.currentSetting,
                        activeColor: dialogContext.colorScheme.primary,
                        onChanged: (final String? value) {
                          if (value != null) {
                            context.read<AppLocaleSettings>().updateData(value);
                          }
                          Navigator.pop(dialogContext);
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Text(currentLabel),
      ),
    );
  }
}
