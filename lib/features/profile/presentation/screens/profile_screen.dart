import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/auth/presentation/patient_profile_display.dart';
import 'package:dharampal_care/features/auth/presentation/screens/link_email_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/link_mobile_screen.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_method_option.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_notice.dart';
import 'package:flutter/material.dart';

/// Patient profile destination.
///
/// Shows the backend patient profile for the signed-in account alongside the
/// Firebase login methods linked to the account, lets the patient link a
/// missing method, and signs out.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isSigningOut = false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openLinkEmail() async {
    if (_isSigningOut) {
      return;
    }
    final bool? linked = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) =>
            LinkEmailScreen(authController: widget.authController),
      ),
    );
    if (linked == true && mounted) {
      _showMessage(AppLocalizations.of(context).linkEmailSuccessMessage);
    }
  }

  Future<void> _openLinkMobile() async {
    if (_isSigningOut) {
      return;
    }
    final bool? linked = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) =>
            LinkMobileScreen(authController: widget.authController),
      ),
    );
    if (linked == true && mounted) {
      _showMessage(AppLocalizations.of(context).linkMobileSuccessMessage);
    }
  }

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

  String _formatLinkedPhone(String? phoneNumber) {
    if (phoneNumber == null || phoneNumber.isEmpty) {
      return '';
    }
    return formatPatientPhoneNumber(phoneNumber);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.authController,
      builder: (BuildContext context, Widget? child) {
        final AuthUser? user = widget.authController.user;
        final PatientProfile? profile = widget.authController.profile;
        final bool hasEmail = user?.hasEmailProvider ?? false;
        final bool hasPhone = user?.hasPhoneProvider ?? false;

        return SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Align(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          size: 40,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      l10n.profileTitle,
                      style: textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    if (profile != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xl),
                      _ProfileDetailsCard(profile: profile),
                    ],
                    if (user != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        l10n.loginMethodsHeading,
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.loginMethodsDescription,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (hasEmail && hasPhone) ...<Widget>[
                        AuthNotice(
                          key: const Key('bothMethodsLinkedNotice'),
                          message: l10n.bothMethodsLinkedMessage,
                          type: AuthNoticeType.success,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (hasEmail)
                        _LinkedMethodCard(
                          key: const Key('linkedEmailMethod'),
                          icon: Icons.mail_outline,
                          title: l10n.emailMethodTitle,
                          subtitle: l10n.linkedEmailValue(user.email ?? ''),
                        )
                      else
                        AuthMethodOption(
                          key: const Key('linkEmailAction'),
                          icon: Icons.mail_outline,
                          title: l10n.emailMethodTitle,
                          description: l10n.linkEmailDescription,
                          onTap: _isSigningOut ? null : _openLinkEmail,
                        ),
                      const SizedBox(height: AppSpacing.md),
                      if (hasPhone)
                        _LinkedMethodCard(
                          key: const Key('linkedMobileMethod'),
                          icon: Icons.phone_android_outlined,
                          title: l10n.mobileMethodTitle,
                          subtitle: l10n.linkedPhoneValue(
                            _formatLinkedPhone(user.phoneNumber),
                          ),
                        )
                      else
                        AuthMethodOption(
                          key: const Key('linkMobileAction'),
                          icon: Icons.phone_android_outlined,
                          title: l10n.mobileMethodTitle,
                          description: l10n.linkMobileDescription,
                          onTap: _isSigningOut ? null : _openLinkMobile,
                        ),
                      const SizedBox(height: AppSpacing.xl),
                      AppButton(
                        key: const Key('signOutButton'),
                        label: l10n.signOutAction,
                        variant: AppButtonVariant.secondary,
                        onPressed: _isSigningOut ? null : _signOut,
                        isLoading: _isSigningOut,
                        expand: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Card showing the patient profile fields returned by the backend.
class _ProfileDetailsCard extends StatelessWidget {
  const _ProfileDetailsCard({required this.profile});

  final PatientProfile profile;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? email = profile.email;
    final String? phoneNumber = profile.phoneNumber;

    return Container(
      key: const Key('profileDetailsCard'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.profileDetailsHeading, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          _ProfileDetailRow(
            label: l10n.fullNameLabel,
            value: profile.fullName,
          ),
          const Divider(height: AppSpacing.xl),
          _ProfileDetailRow(
            label: l10n.profileDateOfBirthLabel,
            value: formatPatientDate(profile.dateOfBirth),
          ),
          const Divider(height: AppSpacing.xl),
          _ProfileDetailRow(
            label: l10n.profileGenderLabel,
            value: patientGenderLabel(profile.gender, l10n),
          ),
          if (email != null && email.isNotEmpty) ...<Widget>[
            const Divider(height: AppSpacing.xl),
            _ProfileDetailRow(label: l10n.emailLabel, value: email),
          ],
          if (phoneNumber != null && phoneNumber.isNotEmpty) ...<Widget>[
            const Divider(height: AppSpacing.xl),
            _ProfileDetailRow(
              label: l10n.mobileNumberLabel,
              value: formatPatientPhoneNumber(phoneNumber),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(value, style: textTheme.bodyLarge),
      ],
    );
  }
}

/// Card showing a login method already linked to the patient account.
class _LinkedMethodCard extends StatelessWidget {
  const _LinkedMethodCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.successContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.onSuccessContainer),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.check_circle, color: AppColors.success),
        ],
      ),
    );
  }
}
