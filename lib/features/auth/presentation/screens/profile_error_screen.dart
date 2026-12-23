import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/presentation/auth_error_messages.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_notice.dart';
import 'package:flutter/material.dart';

/// Shown when Firebase sign-in succeeded but the hospital patient profile
/// could not be created or retrieved.
///
/// The patient never reaches [MainShell] from here; they can retry profile
/// retrieval or sign out.
class ProfileErrorScreen extends StatefulWidget {
  const ProfileErrorScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  State<ProfileErrorScreen> createState() => _ProfileErrorScreenState();
}

class _ProfileErrorScreenState extends State<ProfileErrorScreen> {
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    if (_isSigningOut) {
      return;
    }
    setState(() {
      _isSigningOut = true;
    });
    try {
      await widget.authController.signOut();
    } finally {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String message = profileErrorMessage(
      widget.authController.profileError,
      l10n,
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Align(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        color: AppColors.errorContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline,
                        size: 44,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    l10n.profileErrorTitle,
                    style: textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AuthNotice(
                    key: const Key('profileErrorMessage'),
                    message: message,
                    type: AuthNoticeType.error,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    key: const Key('retryProfileButton'),
                    label: l10n.retryAction,
                    onPressed: _isSigningOut
                        ? null
                        : widget.authController.retryProfile,
                    expand: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    key: const Key('profileErrorSignOutButton'),
                    label: l10n.signOutAction,
                    variant: AppButtonVariant.secondary,
                    onPressed: _isSigningOut ? null : _signOut,
                    isLoading: _isSigningOut,
                    expand: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
