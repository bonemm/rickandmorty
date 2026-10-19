import 'package:flutter/material.dart';
import 'package:rick_and_morty/ui/core/themes/status_colors.dart';

abstract final class AppTheme {
  /// Цвет портала из мультсериала — из него Material 3 строит всю палитру.
  static const seedColor = Color(0xFF97CE4C);

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness);
    return ThemeData(
      colorScheme: colorScheme,
      extensions: [brightness == Brightness.dark ? StatusColors.dark : StatusColors.light],
      appBarTheme: const AppBarTheme(centerTitle: true),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
