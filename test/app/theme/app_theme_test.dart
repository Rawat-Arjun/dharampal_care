import 'dart:math' as math;

import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/app/theme/app_text_styles.dart';
import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x relative luminance of an opaque color.
double _luminance(Color color) {
  double channel(double value) {
    return value <= 0.04045
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

/// WCAG 2.x contrast ratio between two opaque colors.
double _contrastRatio(Color a, Color b) {
  final double lighter = math.max(_luminance(a), _luminance(b));
  final double darker = math.min(_luminance(a), _luminance(b));
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('AppTheme.light', () {
    final ThemeData theme = AppTheme.light;

    test('is a light theme using the app palette', () {
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.surface, AppColors.surface);
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.textTheme.bodyLarge?.color, AppColors.textPrimary);
    });

    test('uses comfortable, consistent typography', () {
      expect(theme.textTheme.bodyLarge?.fontSize, 17);
      expect(theme.textTheme.bodyMedium?.fontSize, 16);
      expect(theme.textTheme.bodySmall?.fontSize, 14);
      expect(theme.textTheme.headlineMedium?.fontWeight, FontWeight.w700);
      expect(theme.textTheme.labelLarge?.fontWeight, FontWeight.w600);
      expect(theme.textTheme.labelMedium?.fontSize, 14);
      for (final TextStyle? style in <TextStyle?>[
        theme.textTheme.bodyLarge,
        theme.textTheme.bodyMedium,
        theme.textTheme.bodySmall,
        theme.textTheme.titleLarge,
        theme.textTheme.headlineMedium,
      ]) {
        expect(style?.height, isNotNull);
      }
    });

    test('source typography tokens are defined for every text role', () {
      expect(AppTextStyles.bodyLarge.fontSize, 17);
      expect(AppTextStyles.bodyLarge.height, 1.5);
      expect(AppTextStyles.headingLarge.fontSize, 28);
      expect(AppTextStyles.headingLarge.height, 1.25);
      expect(AppTextStyles.labelLarge.color, isNull);
    });

    test('configures accessible button heights and shapes', () {
      final Size? filledMin = theme.filledButtonTheme.style?.minimumSize
          ?.resolve(<WidgetState>{});
      final Size? outlinedMin = theme.outlinedButtonTheme.style?.minimumSize
          ?.resolve(<WidgetState>{});

      expect(filledMin?.height, greaterThanOrEqualTo(48));
      expect(outlinedMin?.height, greaterThanOrEqualTo(48));
    });

    test('configures a clearly differentiated NavigationBar', () {
      final NavigationBarThemeData nav = theme.navigationBarTheme;
      expect(nav.backgroundColor, AppColors.surface);
      expect(nav.indicatorColor, AppColors.primaryContainer);
      expect(nav.labelBehavior, NavigationDestinationLabelBehavior.alwaysShow);
      expect(nav.height, greaterThanOrEqualTo(64));

      final TextStyle? selectedLabel = nav.labelTextStyle?.resolve(
        <WidgetState>{WidgetState.selected},
      );
      final TextStyle? unselectedLabel = nav.labelTextStyle?.resolve(
        <WidgetState>{},
      );
      expect(selectedLabel?.color, AppColors.primary);
      expect(selectedLabel?.fontWeight, FontWeight.w700);
      expect(unselectedLabel?.color, AppColors.textSecondary);
      expect(unselectedLabel?.fontWeight, FontWeight.w500);
      expect(selectedLabel?.fontSize, greaterThanOrEqualTo(12));

      final IconThemeData? selectedIcon = nav.iconTheme?.resolve(<WidgetState>{
        WidgetState.selected,
      });
      final IconThemeData? unselectedIcon = nav.iconTheme?.resolve(
        <WidgetState>{},
      );
      expect(selectedIcon?.color, AppColors.primary);
      expect(unselectedIcon?.color, AppColors.textSecondary);
    });

    test('configures input borders from the shared design tokens', () {
      final InputDecorationThemeData input = theme.inputDecorationTheme;
      expect(input.filled, isTrue);
      expect(input.fillColor, AppColors.surface);
      expect(
        (input.border as OutlineInputBorder?)?.borderRadius,
        AppRadius.mdAll,
      );
      expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
    });
  });

  group('AppColors contrast', () {
    test('body text meets WCAG AA on background and surface', () {
      for (final Color background in <Color>[
        AppColors.background,
        AppColors.surface,
      ]) {
        expect(
          _contrastRatio(AppColors.textPrimary, background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(AppColors.textSecondary, background),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('primary, error and status colors meet WCAG AA with white text', () {
      expect(
        _contrastRatio(AppColors.primary, AppColors.onPrimary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.error, AppColors.onError),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.success, AppColors.onSuccess),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.warning, AppColors.onWarning),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('container color pairs meet WCAG AA', () {
      expect(
        _contrastRatio(
          AppColors.onPrimaryContainer,
          AppColors.primaryContainer,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          AppColors.onSecondaryContainer,
          AppColors.secondaryContainer,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          AppColors.onSuccessContainer,
          AppColors.successContainer,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          AppColors.onWarningContainer,
          AppColors.warningContainer,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.onErrorContainer, AppColors.errorContainer),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('input borders meet the 3:1 non-text contrast guideline', () {
      expect(
        _contrastRatio(AppColors.inputBorder, AppColors.surface),
        greaterThanOrEqualTo(3),
      );
      expect(
        _contrastRatio(AppColors.error, AppColors.surface),
        greaterThanOrEqualTo(3),
      );
    });

    test('spacing scale increases consistently', () {
      expect(<double>[
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xxl,
        AppSpacing.xxxl,
      ], orderedEquals(<double>[4, 8, 12, 16, 24, 32, 48]));
    });
  });
}
