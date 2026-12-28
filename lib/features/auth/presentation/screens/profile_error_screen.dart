import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/presentation/auth_error_messages.dart';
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
    final String message = profileErrorMessage(
      widget.authController.profileError,
      l10n,
    );

    return AppErrorState(
      title: l10n.profileErrorTitle,
      message: message,
      messageKey: const Key('profileErrorMessage'),
      actions: <Widget>[
        AppButton(
          key: const Key('retryProfileButton'),
          label: l10n.retryAction,
          onPressed: _isSigningOut
              ? null
              : widget.authController.retryProfile,
          expand: true,
        ),
        AppButton(
          key: const Key('profileErrorSignOutButton'),
          label: l10n.signOutAction,
          variant: AppButtonVariant.secondary,
          onPressed: _isSigningOut ? null : _signOut,
          isLoading: _isSigningOut,
          expand: true,
        ),
      ],
    );
  }
}
