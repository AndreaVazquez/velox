import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  /// Interface strings for the current locale.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
