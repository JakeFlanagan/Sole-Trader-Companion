import 'package:flutter/material.dart';

/// Full-palette theme, matching `stc-old-frontend/static/js/theme.js`'s
/// customizable CSS custom properties (`--bg`/`--bg2`/.../`--accent`/status
/// colors) field-for-field, so this app's presets are pixel-value
/// equivalents of that app's "Blue"/"Cream"/"Dracula" theme presets rather
/// than a fresh, unrelated color scheme.
class AppPalette {
  const AppPalette({
    required this.name,
    required this.bg,
    required this.bg2,
    required this.bg3,
    required this.bg4,
    required this.border,
    required this.borderH,
    required this.t1,
    required this.t2,
    required this.t3,
    required this.accent,
    required this.green,
    required this.amber,
    required this.cyan,
    required this.red,
    required this.purple,
    required this.brightness,
  });

  final String name;
  final Color bg;
  final Color bg2;
  final Color bg3;
  final Color bg4;
  final Color border;
  final Color borderH;
  final Color t1;
  final Color t2;
  final Color t3;
  final Color accent;
  final Color green;
  final Color amber;
  final Color cyan;
  final Color red;
  final Color purple;
  final Brightness brightness;

  /// Derived "pressed/hover" shade of [accent] - mirrors `shade(accent, -0.12)`
  /// (theme.js), a 12% mix toward black.
  Color get accentDark => Color.lerp(accent, Colors.black, 0.12)!;

  /// A translucent wash of a status color for badge backgrounds - mirrors
  /// `dimOf()` (theme.js): `rgba(r,g,b,0.15)`.
  Color dim(Color c) => c.withValues(alpha: 0.15);
}

const bluePalette = AppPalette(
  name: 'Blue',
  bg: Color(0xFF0A1628),
  bg2: Color(0xFF0F1D32),
  bg3: Color(0xFF152742),
  bg4: Color(0xFF1C3154),
  border: Color(0xFF1E3A5F),
  borderH: Color(0xFF2A5080),
  t1: Color(0xFFE2E8F0),
  t2: Color(0xFF8899B3),
  t3: Color(0xFF506580),
  accent: Color(0xFF34D399),
  green: Color(0xFF34D399),
  amber: Color(0xFFF59E0B),
  cyan: Color(0xFF22D3EE),
  red: Color(0xFFEF4444),
  purple: Color(0xFFA78BFA),
  brightness: Brightness.dark,
);

const creamPalette = AppPalette(
  name: 'Cream',
  bg: Color(0xFFF5F0E6),
  bg2: Color(0xFFEFE8D8),
  bg3: Color(0xFFE8DDC7),
  bg4: Color(0xFFDDD0B3),
  border: Color(0xFFD8CBB0),
  borderH: Color(0xFFC2AB7E),
  t1: Color(0xFF2B2620),
  t2: Color(0xFF6B5F4F),
  t3: Color(0xFF948566),
  accent: Color(0xFFB8621B),
  green: Color(0xFF2F9E5B),
  amber: Color(0xFFC17D11),
  cyan: Color(0xFF0E7C8C),
  red: Color(0xFFC23B3B),
  purple: Color(0xFF7C5CBF),
  brightness: Brightness.light,
);

const draculaPalette = AppPalette(
  name: 'Dracula',
  bg: Color(0xFF282A36),
  bg2: Color(0xFF242530),
  bg3: Color(0xFF343746),
  bg4: Color(0xFF44475A),
  border: Color(0xFF44475A),
  borderH: Color(0xFF6272A4),
  t1: Color(0xFFF8F8F2),
  t2: Color(0xFFC2C5D6),
  t3: Color(0xFF6272A4),
  accent: Color(0xFFBD93F9),
  green: Color(0xFF50FA7B),
  amber: Color(0xFFFFB86C),
  cyan: Color(0xFF8BE9FD),
  red: Color(0xFFFF5555),
  purple: Color(0xFFBD93F9),
  brightness: Brightness.dark,
);

const appPalettes = <String, AppPalette>{
  'blue': bluePalette,
  'cream': creamPalette,
  'dracula': draculaPalette,
};

const defaultPaletteKey = 'blue';
