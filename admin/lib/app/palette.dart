import 'package:flutter/material.dart';

/// Full-palette theme. Light matches `stc-old-frontend/static/js/theme.js`'s
/// "Cream" preset field-for-field; Dark is sourced from the website's own
/// dark theme (`STC-Website-Next`'s `dark-*` Tailwind tokens) rather than
/// the old app's "Blue"/"Dracula" presets, so the accent and surface colors
/// match across frontend and website.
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

const creamPalette = AppPalette(
  name: 'Light',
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

/// Bg/surface/text tiers sourced from the website's `dark-body`/`dark-header`/
/// `dark-text`/`dark-muted` tokens; `bg3`/`bg4`/`border`/`borderH`/`t3` are
/// derived (lightened steps off `bg2`, blended toward `t2`) since the
/// website only needs four dark tones and this app needs more surface
/// granularity. `accent` matches [creamPalette]'s so light and dark agree.
const darkPalette = AppPalette(
  name: 'Dark',
  bg: Color(0xFF15100D),
  bg2: Color(0xFF1C1512),
  bg3: Color(0xFF2A2320),
  bg4: Color(0xFF3C3633),
  border: Color(0xFF433A33),
  borderH: Color(0xFF625850),
  t1: Color(0xFFF2E3D0),
  t2: Color(0xFFB8A996),
  t3: Color(0xFF6F6458),
  accent: Color(0xFFB8621B),
  green: Color(0xFF34D399),
  amber: Color(0xFFF59E0B),
  cyan: Color(0xFF22D3EE),
  red: Color(0xFFEF4444),
  purple: Color(0xFFA78BFA),
  brightness: Brightness.dark,
);

const appPalettes = <String, AppPalette>{
  'light': creamPalette,
  'dark': darkPalette,
};

const defaultPaletteKey = 'light';
