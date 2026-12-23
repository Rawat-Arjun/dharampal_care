import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Visual style of an [AppButton].
enum AppButtonVariant {
  /// Filled deep teal button for the main action on a screen.
  primary,

  /// Outlined button for secondary or supporting actions.
  secondary,
}

/// Reusable button for Dharampal Care.
///
/// Styling (height, radius, colors, typography) comes from the app theme.
/// Pass `onPressed: null` to show the disabled state, or set [isLoading] to
/// show a spinner while an action is in progress. While loading, taps are
/// ignored.
///
/// ```dart
/// AppButton(
///   label: 'Book appointment',
///   onPressed: _bookAppointment,
///   isLoading: _isBooking,
///   expand: true,
/// )
/// ```
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.expand = false,
  });

  /// Text shown inside the button.
  final String label;

  /// Called when the button is tapped. A null callback disables the button.
  final VoidCallback? onPressed;

  /// Whether this is a filled primary button or an outlined secondary button.
  final AppButtonVariant variant;

  /// When true, a progress indicator is shown next to [label] and taps are
  /// ignored.
  final bool isLoading;

  /// When true, the button stretches to the width of its parent.
  final bool expand;

  Color get _contentColor => switch (variant) {
    AppButtonVariant.primary => AppColors.onPrimary,
    AppButtonVariant.secondary => AppColors.primary,
  };

  /// Keeps the active look while loading so the button does not appear
  /// disabled during a short operation.
  ButtonStyle _loadingStyle() => switch (variant) {
    AppButtonVariant.primary => FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      disabledBackgroundColor: AppColors.primary,
      foregroundColor: AppColors.onPrimary,
      disabledForegroundColor: AppColors.onPrimary,
    ),
    AppButtonVariant.secondary =>
      OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        disabledBackgroundColor: AppColors.surface,
        foregroundColor: AppColors.primary,
        disabledForegroundColor: AppColors.primary,
      ).copyWith(
        side: const WidgetStatePropertyAll<BorderSide>(
          BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
  };

  @override
  Widget build(BuildContext context) {
    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (isLoading) ...<Widget>[
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: _contentColor,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );

    final VoidCallback? effectiveOnPressed = isLoading ? null : onPressed;
    final ButtonStyle? style = isLoading ? _loadingStyle() : null;

    final Widget button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: effectiveOnPressed,
        style: style,
        child: content,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: effectiveOnPressed,
        style: style,
        child: content,
      ),
    };

    if (!expand) {
      return button;
    }

    return SizedBox(width: double.infinity, child: button);
  }
}
