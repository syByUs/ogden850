import 'package:flutter/material.dart';

/// Epicurean Heritage 设计系统
/// 基于 theme.md 封装，支持 light / dark 双模式
class AppColors {
  AppColors._();

  // ── Brand tokens ──────────────────────────────────────────────
  static const Color harvestGold = Color(0xFFA16207);
  static const Color stoneBlack = Color(0xFF1C1917);
  static const Color paperCream = Color(0xFFFAF6ED);
  static const Color spiceAmber = Color(0xFFB45309);
  static const Color forestGreen = Color(0xFF166534);

  // ── Light surface scale ───────────────────────────────────────
  static const Color surface = Color(0xFFFDF9F0);
  static const Color surfaceDim = Color(0xFFDDDAD1);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF7F3EA);
  static const Color surfaceContainer = Color(0xFFF1EEE5);
  static const Color surfaceContainerHigh = Color(0xFFECE8DF);
  static const Color surfaceContainerHighest = Color(0xFFE6E2D9);
  static const Color surfaceVariant = Color(0xFFE6E2D9);

  // ── Light on-surface ──────────────────────────────────────────
  static const Color onSurface = Color(0xFF1C1C16);
  static const Color onSurfaceVariant = Color(0xFF4D4540);
  static const Color inverseSurface = Color(0xFF31302B);
  static const Color inverseOnSurface = Color(0xFFF4F0E7);

  // ── Light outline ─────────────────────────────────────────────
  static const Color outline = Color(0xFF7E7570);
  static const Color outlineVariant = Color(0xFFD0C4BE);

  // ── Light primary ─────────────────────────────────────────────
  static const Color primary = Color(0xFF000000);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF1E1B19);
  static const Color onPrimaryContainer = Color(0xFF888380);
  static const Color inversePrimary = Color(0xFFCCC5C2);

  // ── Light secondary (Spice Amber) ─────────────────────────────
  static const Color secondary = Color(0xFF9B4500);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFD8A42);
  static const Color onSecondaryContainer = Color(0xFF682C00);

  // ── Light tertiary (Forest Green) ────────────────────────────
  static const Color tertiary = Color(0xFF000000);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF00210B);
  static const Color onTertiaryContainer = Color(0xFF49935C);

  // ── Error ─────────────────────────────────────────────────────
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // ── Dark surface scale (derived from inverse tokens) ─────────
  static const Color darkSurface = Color(0xFF1C1B17);
  static const Color darkSurfaceDim = Color(0xFF141310);
  static const Color darkSurfaceContainerLowest = Color(0xFF0F0E0B);
  static const Color darkSurfaceContainerLow = Color(0xFF24221E);
  static const Color darkSurfaceContainer = Color(0xFF282622);
  static const Color darkSurfaceContainerHigh = Color(0xFF33302C);
  static const Color darkSurfaceContainerHighest = Color(0xFF3E3B37);
  static const Color darkSurfaceVariant = Color(0xFF4D4540);

  // ── Dark on-surface ───────────────────────────────────────────
  static const Color darkOnSurface = Color(0xFFE6E2D9);
  static const Color darkOnSurfaceVariant = Color(0xFFD0C4BE);
  static const Color darkInverseSurface = Color(0xFFE6E2D9);
  static const Color darkInverseOnSurface = Color(0xFF31302B);

  // ── Dark outline ──────────────────────────────────────────────
  static const Color darkOutline = Color(0xFF9A8F89);
  static const Color darkOutlineVariant = Color(0xFF4D4540);

  // ── Dark primary ──────────────────────────────────────────────
  static const Color darkPrimary = Color(0xFFCCC5C2);
  static const Color darkOnPrimary = Color(0xFF1E1B19);
  static const Color darkPrimaryContainer = Color(0xFF4A4643);
  static const Color darkOnPrimaryContainer = Color(0xFFE9E1DD);

  // ── Dark secondary ────────────────────────────────────────────
  static const Color darkSecondary = Color(0xFFFFB68E);
  static const Color darkOnSecondary = Color(0xFF521B00);
  static const Color darkSecondaryContainer = Color(0xFF763300);
  static const Color darkOnSecondaryContainer = Color(0xFFFFDBCA);

  // ── Dark tertiary ─────────────────────────────────────────────
  static const Color darkTertiary = Color(0xFF8BD79B);
  static const Color darkOnTertiary = Color(0xFF00391A);
  static const Color darkTertiaryContainer = Color(0xFF005226);
  static const Color darkOnTertiaryContainer = Color(0xFFA6F4B5);
}

/// 分类颜色（词性标签）
class AppCategoryColors {
  AppCategoryColors._();

  static const Map<String, Color> foreground = {
    'op': Color(0xFF9B4500), // spice-amber 系
    'gt': Color(0xFF166534), // forest-green
    'pt': Color(0xFFA16207), // harvest-gold
    'qg': Color(0xFF4A4643), // stone grey
    'qo': Color(0xFF4D4540), // on-surface-variant
  };

  static const Map<String, Color> background = {
    'op': Color(0xFFFFF3E0),
    'gt': Color(0xFFE8F5E9),
    'pt': Color(0xFFFFF8E1),
    'qg': Color(0xFFF1EEE5),
    'qo': Color(0xFFECE8DF),
  };

  static const Map<String, String> names = {
    'op': 'Operations',
    'gt': 'General Things',
    'pt': 'Picturable Things',
    'qg': 'Qualities (General)',
    'qo': 'Qualities (Opposite)',
  };
}

/// 圆角 tokens（对应 theme.md rounded）
class AppRadius {
  AppRadius._();

  static const double sm = 2.0; // 0.125rem
  static const double md = 6.0; // 0.375rem
  static const double lg = 8.0; // 0.5rem
  static const double xl = 12.0; // 0.75rem
  static const double full = 9999.0;

  static BorderRadius get smBorder => BorderRadius.circular(sm);
  static BorderRadius get mdBorder => BorderRadius.circular(md);
  static BorderRadius get lgBorder => BorderRadius.circular(lg);
  static BorderRadius get xlBorder => BorderRadius.circular(xl);
}

/// 间距 tokens（对应 theme.md spacing，unit=8px）
class AppSpacing {
  AppSpacing._();

  static const double unit = 8.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

/// 主题入口
class AppTheme {
  AppTheme._();

  // ── Light ColorScheme ─────────────────────────────────────────
  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: AppColors.onSecondaryContainer,
    tertiary: AppColors.tertiary,
    onTertiary: AppColors.onTertiary,
    tertiaryContainer: AppColors.tertiaryContainer,
    onTertiaryContainer: AppColors.onTertiaryContainer,
    error: AppColors.error,
    onError: AppColors.onError,
    errorContainer: AppColors.errorContainer,
    onErrorContainer: AppColors.onErrorContainer,
    surface: AppColors.surface,
    onSurface: AppColors.onSurface,
    onSurfaceVariant: AppColors.onSurfaceVariant,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineVariant,
    inverseSurface: AppColors.inverseSurface,
    onInverseSurface: AppColors.inverseOnSurface,
    inversePrimary: AppColors.inversePrimary,
    surfaceContainerLowest: AppColors.surfaceContainerLowest,
    surfaceContainerLow: AppColors.surfaceContainerLow,
    surfaceContainer: AppColors.surfaceContainer,
    surfaceContainerHigh: AppColors.surfaceContainerHigh,
    surfaceContainerHighest: AppColors.surfaceContainerHighest,
  );

  // ── Dark ColorScheme ──────────────────────────────────────────
  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    primaryContainer: AppColors.darkPrimaryContainer,
    onPrimaryContainer: AppColors.darkOnPrimaryContainer,
    secondary: AppColors.darkSecondary,
    onSecondary: AppColors.darkOnSecondary,
    secondaryContainer: AppColors.darkSecondaryContainer,
    onSecondaryContainer: AppColors.darkOnSecondaryContainer,
    tertiary: AppColors.darkTertiary,
    onTertiary: AppColors.darkOnTertiary,
    tertiaryContainer: AppColors.darkTertiaryContainer,
    onTertiaryContainer: AppColors.darkOnTertiaryContainer,
    error: AppColors.error,
    onError: AppColors.onError,
    errorContainer: AppColors.errorContainer,
    onErrorContainer: AppColors.onErrorContainer,
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkOnSurface,
    onSurfaceVariant: AppColors.darkOnSurfaceVariant,
    outline: AppColors.darkOutline,
    outlineVariant: AppColors.darkOutlineVariant,
    inverseSurface: AppColors.darkInverseSurface,
    onInverseSurface: AppColors.darkInverseOnSurface,
    inversePrimary: AppColors.primary,
    surfaceContainerLowest: AppColors.darkSurfaceContainerLowest,
    surfaceContainerLow: AppColors.darkSurfaceContainerLow,
    surfaceContainer: AppColors.darkSurfaceContainer,
    surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
    surfaceContainerHighest: AppColors.darkSurfaceContainerHighest,
  );

  static ThemeData _buildTheme(ColorScheme cs) => ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: cs.surface,
      foregroundColor: cs.onSurface,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.lgBorder),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
    ),
    inputDecorationTheme: InputDecorationTheme(
      // 仿高端文具：仅底部边框
      border: UnderlineInputBorder(borderSide: BorderSide(color: cs.outline)),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: cs.outlineVariant),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: cs.primary, width: 1.5),
      ),
      filled: false,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smBorder),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm + 4,
        ),
        elevation: 0,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smBorder),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm + 4,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: cs.onSurface,
        side: BorderSide(color: cs.onSurface),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smBorder),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm + 4,
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cs.surfaceContainerLow,
      indicatorColor: cs.secondaryContainer,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: cs.onSecondaryContainer);
        }
        return IconThemeData(color: cs.onSurfaceVariant);
      }),
    ),
    dividerTheme: DividerThemeData(color: cs.outlineVariant, thickness: 1),
  );

  static ThemeData get lightTheme => _buildTheme(_lightColorScheme);
  static ThemeData get darkTheme => _buildTheme(_darkColorScheme);
}
