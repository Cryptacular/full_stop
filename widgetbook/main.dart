// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

import 'main.directories.g.dart';
import 'support/catalog_addons.dart';

/// Design catalog entrypoint. It is never imported by `lib/`, so the app
/// itself ships no Widgetbook code.
///
/// Run it with: `fvm flutter run -t widgetbook/main.dart`
/// After adding or renaming a use case, regenerate the directory list with:
/// `fvm dart run build_runner build -d`
@App()
void main() {
  runApp(
    Widgetbook.material(directories: directories, addons: catalogAddons()),
  );
}
