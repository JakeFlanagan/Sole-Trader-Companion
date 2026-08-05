import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stc_frontend_flutter/app/palette.dart';
import 'package:stc_frontend_flutter/app/theme.dart';

void main() {
  test('every preset uses rounded, low-elevation cards (dense/data-forward style)', () {
    for (final palette in appPalettes.values) {
      final theme = buildThemeFromPalette(palette);
      final cardShape = theme.cardTheme.shape as RoundedRectangleBorder?;
      expect(cardShape, isNotNull);
      expect((cardShape!.borderRadius as BorderRadius).topLeft.x, 10);
      expect(theme.cardTheme.elevation, 0);
    }
  });

  test('every preset uses a flat, surface-colored, non-centered app bar', () {
    for (final palette in appPalettes.values) {
      final theme = buildThemeFromPalette(palette);
      expect(theme.appBarTheme.elevation, 0);
      expect(theme.appBarTheme.centerTitle, false);
      expect(theme.appBarTheme.backgroundColor, palette.bg);
    }
  });

  test('every preset rounds dialogs (12px) and filled buttons (6px, matching the old app\'s .btn)', () {
    for (final palette in appPalettes.values) {
      final theme = buildThemeFromPalette(palette);
      final dialogShape = theme.dialogTheme.shape as RoundedRectangleBorder?;
      expect((dialogShape!.borderRadius as BorderRadius).topLeft.x, 12);

      final buttonShape = theme.filledButtonTheme.style?.shape?.resolve({}) as RoundedRectangleBorder?;
      expect((buttonShape!.borderRadius as BorderRadius).topLeft.x, 6);
    }
  });

  test('Dark is dark, Light is light', () {
    expect(buildThemeFromPalette(darkPalette).brightness, Brightness.dark);
    expect(buildThemeFromPalette(creamPalette).brightness, Brightness.light);
  });

  test('AppColors extension exposes the palette\'s full color set, including derived dim/dark shades', () {
    final theme = buildThemeFromPalette(darkPalette);
    final colors = theme.extension<AppColors>();
    expect(colors, isNotNull);
    expect(colors!.bg, darkPalette.bg);
    expect(colors.t3, darkPalette.t3);
    expect(colors.accent, darkPalette.accent);
    expect(colors.greenDim, darkPalette.green.withValues(alpha: 0.15));
  });

  test('Dark palette is sourced from the website\'s dark theme, sharing the Light palette\'s accent', () {
    expect(darkPalette.bg, const Color(0xFF15100D));
    expect(darkPalette.accent, creamPalette.accent);
    expect(darkPalette.red, const Color(0xFFEF4444));
  });
}
