import 'package:auto_route/auto_route.dart';
import 'package:diohub/providers/base_provider.dart';
import 'package:diohub/l10n/app_localizations.dart';
import 'package:diohub/providers/users/current_user_provider.dart';
import 'package:diohub/utils/utils.dart';
import 'package:diohub/routes/router.gr.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dynamic_tabs/flutter_dynamic_tabs.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:provider/provider.dart';

/// Shows the grouped navigation menu used by the collapsed home app bar.
///
/// Mirrors the upstream DioHub layout: a "Primary" group for the feed tabs
/// (Feed / Issues / Pull Requests / Inbox), a "Content" group for
/// Organizations and Repositories, and an "Account" group for Profile and
/// App Settings.
Future<void> showHomeMenu(
  final BuildContext context,
  final DynamicTabsController tabsController,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (final BuildContext sheetContext) {
      final login = sheetContext.provider<CurrentUserProvider>().data.login;
      final l10n = sheetContext.l10n;

      void openTab(final String identifier) {
        Navigator.pop(sheetContext);
        tabsController.openTab(identifier);
      }

      void pushPage(final PageRouteInfo<dynamic> route) {
        // 必须先取到 router：pop 之后 sheetContext 已被卸载，
        // AutoRouter.of 会直接抛异常，表现为「点了没反应」。
        final router = AutoRouter.of(sheetContext);
        Navigator.pop(sheetContext);
        router.push(route);
      }

      Widget entry({
        required final IconData icon,
        required final String label,
        required final VoidCallback onTap,
        final Color? color,
      }) =>
          ListTile(
            leading: Icon(icon, size: 22, color: color),
            title: Text(label, style: sheetContext.textTheme.bodyLarge),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
            onTap: onTap,
          );

      Widget sectionTitle(final String title) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
            child: Text(
              title,
              style: sheetContext.textTheme.labelLarge?.copyWith(
                color: sheetContext.colorScheme.onSurfaceVariant,
              ),
            ),
          );

      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 16),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Row(
                  children: <Widget>[
                    ClipOval(
                      child: SizedBox(
                        height: 32,
                        width: 32,
                        child: Image.network(
                          sheetContext
                              .provider<CurrentUserProvider>()
                              .data
                              .avatarUrl
                              .toString(),
                          fit: BoxFit.cover,
                          errorBuilder: (
                            final BuildContext _,
                            final Object __,
                            final StackTrace? ___,
                          ) =>
                              const Icon(Icons.account_circle, size: 32),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        login,
                        style: sheetContext.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              sectionTitle(l10n.t('Primary')),
              entry(
                icon: Octicons.pulse,
                label: l10n.t('Feed'),
                onTap: () => openTab('Events'),
              ),
              entry(
                icon: Octicons.issue_opened,
                label: l10n.t('Issues'),
                onTap: () => openTab('Issues'),
              ),
              entry(
                icon: Octicons.git_pull_request,
                label: l10n.t('Pull Requests'),
                onTap: () => openTab('Pulls'),
              ),
              entry(
                icon: Icons.notifications_rounded,
                label: l10n.t('Inbox'),
                onTap: () => pushPage(const NotificationsRoute()),
              ),
              const Divider(height: 24),
              sectionTitle(l10n.t('Content')),
              entry(
                icon: Octicons.organization,
                label: l10n.t('Organizations'),
                onTap: () => openTab('orgs'),
              ),
              entry(
                icon: Octicons.repo,
                label: l10n.t('Repositories'),
                onTap: () => openTab('repos'),
              ),
              const Divider(height: 24),
              sectionTitle(l10n.t('Account')),
              entry(
                icon: Icons.person_rounded,
                label: l10n.t('Profile'),
                onTap: () => pushPage(UserProfileRoute(login: login)),
              ),
              entry(
                icon: Icons.settings_rounded,
                label: l10n.t('App Settings'),
                onTap: () => pushPage(const SettingsRoute()),
              ),
            ],
          ),
        ),
      );
    },
  );
}
