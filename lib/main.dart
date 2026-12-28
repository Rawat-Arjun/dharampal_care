import 'package:dharampal_care/app/app.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/core/config/app_config.dart';
import 'package:dharampal_care/core/network/api_client.dart';
import 'package:dharampal_care/core/network/auth_token_provider.dart';
import 'package:dharampal_care/features/appointments/data/api_appointment_service.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/data/api_patient_profile_service.dart';
import 'package:dharampal_care/features/auth/data/firebase_bootstrap.dart';
import 'package:dharampal_care/features/auth/domain/auth_service.dart';
import 'package:dharampal_care/features/doctors/data/api_doctor_service.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/queue/data/api_queue_service.dart';
import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final LocaleController localeController = await LocaleController.load();
  final AppConfig appConfig = AppConfig.fromEnvironment();
  final AuthService authService = await createDefaultAuthService();

  late final AuthController authController;
  final ApiClient apiClient = ApiClient(
    config: appConfig,
    tokenProvider: AuthTokenProvider(authService),
    onSessionExpired: () => authController.expireSession(),
  );
  authController = AuthController(
    authService: authService,
    patientProfileService: ApiPatientProfileService(apiClient),
  );
  final DoctorRepository doctorRepository = DoctorRepository(
    service: ApiDoctorService(apiClient),
  );
  final AppointmentRepository appointmentRepository = AppointmentRepository(
    service: ApiAppointmentService(apiClient),
  );
  final QueueRepository queueRepository = QueueRepository(
    service: ApiQueueService(apiClient),
  );

  runApp(
    DharampalCareApp(
      localeController: localeController,
      authController: authController,
      apiClient: apiClient,
      doctorRepository: doctorRepository,
      appointmentRepository: appointmentRepository,
      queueRepository: queueRepository,
    ),
  );
}
