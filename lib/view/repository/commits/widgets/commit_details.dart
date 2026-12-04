import 'package:auto_route/auto_route.dart';
import 'package:diohub/common/misc/button.dart';
import 'package:diohub/common/misc/info_card.dart';
import 'package:diohub/common/misc/profile_banner.dart';
import 'package:diohub/common/misc/repository_card.dart';
import 'package:diohub/providers/commits/commit_provider.dart';
import 'package:diohub/routes/router.gr.dart';
import 'package:diohub/utils/get_date.dart';
import 'package:diohub/view/repository/commits/widgets/commit_s_h_a_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:diohub/l10n/app_localizations.dart';

class CommitDetails extends StatelessWidget {
  const CommitDetails({super.key});

  @override
  Widget build(final BuildContext context) {
    final CommitProvider commit = Provider.of<CommitProvider>(context);
    final commitData = commit.data;
    final parents = commitData.parents.edges;
    final int additions = commitData.additions;
    final int deletions = commitData.deletions;
    final String commitUrl = commitData.url.toString();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(
            height: 24,
          ),
          InfoCard(
            title: context.l10n.t('Message'),
            child: Row(
              children: <Widget>[
                Flexible(
                  child: Text(
                    commitData.message,
                  ),
                ),
              ],
            ),
          ),
          InfoCard(
            title: context.l10n.t('Made by'),
            child: Row(
              children: <Widget>[
                Flexible(
                  child: ProfileTile.login(
                    avatarUrl: commitData.author?.avatarUrl.toString(),
                    userLogin: commitData.author?.user?.login,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
          InfoCard(
            title: context.l10n.t('Committed'),
            child: Row(
              children: <Widget>[
                Text(
                  getDate(
                    commitData.committedDate.toString(),
                    shorten: false,
                  ),
                ),
              ],
            ),
          ),
          InfoCard(
            title: context.l10n.t('Parents'),
            child: (parents == null || parents.isEmpty)
                ? Row(
                    children: <Widget>[
                      Text(context.l10n.t('No parents.')),
                    ],
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: parents.length,
                    separatorBuilder:
                        (final BuildContext context, final int index) =>
                            const SizedBox(
                      height: 8,
                    ),
                    itemBuilder: (final BuildContext context, final int index) {
                      final node = parents[index]?.node;
                      return CommitSHAButton(
                        node?.oid,
                        node?.url.toString(),
                      );
                    },
                  ),
          ),
          InfoCard(
            title: context.l10n.t('Stats'),
            child: Row(
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(context.l10n
                        .t('Files Changed: ${commit.files?.length ?? 0}')),
                    const SizedBox(
                      height: 8,
                    ),
                    Text(context.l10n
                        .t('Total Changes: ${additions + deletions}')),
                    const SizedBox(
                      height: 8,
                    ),
                    Text(context.l10n.t('Additions: $additions')),
                    const SizedBox(
                      height: 8,
                    ),
                    Text(context.l10n.t('Deletions: $deletions')),
                  ],
                ),
              ],
            ),
          ),
          InfoCard(
            title: context.l10n.t('Repo'),
            child: RepoCardLoading(
              _repoURLFromCommitURL(commitUrl),
              _repoNameFromCommitURL(commitUrl),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Button(
              onTap: () async {
                await AutoRouter.of(context).push(
                  RepositoryRoute(
                    repositoryURL: _repoURLFromCommitURL(commitUrl),
                    initSHA: commitData.oid,
                    index: 2,
                  ),
                );
              },
              child: Text(context.l10n.t('Browse Files')),
            ),
          ),
        ],
      ),
    );
  }
}

String _repoURLFromCommitURL(final String commitURL) {
  final List<String> url = commitURL.split('/');
  return url.sublist(0, url.length - 2).join('/');
}

String _repoNameFromCommitURL(final String commitURL) {
  final List<String> url = commitURL.split('/');
  return url.sublist(url.length - 3, url.length - 2).join('/');
}
