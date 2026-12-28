import 'dart:async';

import 'package:dharampal_care/app/auth/auth_gate.dart';
import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/core/network/api_client.dart';
import 'package:dharampal_care/features/appointments/data/api_appointment_service.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/data/unconfigured_appointment_service.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/doctors/data/api_doctor_service.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/data/unconfigured_doctor_service.dart';
import 'package:dharampal_care/features/queue/data/api_queue_service.dart';
import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:dharampal_care/features/queue/data/unconfigured_queue_service.dart';
import 'package:flutter/material.dart';

/// Root widget of the Dharampal Care application.
///
/// Owns application-level configuration such as the title, theme, locale and
/// the global navigator. The [AuthGate] chooses between onboarding, loading,
/// profile error and the authenticated patient shell. Whenever authentication
/// starts or the session ends, any pushed auth/linking routes are dismissed so
/// the root gate is always the visible screen and duplicate navigation events
/// cannot stack routes.
class DharampalCareApp extends StatefulWidget {
  const DharampalCareApp({
    super.key,
    required this.localeController,
    required this.authController,
    this.apiClient,
    this.doctorRepository,
    this.appointmentRepository,
    this.queueRepository,
  });

  final LocaleController localeController;
  final AuthController authController;

  /// Shared authenticated API client used as the default source for features
  /// that do not receive an explicit repository.
  final ApiClient? apiClient;

  /// Repository for the doctor directory. When omitted, an API-backed
  /// repository is created from [apiClient], or a fail-closed fallback is used.
  final DoctorRepository? doctorRepository;

  /// Repository for patient appointments. When omitted, an API-backed
  /// repository is created from [apiClient], or a fail-closed fallback is used.
  final AppointmentRepository? appointmentRepository;

  /// Repository for the patient's live queue. When omitted, an API-backed
  /// repository is created from [apiClient], or a fail-closed fallback is used.
  final QueueRepository? queueRepository;

  @override
  State<DharampalCareApp> createState() => _DharampalCareAppState();
}

class _DharampalCareAppState extends State<DharampalCareApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late AuthStatus _lastStatus;
  late DoctorRepository _doctorRepository;
  late AppointmentRepository _appointmentRepository;
  late QueueRepository _queueRepository;

  @override
  void initState() {
    super.initState();
    _doctorRepository = _resolveDoctorRepository();
    _appointmentRepository = _resolveAppointmentRepository();
    _queueRepository = _resolveQueueRepository();
    _lastStatus = widget.authController.status;
    widget.authController.addListener(_onAuthStateChanged);
    unawaited(widget.authController.initialize());
  }

  DoctorRepository _resolveDoctorRepository() {
    final DoctorRepository? explicit = widget.doctorRepository;
    if (explicit != null) {
      return explicit;
    }
    final ApiClient? apiClient = widget.apiClient;
    if (apiClient != null) {
      return DoctorRepository(service: ApiDoctorService(apiClient));
    }
    return const DoctorRepository(service: UnconfiguredDoctorService());
  }

  AppointmentRepository _resolveAppointmentRepository() {
    final AppointmentRepository? explicit = widget.appointmentRepository;
    if (explicit != null) {
      return explicit;
    }
    final ApiClient? apiClient = widget.apiClient;
    if (apiClient != null) {
      return AppointmentRepository(service: ApiAppointmentService(apiClient));
    }
    return AppointmentRepository(
      service: const UnconfiguredAppointmentService(),
    );
  }

  QueueRepository _resolveQueueRepository() {
    final QueueRepository? explicit = widget.queueRepository;
    if (explicit != null) {
      return explicit;
    }
    final ApiClient? apiClient = widget.apiClient;
    if (apiClient != null) {
      return QueueRepository(service: ApiQueueService(apiClient));
    }
    return QueueRepository(service: const UnconfiguredQueueService());
  }

  @override
  void didUpdateWidget(covariant DharampalCareApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.apiClient != widget.apiClient ||
        oldWidget.doctorRepository != widget.doctorRepository) {
      _doctorRepository = _resolveDoctorRepository();
    }
    if (oldWidget.apiClient != widget.apiClient ||
        oldWidget.appointmentRepository != widget.appointmentRepository) {
      _appointmentRepository = _resolveAppointmentRepository();
    }
    if (oldWidget.apiClient != widget.apiClient ||
        oldWidget.queueRepository != widget.queueRepository) {
      _queueRepository = _resolveQueueRepository();
    }
    if (oldWidget.authController != widget.authController) {
      oldWidget.authController.removeListener(_onAuthStateChanged);
      _lastStatus = widget.authController.status;
      widget.authController.addListener(_onAuthStateChanged);
      unawaited(widget.authController.initialize());
    }
  }

  @override
  void dispose() {
    widget.authController.removeListener(_onAuthStateChanged);
    super.dispose();
  }

  void _onAuthStateChanged() {
    final AuthStatus status = widget.authController.status;
    final AuthStatus previous = _lastStatus;
    _lastStatus = status;
    if (status == previous) {
      return;
    }

    final bool authFlowFinished =
        (previous == AuthStatus.initializing ||
            previous == AuthStatus.unauthenticated) &&
        (status == AuthStatus.loadingProfile ||
            status == AuthStatus.profileCreationRequired ||
            status == AuthStatus.profileError ||
            status == AuthStatus.authenticated);

    final bool sessionEnded =
        (previous == AuthStatus.loadingProfile ||
            previous == AuthStatus.profileCreationRequired ||
            previous == AuthStatus.authenticated ||
            previous == AuthStatus.profileError) &&
        status == AuthStatus.unauthenticated;

    if (!authFlowFinished && !sessionEnded) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _navigatorKey.currentState?.popUntil(
        (Route<dynamic> route) => route.isFirst,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.localeController,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          onGenerateTitle: (BuildContext context) =>
              AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          themeMode: ThemeMode.light,
          locale: widget.localeController.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AuthGate(
            localeController: widget.localeController,
            authController: widget.authController,
            doctorRepository: _doctorRepository,
            appointmentRepository: _appointmentRepository,
            queueRepository: _queueRepository,
          ),
        );
      },
    );
  }
}
