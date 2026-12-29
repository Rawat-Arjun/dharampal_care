import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/auth/presentation/screens/profile_creation_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/profile_error_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/welcome_screen.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:flutter/material.dart';

/// Chooses the top-level screen from the authentication/session state.
///
/// Patient screens are only shown when both Firebase authentication and the
/// backend patient profile are valid. Every other state shows onboarding,
/// a loading indicator, or the profile error screen.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.localeController,
    required this.authController,
    this.doctorRepository,
    this.appointmentRepository,
    this.queueRepository,
  });

  final LocaleController localeController;
  final AuthController authController;
  final DoctorRepository? doctorRepository;
  final AppointmentRepository? appointmentRepository;
  final QueueRepository? queueRepository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authController,
      builder: (BuildContext context, Widget? child) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        return switch (authController.status) {
          AuthStatus.initializing => AppLoadingView(
            key: const Key('sessionLoadingView'),
            message: l10n.sessionLoadingMessage,
          ),
          AuthStatus.unauthenticated => WelcomeScreen(
            localeController: localeController,
            authController: authController,
          ),
          AuthStatus.loadingProfile => AppLoadingView(
            key: const Key('profileLoadingView'),
            message: l10n.profileLoadingMessage,
          ),
          AuthStatus.profileCreationRequired => ProfileCreationScreen(
            authController: authController,
          ),
          AuthStatus.authenticated => MainShell(
            localeController: localeController,
            authController: authController,
            doctorRepository: doctorRepository,
            appointmentRepository: appointmentRepository,
            queueRepository: queueRepository,
          ),
          AuthStatus.profileError => ProfileErrorScreen(
            authController: authController,
          ),
        };
      },
    );
  }
}
