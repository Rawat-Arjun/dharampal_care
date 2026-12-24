import 'package:dharampal_care/app/app.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/data/firebase_bootstrap.dart';
import 'package:dharampal_care/features/auth/data/unconfigured_patient_profile_service.dart';
import 'package:dharampal_care/features/auth/domain/auth_service.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final LocaleController localeController = await LocaleController.load();
  final AuthService authService = await createDefaultAuthService();
  final AuthController authController = AuthController(
    authService: authService,
    // The Dharampal Hospital backend profile contract is not available yet.
    // This fail-closed service guarantees no patient reaches MainShell until
    // a real backend implementation is provided.
    patientProfileService: const UnconfiguredPatientProfileService(),
  );
  runApp(
    DharampalCareApp(
      localeController: localeController,
      authController: authController,
    ),
  );
}
