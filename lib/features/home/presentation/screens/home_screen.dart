import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_card.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/core/widgets/language_selector.dart';
import 'package:dharampal_care/features/appointments/application/appointment_list_controller.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/data/unconfigured_appointment_service.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/presentation/appointment_display.dart';
import 'package:dharampal_care/features/appointments/presentation/screens/appointment_detail_screen.dart';
import 'package:dharampal_care/features/appointments/presentation/widgets/appointment_card.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/auth/presentation/patient_profile_display.dart';
import 'package:dharampal_care/features/doctors/application/doctor_list_controller.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/data/unconfigured_doctor_service.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/presentation/doctor_display.dart';
import 'package:dharampal_care/features/doctors/presentation/screens/doctor_detail_screen.dart';
import 'package:dharampal_care/features/doctors/presentation/screens/doctors_screen.dart';
import 'package:dharampal_care/features/doctors/presentation/widgets/doctor_card.dart';
import 'package:dharampal_care/features/home/application/home_dashboard_controller.dart';
import 'package:flutter/material.dart';

/// Patient home dashboard.
///
/// Shows the signed-in patient's greeting and profile details, quick
/// navigation to the Appointments and Queue tabs, the next upcoming booked
/// appointment and a limited preview of active doctors. The appointment and
/// doctor sections load independently through existing repositories and
/// controllers, so one failing section does not hide the rest of the page.
///
/// The live queue is loaded on the dedicated Queue screen, so the dashboard
/// only links to the Queue tab and does not duplicate queue loading here.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.localeController,
    required this.authController,
    required this.onOpenAppointments,
    required this.onOpenQueue,
    this.doctorRepository,
    this.appointmentRepository,
    this.clock,
  });

  final LocaleController localeController;
  final AuthController authController;

  /// Opens the Appointments destination in the navigation shell.
  final VoidCallback onOpenAppointments;

  /// Opens the Queue destination in the navigation shell.
  final VoidCallback onOpenQueue;

  final DoctorRepository? doctorRepository;
  final AppointmentRepository? appointmentRepository;

  /// Optional clock used to decide which appointment is upcoming.
  final DateTime Function()? clock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _doctorPreviewLimit = 3;

  late final AppointmentRepository _fallbackAppointmentRepository =
      AppointmentRepository(service: const UnconfiguredAppointmentService());
  late HomeDashboardController _controller;

  DoctorRepository get _doctorRepository =>
      widget.doctorRepository ??
      const DoctorRepository(service: UnconfiguredDoctorService());

  AppointmentRepository get _appointmentRepository =>
      widget.appointmentRepository ?? _fallbackAppointmentRepository;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.doctorRepository != widget.doctorRepository ||
        oldWidget.appointmentRepository != widget.appointmentRepository ||
        oldWidget.clock != widget.clock) {
      _controller.dispose();
      _createController();
    }
  }

  void _createController() {
    _controller = HomeDashboardController(
      doctorRepository: _doctorRepository,
      appointmentRepository: _appointmentRepository,
      clock: widget.clock,
    );
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openDoctor(Doctor doctor) {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => DoctorDetailScreen(
            doctorId: doctor.id,
            doctorRepository: _doctorRepository,
            appointmentRepository: _appointmentRepository,
          ),
        ),
      ),
    );
  }

  void _openDoctors() {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => DoctorsScreen(
            doctorRepository: _doctorRepository,
            appointmentRepository: _appointmentRepository,
          ),
        ),
      ),
    );
  }

  void _openAppointment(Appointment appointment) {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => AppointmentDetailScreen(
            appointmentId: appointment.id,
            appointmentRepository: _appointmentRepository,
            doctorRepository: widget.doctorRepository,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: widget.authController,
      builder: (BuildContext context, Widget? child) {
        return ListenableBuilder(
          listenable: _controller,
          builder: (BuildContext context, Widget? child) {
            return _buildDashboard(
              context,
              l10n,
              widget.authController.profile,
            );
          },
        );
      },
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    AppLocalizations l10n,
    PatientProfile? profile,
  ) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          key: const Key('homeDashboardView'),
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _PatientSummaryCard(profile: profile),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.homeQuickActionsHeading,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: _QuickActionCard(
                        key: const Key('homeAppointmentsShortcut'),
                        icon: Icons.calendar_month_outlined,
                        label: l10n.navAppointments,
                        onTap: widget.onOpenAppointments,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _QuickActionCard(
                        key: const Key('homeQueueShortcut'),
                        icon: Icons.people_outline,
                        label: l10n.navQueue,
                        onTap: widget.onOpenQueue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.homeUpcomingAppointmentHeading,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                _buildUpcomingAppointmentSection(l10n),
                const SizedBox(height: AppSpacing.xl),
                Text(l10n.doctorsHeading, style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.doctorsSubtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _buildDoctorsPreviewSection(l10n),
                const SizedBox(height: AppSpacing.xl),
                LanguageSelector(localeController: widget.localeController),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingAppointmentSection(AppLocalizations l10n) {
    final AppointmentListStatus status = _controller.appointments.status;
    if (status == AppointmentListStatus.initial ||
        status == AppointmentListStatus.loading) {
      return AppSectionLoading(
        key: const Key('homeUpcomingAppointmentLoading'),
        message: l10n.appointmentsLoadingMessage,
      );
    }

    if (status == AppointmentListStatus.error) {
      return AppSectionError(
        key: const Key('homeUpcomingAppointmentError'),
        title: l10n.appointmentsErrorTitle,
        message: appointmentErrorMessage(
          _controller.appointments.error,
          l10n,
          context: AppointmentErrorContext.list,
        ),
        action: AppButton(
          key: const Key('homeRetryAppointmentsButton'),
          label: l10n.retryAction,
          variant: AppButtonVariant.secondary,
          onPressed: _controller.retryAppointments,
          expand: true,
        ),
      );
    }

    final Appointment? upcoming = _controller.upcomingAppointment;
    if (upcoming == null) {
      return AppSectionEmpty(
        key: const Key('homeUpcomingAppointmentEmpty'),
        icon: Icons.event_available_outlined,
        title: l10n.homeNoUpcomingAppointmentTitle,
        message: l10n.homeNoUpcomingAppointmentMessage,
        action: AppButton(
          key: const Key('homeNoUpcomingAppointmentsAction'),
          label: l10n.homeViewAllAppointmentsAction,
          variant: AppButtonVariant.secondary,
          onPressed: widget.onOpenAppointments,
          expand: true,
        ),
      );
    }

    return Column(
      key: const Key('homeUpcomingAppointmentSection'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppointmentCard(
          key: const Key('homeUpcomingAppointmentCard'),
          appointment: upcoming,
          onTap: () => _openAppointment(upcoming),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          key: const Key('homeViewAllAppointmentsButton'),
          label: l10n.homeViewAllAppointmentsAction,
          variant: AppButtonVariant.secondary,
          onPressed: widget.onOpenAppointments,
          expand: true,
        ),
      ],
    );
  }

  Widget _buildDoctorsPreviewSection(AppLocalizations l10n) {
    final DoctorListStatus status = _controller.doctors.status;
    if (status == DoctorListStatus.initial ||
        status == DoctorListStatus.loading) {
      return AppSectionLoading(
        key: const Key('homeDoctorsLoading'),
        message: l10n.doctorsLoadingMessage,
      );
    }

    if (status == DoctorListStatus.error) {
      return AppSectionError(
        key: const Key('homeDoctorsError'),
        title: l10n.doctorsErrorTitle,
        message: doctorErrorMessage(_controller.doctors.error, l10n),
        action: AppButton(
          key: const Key('homeRetryDoctorsButton'),
          label: l10n.retryAction,
          variant: AppButtonVariant.secondary,
          onPressed: _controller.retryDoctors,
          expand: true,
        ),
      );
    }

    final List<Doctor> doctors = _controller.doctors.doctors;
    if (doctors.isEmpty) {
      return AppSectionEmpty(
        key: const Key('homeDoctorsEmpty'),
        icon: Icons.medical_services_outlined,
        title: l10n.doctorsEmptyTitle,
        message: l10n.doctorsEmptyMessage,
      );
    }

    final List<Doctor> preview = doctors
        .take(_doctorPreviewLimit)
        .toList(growable: false);

    return Column(
      key: const Key('homeDoctorsPreview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final Doctor doctor in preview) ...<Widget>[
          DoctorCard(
            key: Key('doctorCard_${doctor.id}'),
            doctor: doctor,
            onTap: () => _openDoctor(doctor),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppButton(
          key: const Key('homeSeeAllDoctorsButton'),
          label: l10n.homeSeeAllDoctorsAction,
          variant: AppButtonVariant.secondary,
          onPressed: _openDoctors,
          expand: true,
        ),
      ],
    );
  }
}

class _PatientSummaryCard extends StatelessWidget {
  const _PatientSummaryCard({required this.profile});

  final PatientProfile? profile;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final PatientProfile? profile = this.profile;
    final String? phoneNumber = profile?.phoneNumber;
    final String? email = profile?.email;

    return AppCard(
      key: const Key('homePatientSummaryCard'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      profile == null
                          ? l10n.homeGreetingFallback
                          : l10n.homeGreeting(profile.fullName),
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.homeGreetingSubtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (profile != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),
            _ProfileInfoRow(
              label: l10n.profileDateOfBirthLabel,
              value: formatPatientDate(profile.dateOfBirth),
            ),
            const SizedBox(height: AppSpacing.sm),
            _ProfileInfoRow(
              label: l10n.profileGenderLabel,
              value: patientGenderLabel(profile.gender, l10n),
            ),
            if (phoneNumber != null && phoneNumber.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              _ProfileInfoRow(
                label: l10n.mobileNumberLabel,
                value: formatPatientPhoneNumber(phoneNumber),
              ),
            ],
            if (email != null && email.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              _ProfileInfoRow(label: l10n.emailLabel, value: email),
            ],
          ],
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(value, style: textTheme.bodyMedium)),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(label, style: textTheme.titleSmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
