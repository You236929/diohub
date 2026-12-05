import 'package:diohub/app/api_handler/dio.dart';
import 'package:diohub/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:diohub/common/bottom_sheet/url_actions.dart';
import 'package:diohub/common/const/app_info.dart';
import 'package:diohub/common/const/version_info.dart';
import 'package:diohub/common/misc/app_scroll_view.dart';
import 'package:diohub/common/misc/button.dart';
import 'package:diohub/common/misc/info_card.dart';
import 'package:diohub/common/misc/profile_card.dart';
import 'package:diohub/common/misc/repository_card.dart';
import 'package:diohub/utils/http_to_api.dart';
import 'package:diohub/view/settings/widgets/color_setting_card.dart';
import 'package:diohub/view/settings/widgets/language_setting_card.dart';
import 'package:diohub/view/settings/widgets/locale_setting_card.dart';
import 'package:diohub/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:auto_route/auto_route.dart';
import 'package:package_info_plus/package_info_plus.dart';

@RoutePage()
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController controller;

  @override
  void initState() {
    controller = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  Widget build(final BuildContext context) => AppScrollView(
        scrollViewAppBar: ScrollViewAppBar(
          expandedHeight: 180,
          collapsedHeight: 60,
          appBarWidget: AppInfoWidget(
            axis: Axis.horizontal,
            logoSize: 30,
            nameSize: Theme.of(context).textTheme.titleLarge!.fontSize!,
          ),
          flexibleBackgroundWidget: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppInfoWidget(
                axis: Axis.horizontal,
                logoSize: 45,
                nameSize: 30,
              ),
              VersionInfoWidget(),
              // Padding(
              //   padding: const EdgeInsets.symmetric(horizontal: 8),
              //   child: Text(
              //     'App Settings',
              //     style: Theme.of(context).textTheme.headlineSmall,
              //   ),
              // ),
              // Row(
              //   children: const [
              //     VersionInfoWidget(),
              //   ],
              // ),
            ],
          ),
          bottomPadding: 60,
          tabController: controller,
          tabs: <String>[
            context.l10n.t('settings_general'),
            context.l10n.t('settings_about'),
          ],
        ),
        tabController: controller,
        // childrenColor:
        //     Provider.of<PaletteSettings>(context).currentSetting.primary,
        tabViews: const <Widget>[
          _GeneralSettings(),
          _About(),
        ],
      );
}

class _GeneralSettings extends StatelessWidget {
  const _GeneralSettings();

  @override
  Widget build(final BuildContext context) => SingleChildScrollView(
        child: Column(
          children: <Widget>[
            const SizedBox(
              height: 8,
            ),
            const LocaleSettingCard(),
            const FontSettingCard(),
            const ColorSettingCard(),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: StringButton(
                onTap: () async {
                  await showDialog(
                    context: context,
                    builder: (final BuildContext context) => AlertDialog(
                      title: Text(
                        context.l10n.t('Log Out?'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      actions: <Widget>[
                        MaterialButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text(context.l10n.t('Cancel')),
                        ),
                        MaterialButton(
                          onPressed: () {
                            BlocProvider.of<AuthenticationBloc>(context)
                                .add(LogOut());
                            Navigator.pop(context);
                          },
                          child: Text(
                            context.l10n.t('Confirm'),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                title: context.l10n.t('Log Out'),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: StringButton(
                // color: Provider.of<PaletteSettings>(context)
                //     .currentSetting
                //     .secondary,
                onTap: BaseAPIHandler.clearCache,
                title: context.l10n.t('Clear Cache'),
              ),
            ),
          ],
        ),
      );
}

class _About extends StatelessWidget {
  const _About();

  @override
  Widget build(final BuildContext context) => SingleChildScrollView(
        child: Column(
          children: <Widget>[
            InfoCard(
              title: context.l10n.t('Repository'),
              child: RepoCardLoading(
                toRepoAPIResource('https://github.com/NamanShergill/diohub'),
                'diohub',
              ),
            ),
            InfoCard(
              title: context.l10n.t('Maintained By'),
              child: const ProfileCardLoading(
                'NamanShergill',
                compact: true,
              ),
            ),
            MenuInfoCard(
              title: context.l10n.t('Bugs or Suggestions?'),
              menuBuilder: (final BuildContext context) => URLActions(
                uri: Uri.parse(
                  'https://github.com/NamanShergill/diohub/issues',
                ),
              ).menuItems,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(context.l10n.t('Let me know at')),
                  ),
                  Divider(),
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            'https://github.com/NamanShergill/diohub/issues',
                            style: TextStyle(
                              color: Colors.blue,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(8),
              child: StringButton(
                // color: Provider.of<PaletteSettings>(context)
                //     .currentSetting
                //     .secondary,
                onTap: () async {
                  final PackageInfo packageInfo =
                      await PackageInfo.fromPlatform();
                  if (context.mounted) {
                    showLicensePage(
                      context: context,
                      applicationIcon: const AppLogoWidget(
                        size: 50,
                      ),
                      applicationName: 'DioHub',
                      applicationVersion: packageInfo.version,
                    );
                  }
                  // AutoRouter.of(context).push(const DependenciesScreenRoute());
                },
                title: context.l10n.t('Licenses'),
              ),
            ),
          ],
        ),
      );
}
