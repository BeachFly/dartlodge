import 'package:flutter/material.dart' as flutter_material;
import 'package:material_ui/material_ui.dart';

import 'package:dart_lodge/core/utils/app_theme.dart';

ThemeData materialUiTestTheme({bool dark = false}) {
  final base = dark
      ? ThemeData.dark(useMaterial3: true)
      : ThemeData.light(useMaterial3: true);
  final appColorScheme =
      (dark ? AppTheme.dark() : AppTheme.light()).colorScheme;
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: appColorScheme.primary,
      onPrimary: appColorScheme.onPrimary,
      primaryContainer: appColorScheme.primaryContainer,
      onPrimaryContainer: appColorScheme.onPrimaryContainer,
      primaryFixed: appColorScheme.primaryFixed,
      primaryFixedDim: appColorScheme.primaryFixedDim,
      onPrimaryFixed: appColorScheme.onPrimaryFixed,
      secondary: appColorScheme.secondary,
      onSecondary: appColorScheme.onSecondary,
      secondaryContainer: appColorScheme.secondaryContainer,
      onSecondaryContainer: appColorScheme.onSecondaryContainer,
      error: appColorScheme.error,
      onError: appColorScheme.onError,
      errorContainer: appColorScheme.errorContainer,
      onErrorContainer: appColorScheme.onErrorContainer,
      surface: appColorScheme.surface,
      onSurface: appColorScheme.onSurface,
      surfaceContainerLowest: appColorScheme.surfaceContainerLowest,
      surfaceContainerLow: appColorScheme.surfaceContainerLow,
      surfaceContainer: appColorScheme.surfaceContainer,
      surfaceContainerHigh: appColorScheme.surfaceContainerHigh,
      surfaceContainerHighest: appColorScheme.surfaceContainerHighest,
      surfaceBright: appColorScheme.surfaceBright,
      onSurfaceVariant: appColorScheme.onSurfaceVariant,
      outline: appColorScheme.outline,
      outlineVariant: appColorScheme.outlineVariant,
      scrim: appColorScheme.scrim,
    ),
  );
}

Widget withFlutterAppTheme(BuildContext context, Widget? child) =>
    wrapWithFlutterAppTheme(context, child);

Widget Function(BuildContext, Widget?) flutterAppThemeBuilder({
  bool dark = false,
}) =>
    (context, child) =>
        wrapWithFlutterAppTheme(context, child, dark: dark);

Widget wrapWithFlutterAppTheme(
  BuildContext context,
  Widget? child, {
  bool dark = false,
}) =>
    flutter_material.Theme(
      data: dark ? AppTheme.dark() : AppTheme.light(),
      child: child ?? const flutter_material.SizedBox.shrink(),
    );
