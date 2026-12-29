import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Visual tone of an [AppNotice].
enum AppNoticeType { info, success, warning, error }

/// Inline banner used for status, success and error messages.
class AppNotice extends StatelessWidget {
  const AppNotice({
    super.key,
    required this.message,
    this.type = AppNoticeType.info,
    this.icon,
  });

  final String message;
  final AppNoticeType type;

  /// Optional icon override; defaults to an icon matching [type].
  final IconData? icon;

  Color get _backgroundColor => switch (type) {
    AppNoticeType.info => AppColors.secondaryContainer,
    AppNoticeType.success => AppColors.successContainer,
    AppNoticeType.warning => AppColors.warningContainer,
    AppNoticeType.error => AppColors.errorContainer,
  };

  Color get _foregroundColor => switch (type) {
    AppNoticeType.info => AppColors.onSecondaryContainer,
    AppNoticeType.success => AppColors.onSuccessContainer,
    AppNoticeType.warning => AppColors.onWarningContainer,
    AppNoticeType.error => AppColors.onErrorContainer,
  };

  IconData get _icon => switch (type) {
    AppNoticeType.info => Icons.info_outline,
    AppNoticeType.success => Icons.check_circle_outline,
    AppNoticeType.warning => Icons.warning_amber_rounded,
    AppNoticeType.error => Icons.error_outline,
  };

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color foreground = _foregroundColor;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: AppRadius.lgAll,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon ?? _icon, color: foreground, size: 24),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                message,
                style: textTheme.bodyMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
