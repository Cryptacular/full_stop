import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'catalog/history_use_cases.dart';
import 'catalog/home_use_cases.dart';
import 'catalog/settings_use_cases.dart';
import 'support/catalog_addons.dart';

/// Design catalog entrypoint. It is never imported by `lib/`, so the app
/// itself ships no Widgetbook code.
///
/// Run it with: `fvm flutter run -t widgetbook/main.dart`
void main() {
  runApp(
    Widgetbook.material(
      directories: [homeUseCases(), historyUseCases(), settingsUseCases()],
      addons: catalogAddons(),
    ),
  );
}
