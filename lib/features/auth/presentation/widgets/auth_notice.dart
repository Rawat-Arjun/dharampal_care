import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Visual tone of an [AuthNotice].
enum AuthNoticeType { info, success, warning, error }

/// Inline banner used for authentication status, success and error messages.
class AuthNotice extends StatelessWidget {
  const AuthNotice({
    super.key,
    required this.message,
    this.type = AuthNoticeType.info,
    this.icon,
  });

  final String message;
  final AuthNoticeType type;

  /// Optional icon override; defaults to an icon matching [type].
  final IconData? icon;

  Color get _backgroundColor => switch (type) {
    AuthNoticeType.info => AppColors.secondaryContainer,
    AuthNoticeType.success => AppColors.successContainer,
    AuthNoticeType.warning => AppColors.warningContainer,
    AuthNoticeType.error => AppColors.errorContainer,
  };

  Color get _foregroundColor => switch (type) {
    AuthNoticeType.info => AppColors.onSecondaryContainer,
    AuthNoticeType.success => AppColors.onSuccessContainer,
    AuthNoticeType.warning => AppColors.onWarningContainer,
    AuthNoticeType.error => AppColors.onErrorContainer,
  };

  IconData get _icon => switch (type) {
    AuthNoticeType.info => Icons.info_outline,
    AuthNoticeType.success => Icons.check_circle_outline,
    AuthNoticeType.warning => Icons.warning_amber_rounded,
    AuthNoticeType.error => Icons.error_outline,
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
