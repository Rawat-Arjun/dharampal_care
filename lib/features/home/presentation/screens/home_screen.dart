import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/core/widgets/language_selector.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/data/unconfigured_appointment_service.dart';
import 'package:dharampal_care/features/doctors/application/doctor_list_controller.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/data/unconfigured_doctor_service.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/presentation/doctor_display.dart';
import 'package:dharampal_care/features/doctors/presentation/screens/doctor_detail_screen.dart';
import 'package:dharampal_care/features/doctors/presentation/widgets/doctor_card.dart';
import 'package:flutter/material.dart';

/// Home destination showing the hospital's active doctors.
///
/// The list is loaded from `GET /doctors` through [DoctorRepository]. Tapping
/// a doctor opens [DoctorDetailScreen], which fetches `GET /doctors/:id`.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.localeController,
    this.doctorRepository,
    this.appointmentRepository,
  });

  final LocaleController localeController;
  final DoctorRepository? doctorRepository;
  final AppointmentRepository? appointmentRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AppointmentRepository _fallbackAppointmentRepository =
      AppointmentRepository(service: const UnconfiguredAppointmentService());
  late DoctorListController _controller;

  DoctorRepository get _repository =>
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
    if (oldWidget.doctorRepository != widget.doctorRepository) {
      _controller.dispose();
      _createController();
    }
  }

  void _createController() {
    _controller = DoctorListController(repository: _repository);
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
            doctorRepository: _repository,
            appointmentRepository: _appointmentRepository,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        final DoctorListStatus status = _controller.status;
        if (status == DoctorListStatus.initial ||
            status == DoctorListStatus.loading) {
          return AppLoadingView(
            key: const Key('doctorsLoadingView'),
            message: l10n.doctorsLoadingMessage,
          );
        }

        if (status == DoctorListStatus.error) {
          return AppErrorState(
            key: const Key('doctorsErrorView'),
            title: l10n.doctorsErrorTitle,
            message: doctorErrorMessage(_controller.error, l10n),
            actions: <Widget>[
              AppButton(
                key: const Key('retryDoctorsButton'),
                label: l10n.retryAction,
                onPressed: _controller.retry,
                expand: true,
              ),
              LanguageSelector(localeController: widget.localeController),
            ],
          );
        }

        final List<Doctor> doctors = _controller.doctors;
        if (doctors.isEmpty) {
          return AppEmptyState(
            key: const Key('doctorsEmptyState'),
            icon: Icons.medical_services_outlined,
            title: l10n.doctorsEmptyTitle,
            message: l10n.doctorsEmptyMessage,
            action: LanguageSelector(localeController: widget.localeController),
          );
        }

        return _buildDoctorList(doctors, l10n);
      },
    );
  }

  Widget _buildDoctorList(List<Doctor> doctors, AppLocalizations l10n) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            key: const Key('doctorsListView'),
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: <Widget>[
              Text(l10n.doctorsHeading, style: textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.doctorsSubtitle,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final Doctor doctor in doctors) ...<Widget>[
                DoctorCard(
                  key: Key('doctorCard_${doctor.id}'),
                  doctor: doctor,
                  onTap: () => _openDoctor(doctor),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              const SizedBox(height: AppSpacing.sm),
              LanguageSelector(localeController: widget.localeController),
            ],
          ),
        ),
      ),
    );
  }
}
