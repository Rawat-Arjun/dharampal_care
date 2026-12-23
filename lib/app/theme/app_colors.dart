import 'package:flutter/material.dart';

/// Color palette for Dharampal Care.
///
/// All colors used by the app should come from these named constants or from
/// the [lightColorScheme] exposed here, so the visual language stays
/// consistent across features.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF0F766E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFD5F0EC);
  static const Color onPrimaryContainer = Color(0xFF0B3D39);

  /// Soft teal used as a calm secondary accent.
  static const Color secondary = Color(0xFF4C9F97);
  static const Color onSecondary = Color(0xFF04211E);
  static const Color secondaryContainer = Color(0xFFD3EEEA);
  static const Color onSecondaryContainer = Color(0xFF0A3B36);

  // Surfaces
  static const Color background = Color(0xFFFAF8F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF7F5F1);
  static const Color surfaceContainer = Color(0xFFF2EFEA);

  // Text
  static const Color textPrimary = Color(0xFF1F2933);
  static const Color textSecondary = Color(0xFF5F6B76);

  // Borders and dividers
  static const Color border = Color(0xFFDCD8D1);
  static const Color inputBorder = Color(0xFF7A858D);
  static const Color disabledBorder = Color(0xFFD3D0C9);

  // Disabled controls
  static const Color disabledBackground = Color(0xFFE4E1DB);
  static const Color disabledText = Color(0xFF6F767D);

  // Semantic status colors
  static const Color success = Color(0xFF2E7D32);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFE3F2E5);
  static const Color onSuccessContainer = Color(0xFF1B5E20);

  static const Color warning = Color(0xFFB45309);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF78350F);

  static const Color error = Color(0xFFB3261E);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFCE8E6);
  static const Color onErrorContainer = Color(0xFF601410);

  // Inverse colors, used for elements such as snack bars.
  static const Color inverseSurface = Color(0xFF2B333A);
  static const Color onInverseSurface = Color(0xFFF4F2EF);
  static const Color inversePrimary = Color(0xFF6FD6C9);

  /// The single light [ColorScheme] used by [ThemeData].
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    secondary: secondary,
    onSecondary: onSecondary,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: onSecondaryContainer,
    error: error,
    onError: onError,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
    surface: surface,
    onSurface: textPrimary,
    onSurfaceVariant: textSecondary,
    surfaceContainerLowest: surface,
    surfaceContainerLow: surfaceContainerLow,
    surfaceContainer: surfaceContainer,
    surfaceContainerHigh: surfaceContainer,
    surfaceContainerHighest: surfaceContainer,
    outline: inputBorder,
    outlineVariant: border,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: inverseSurface,
    onInverseSurface: onInverseSurface,
    inversePrimary: inversePrimary,
  );
}
