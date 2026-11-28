import 'package:flutter/widgets.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';

extension L10nExt on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
