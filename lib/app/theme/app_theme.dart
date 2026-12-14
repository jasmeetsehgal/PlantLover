import 'package:material_ui/material_ui.dart';

/// Reusable color, spacing, radius, and typography tokens for PlantLover.
abstract final class AppTokens {
  // Calm botanical light palette
  static const Color forestPrimary = Color(0xFF2D5A3D);
  static const Color forestOnPrimary = Color(0xFFFFFFFF);
  static const Color sageContainer = Color(0xFFD6E8D8);
  static const Color forestOnContainer = Color(0xFF0E2918);

  static const Color mossSecondary = Color(0xFF4F6654);
  static const Color mossContainer = Color(0xFFE1ECE2);
  static const Color mossOnContainer = Color(0xFF16261A);

  static const Color terracottaTertiary = Color(0xFF9E5A3C);
  static const Color terracottaContainer = Color(0xFFF6DFD5);
  static const Color terracottaOnContainer = Color(0xFF3E190B);

  static const Color surfaceBackground = Color(0xFFF7F8F5);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEDF1EC);
  static const Color outlineSubtle = Color(0xFFC5CFC6);

  static const Color textPrimary = Color(0xFF1A211C);
  static const Color textSecondary = Color(0xFF4B574E);

  static const Color errorColor = Color(0xFFB3261E);
  static const Color errorContainer = Color(0xFFF9DEDC);
  static const Color warningBg = Color(0xFFFAF0DC);
  static const Color warningFg = Color(0xFF6B4200);
  static const Color successBg = Color(0xFFDDF0E1);
  static const Color successFg = Color(0xFF1B4D2B);

  // Spacing tokens
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 24;
  static const double space2xl = 32;

  // Shape radii
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusPill = 999;

  // Accessibility minimum touch target
  static const double minTouchTarget = 48;
}

ThemeData buildPlantLoverTheme() {
  const colorScheme = ColorScheme.light(
    primary: AppTokens.forestPrimary,
    onPrimary: AppTokens.forestOnPrimary,
    primaryContainer: AppTokens.sageContainer,
    onPrimaryContainer: AppTokens.forestOnContainer,
    secondary: AppTokens.mossSecondary,
    onSecondary: Colors.white,
    secondaryContainer: AppTokens.mossContainer,
    onSecondaryContainer: AppTokens.mossOnContainer,
    tertiary: AppTokens.terracottaTertiary,
    onTertiary: Colors.white,
    tertiaryContainer: AppTokens.terracottaContainer,
    onTertiaryContainer: AppTokens.terracottaOnContainer,
    surface: AppTokens.surfaceBackground,
    onSurface: AppTokens.textPrimary,
    onSurfaceVariant: AppTokens.textSecondary,
    outline: AppTokens.outlineSubtle,
    error: AppTokens.errorColor,
    onError: Colors.white,
    errorContainer: AppTokens.errorContainer,
    onErrorContainer: Color(0xFF410E0B),
  );

  final baseText = Typography.material2021().black.apply(
    bodyColor: AppTokens.textPrimary,
    displayColor: AppTokens.textPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppTokens.surfaceBackground,
    textTheme: baseText.copyWith(
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleLarge: baseText.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      bodyMedium: baseText.bodyMedium?.copyWith(height: 1.4),
      bodySmall: baseText.bodySmall?.copyWith(
        color: AppTokens.textSecondary,
        height: 1.35,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppTokens.surfaceBackground,
      foregroundColor: AppTokens.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppTokens.surfaceCard,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        side: const BorderSide(color: AppTokens.outlineSubtle, width: 1),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppTokens.surfaceCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        borderSide: const BorderSide(color: AppTokens.outlineSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        borderSide: const BorderSide(color: AppTokens.outlineSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        borderSide: const BorderSide(color: AppTokens.forestPrimary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppTokens.spaceLg,
        vertical: AppTokens.spaceMd,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(
          AppTokens.minTouchTarget,
          AppTokens.minTouchTarget,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(
          AppTokens.minTouchTarget,
          AppTokens.minTouchTarget,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(
          AppTokens.minTouchTarget,
          AppTokens.minTouchTarget,
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(
          AppTokens.minTouchTarget,
          AppTokens.minTouchTarget,
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppTokens.surfaceCard,
      indicatorColor: AppTokens.sageContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      elevation: 2,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
    ),
  );
}
