import 'package:flutter/material.dart';

import 'palette.dart';

/// Every color a widget might need that Material 3's [ColorScheme] has no
/// slot for (the old app's `--t3` muted text, `--bg4` hover surface, status
/// colors and their `-dim`/`-b` derived shades for badges/pipeline fills).
/// Fetch via [appColorsOf], not `Theme.of(context).extension<AppColors>()!`
/// directly - plenty of widget tests host screens in a bare `MaterialApp`
/// with no `theme:` at all (this project's established convention, not
/// something worth rewriting site-wide), which would otherwise null-check
/// crash on the very first Inventory row.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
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
    required this.accentDark,
    required this.green,
    required this.greenDim,
    required this.amber,
    required this.amberDim,
    required this.cyan,
    required this.cyanDim,
    required this.red,
    required this.redDim,
    required this.purple,
    required this.purpleDim,
  });

  factory AppColors.fromPalette(AppPalette p) {
    return AppColors(
      bg: p.bg,
      bg2: p.bg2,
      bg3: p.bg3,
      bg4: p.bg4,
      border: p.border,
      borderH: p.borderH,
      t1: p.t1,
      t2: p.t2,
      t3: p.t3,
      accent: p.accent,
      accentDark: p.accentDark,
      green: p.green,
      greenDim: p.dim(p.green),
      amber: p.amber,
      amberDim: p.dim(p.amber),
      cyan: p.cyan,
      cyanDim: p.dim(p.cyan),
      red: p.red,
      redDim: p.dim(p.red),
      purple: p.purple,
      purpleDim: p.dim(p.purple),
    );
  }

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
  final Color accentDark;
  final Color green;
  final Color greenDim;
  final Color amber;
  final Color amberDim;
  final Color cyan;
  final Color cyanDim;
  final Color red;
  final Color redDim;
  final Color purple;
  final Color purpleDim;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) => this;
}

/// Builds a [ThemeData] whose Material 3 [ColorScheme] and component themes
/// are all derived from [palette] - matching
/// `stc-old-frontend/static/style.css`'s look (dense panels/cards, flat
/// buttons, badge pills, segmented pipeline bars) rather than default
/// Material 3 styling.
AppColors appColorsOf(BuildContext context) {
  return Theme.of(context).extension<AppColors>() ?? AppColors.fromPalette(creamPalette);
}

ThemeData buildThemeFromPalette(AppPalette palette) {
  final colorScheme = ColorScheme(
    brightness: palette.brightness,
    primary: palette.accent,
    onPrimary: Colors.white,
    secondary: palette.cyan,
    onSecondary: palette.brightness == Brightness.dark ? Colors.black : Colors.white,
    error: palette.red,
    onError: Colors.white,
    surface: palette.bg,
    onSurface: palette.t1,
    surfaceContainerLow: palette.bg2,
    surfaceContainer: palette.bg2,
    surfaceContainerHigh: palette.bg3,
    surfaceContainerHighest: palette.bg4,
    onSurfaceVariant: palette.t2,
    outline: palette.border,
    outlineVariant: palette.borderH,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: palette.brightness,
    colorScheme: colorScheme,
    // Named explicitly so the engine uses the copy bundled in pubspec.yaml.
    // Left unset, CanvasKit resolves its default Roboto by downloading it
    // from fonts.gstatic.com on every page load, which put a Google request
    // in front of every user. See the fonts: block in pubspec.yaml.
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: palette.bg,
    visualDensity: VisualDensity.compact,
    extensions: [AppColors.fromPalette(palette)],
    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: palette.bg,
      foregroundColor: palette.t1,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: palette.bg2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: palette.border),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.bg2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    listTileTheme: ListTileThemeData(
      dense: true,
      textColor: palette.t1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.accent,
        foregroundColor: Colors.white,
        // Horizontal padding too: with vertical only, a button that isn't
        // stretched to full width (a dialog's Test & Save) hugs its label.
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.t1,
        side: BorderSide(color: palette.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.bg,
      isDense: true,
      // Fixed (not "auto") floating-label behavior: a DropdownButton wrapped
      // in InputDecorator always has a value, so its label floats up
      // permanently, while an empty TextField's label sits inline until
      // focused - "auto" made dropdowns and text fields different heights
      // depending on field state. Forcing "always" keeps every field/dropdown
      // the same height regardless of content.
      floatingLabelBehavior: FloatingLabelBehavior.always,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelStyle: TextStyle(color: palette.t3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: palette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: palette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: palette.accent),
      ),
    ),
    dividerTheme: DividerThemeData(color: palette.border),
    // Selected segment: the cyan fill with onSecondary text. Left to
    // Material's defaults the text stayed white on dark mode's bright cyan
    // (the Calculator's "I net this"), which was hard to read. Light mode
    // is unchanged: white on the darker teal.
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? palette.cyan : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? colorScheme.onSecondary : palette.t1,
        ),
        iconColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? colorScheme.onSecondary : palette.t1,
        ),
      ),
    ),
    // ExpansionTile draws its own top/bottom border by default while
    // expanded, using Material's default divider color rather than
    // palette.border. Stacked directly against neighbouring sections (or
    // an explicit Divider) that reads as a doubled/mismatched line, so
    // suppress it and let explicit Dividers own section separation.
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
    ),
    drawerTheme: DrawerThemeData(backgroundColor: palette.bg2),
    textTheme: Typography.material2021(platform: TargetPlatform.linux)
        .black
        .apply(bodyColor: palette.t1, displayColor: palette.t1),
  );
}
