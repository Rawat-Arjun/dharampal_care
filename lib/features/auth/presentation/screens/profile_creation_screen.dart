import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_text_field.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/auth/presentation/auth_error_messages.dart';
import 'package:dharampal_care/features/auth/presentation/patient_profile_display.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_header.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_notice.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_screen_layout.dart';
import 'package:flutter/material.dart';

/// Shown when Firebase sign-in succeeded but the backend has no patient
/// profile for the account yet (`GET /patients/me` returned 404).
///
/// Collects only the fields the patient is allowed to provide to
/// `POST /patients/me`: full name, date of birth and gender. The backend
/// derives Firebase UID, email and phone number from the verified token.
class ProfileCreationScreen extends StatefulWidget {
  const ProfileCreationScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  State<ProfileCreationScreen> createState() => _ProfileCreationScreenState();
}

class _ProfileCreationScreenState extends State<ProfileCreationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _dateOfBirthController = TextEditingController();

  DateTime? _dateOfBirth;
  PatientGender? _gender;
  String? _dateOfBirthError;
  String? _genderError;
  String? _errorMessage;
  bool _isSubmitting = false;
  bool _isSigningOut = false;

  bool get _isBusy => _isSubmitting || _isSigningOut;

  @override
  void dispose() {
    _fullNameController.dispose();
    _dateOfBirthController.dispose();
    super.dispose();
  }

  String? _validateFullName(String? value, AppLocalizations l10n) {
    final String normalized = (value ?? '')
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    if (normalized.length < 2 || normalized.length > 100) {
      return l10n.profileFullNameInvalid;
    }
    return null;
  }

  Future<void> _pickDateOfBirth() async {
    if (_isBusy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime initialDate =
        _dateOfBirth ?? DateTime(today.year - 30, today.month, today.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: l10n.profileDateOfBirthLabel,
    );
    if (picked == null || !mounted) {
      return;
    }
    final DateTime dateOnly = DateTime.utc(
      picked.year,
      picked.month,
      picked.day,
    );
    setState(() {
      _dateOfBirth = dateOnly;
      _dateOfBirthController.text = formatPatientDate(dateOnly);
      _dateOfBirthError = null;
      _errorMessage = null;
    });
  }

  Future<void> _submit() async {
    if (_isBusy) {
      return;
    }
    FocusScope.of(context).unfocus();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool formValid = _formKey.currentState?.validate() ?? false;
    final bool hasDateOfBirth = _dateOfBirth != null;
    final bool hasGender = _gender != null;

    setState(() {
      _dateOfBirthError = hasDateOfBirth
          ? null
          : l10n.profileDateOfBirthRequired;
      _genderError = hasGender ? null : l10n.profileGenderRequired;
    });

    if (!formValid || !hasDateOfBirth || !hasGender) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await widget.authController.createProfile(
        fullName: _fullNameController.text.trim(),
        dateOfBirth: _dateOfBirth!,
        gender: _gender!,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _errorMessage = profileErrorMessageFor(error, l10n);
      });
      return;
    }

    if (!mounted) {
      return;
    }
    // On success the controller moves to authenticated and AuthGate replaces
    // this screen. On session expiry it moves to unauthenticated instead.
    setState(() {
      _isSubmitting = false;
    });
  }

  Future<void> _signOut() async {
    if (_isBusy) {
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

    return AuthScreenLayout(
      title: l10n.profileTitle,
      children: <Widget>[
        AuthHeader(
          heading: l10n.profileCreationTitle,
          subtitle: l10n.profileCreationSubtitle,
        ),
        const SizedBox(height: AppSpacing.xl),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppTextField(
                key: const Key('profileFullNameField'),
                controller: _fullNameController,
                label: l10n.fullNameLabel,
                hintText: l10n.fullNameHint,
                prefixIcon: const Icon(Icons.person_outline),
                enabled: !_isBusy,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                validator: (String? value) =>
                    _validateFullName(value, l10n),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                key: const Key('profileDateOfBirthField'),
                controller: _dateOfBirthController,
                label: l10n.profileDateOfBirthLabel,
                hintText: l10n.profileDateOfBirthHint,
                prefixIcon: const Icon(Icons.cake_outlined),
                suffixIcon: const Icon(Icons.calendar_today_outlined),
                readOnly: true,
                enabled: !_isBusy,
                onTap: _pickDateOfBirth,
                errorText: _dateOfBirthError,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.profileGenderLabel,
                style: textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<PatientGender>(
                key: const Key('profileGenderField'),
                segments: <ButtonSegment<PatientGender>>[
                  ButtonSegment<PatientGender>(
                    value: PatientGender.male,
                    label: Text(l10n.profileGenderMale),
                  ),
                  ButtonSegment<PatientGender>(
                    value: PatientGender.female,
                    label: Text(l10n.profileGenderFemale),
                  ),
                  ButtonSegment<PatientGender>(
                    value: PatientGender.other,
                    label: Text(l10n.profileGenderOther),
                  ),
                ],
                selected: _gender == null
                    ? <PatientGender>{}
                    : <PatientGender>{_gender!},
                emptySelectionAllowed: true,
                onSelectionChanged: _isBusy
                    ? null
                    : (Set<PatientGender> selection) {
                        setState(() {
                          _gender = selection.isEmpty
                              ? null
                              : selection.first;
                          _genderError = null;
                          _errorMessage = null;
                        });
                      },
              ),
              if (_genderError != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _genderError!,
                  key: const Key('profileGenderError'),
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_errorMessage != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          AuthNotice(
            key: const Key('profileCreationError'),
            message: _errorMessage!,
            type: AuthNoticeType.error,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          key: const Key('profileCreateButton'),
          label: l10n.profileCreateAction,
          onPressed: _isBusy ? null : _submit,
          isLoading: _isSubmitting,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          key: const Key('profileCreationSignOutButton'),
          label: l10n.signOutAction,
          variant: AppButtonVariant.secondary,
          onPressed: _isBusy ? null : _signOut,
          isLoading: _isSigningOut,
          expand: true,
        ),
      ],
    );
  }
}
