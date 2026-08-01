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

  test('Blue and Dracula are dark, Cream is light - matching the old app\'s own preset brightnesses', () {
    expect(buildThemeFromPalette(bluePalette).brightness, Brightness.dark);
    expect(buildThemeFromPalette(draculaPalette).brightness, Brightness.dark);
    expect(buildThemeFromPalette(creamPalette).brightness, Brightness.light);
  });

  test('AppColors extension exposes the palette\'s full color set, including derived dim/dark shades', () {
    final theme = buildThemeFromPalette(bluePalette);
    final colors = theme.extension<AppColors>();
    expect(colors, isNotNull);
    expect(colors!.bg, bluePalette.bg);
    expect(colors.t3, bluePalette.t3);
    expect(colors.accent, bluePalette.accent);
    expect(colors.greenDim, bluePalette.green.withValues(alpha: 0.15));
  });

  test('Blue palette matches the old app\'s exact default hex values', () {
    expect(bluePalette.bg, const Color(0xFF0A1628));
    expect(bluePalette.accent, const Color(0xFF34D399));
    expect(bluePalette.red, const Color(0xFFEF4444));
  });
}
