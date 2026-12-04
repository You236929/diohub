import 'package:diohub/common/misc/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:diohub/l10n/app_localizations.dart';

enum PageStatus { loading, loaded, error }

class LoadingWrapper extends StatelessWidget {
  const LoadingWrapper({
    required this.builder,
    required this.status,
    super.key,
    this.loadingBuilder,
    this.errorBuilder,
  });
  final WidgetBuilder builder;
  final WidgetBuilder? loadingBuilder;
  final WidgetBuilder? errorBuilder;
  final PageStatus status;

  @override
  Widget build(final BuildContext context) {
    switch (status) {
      case PageStatus.loaded:
        return builder(context);
      case PageStatus.loading:
        return loadingBuilder != null
            ? loadingBuilder!(context)
            : const LoadingIndicator();
      case PageStatus.error:
        return errorBuilder != null
            ? errorBuilder!(context)
            : Text(context.l10n.t('Something went wrong.'));
    }
  }
}
