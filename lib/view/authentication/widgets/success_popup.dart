import 'package:diohub/common/animations/scale_expanded_widget.dart';
import 'package:diohub/view/authentication/widgets/base_auth_dialog.dart';
import 'package:flutter/material.dart';
import 'package:diohub/l10n/app_localizations.dart';

class SuccessPopup extends StatelessWidget {
  const SuccessPopup({super.key});
  @override
  Widget build(final BuildContext context) => ScaleExpandedSection(
        child: BaseAuthDialog(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                context.l10n.t('Successful.'),
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall!
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              const Divider(
                height: 32,
              ),
              Text(
                context.l10n.t('Authentication completed successfully.'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const Divider(
                height: 32,
              ),
              Center(
                child: MaterialButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    context.l10n.t('Tap here to close'),
                    style: TextStyle(
                        // color: Provider.of<PaletteSettings>(context)
                        //     .currentSetting
                        //     .baseElements,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
