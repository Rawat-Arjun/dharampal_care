import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_card.dart';
import 'package:dharampal_care/core/widgets/app_notice.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/data/unconfigured_appointment_service.dart';
import 'package:dharampal_care/features/appointments/presentation/screens/book_appointment_screen.dart';
import 'package:dharampal_care/features/doctors/application/doctor_detail_controller.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';
import 'package:dharampal_care/features/doctors/presentation/doctor_display.dart';
import 'package:dharampal_care/features/doctors/presentation/widgets/doctor_availability_badge.dart';
import 'package:flutter/material.dart';

/// Detail screen for one doctor fetched from `GET /doctors/:id`.
class DoctorDetailScreen extends StatefulWidget {
  const DoctorDetailScreen({
    super.key,
    required this.doctorId,
    required this.doctorRepository,
    this.appointmentRepository,
  });

  final String doctorId;
  final DoctorRepository doctorRepository;

  /// Repository used when the patient books an appointment with this doctor.
  final AppointmentRepository? appointmentRepository;

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  late final AppointmentRepository _fallbackAppointmentRepository =
      AppointmentRepository(service: const UnconfiguredAppointmentService());
  late DoctorDetailController _controller;

  AppointmentRepository get _appointmentRepository =>
      widget.appointmentRepository ?? _fallbackAppointmentRepository;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  @override
  void didUpdateWidget(covariant DoctorDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.doctorId != widget.doctorId ||
        oldWidget.doctorRepository != widget.doctorRepository) {
      _controller.dispose();
      _createController();
    }
  }

  void _createController() {
    _controller = DoctorDetailController(
      repository: widget.doctorRepository,
      doctorId: widget.doctorId,
    );
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openBooking(Doctor doctor) {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => BookAppointmentScreen(
            doctor: doctor,
            appointmentRepository: _appointmentRepository,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppBar appBar = AppBar(title: Text(l10n.doctorDetailTitle));

    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        final DoctorDetailStatus status = _controller.status;
        if (status == DoctorDetailStatus.initial ||
            status == DoctorDetailStatus.loading) {
          return AppLoadingView(
            key: const Key('doctorDetailLoadingView'),
            appBar: appBar,
            message: l10n.doctorDetailLoadingMessage,
          );
        }

        if (status == DoctorDetailStatus.error) {
          return _buildError(appBar, l10n);
        }

        final Doctor? doctor = _controller.doctor;
        if (doctor == null) {
          return _buildError(appBar, l10n);
        }
        return _buildDetails(doctor, appBar, l10n);
      },
    );
  }

  Widget _buildError(AppBar appBar, AppLocalizations l10n) {
    final bool notFound = _controller.error == DoctorErrorCode.notFound;
    return AppErrorState(
      key: const Key('doctorDetailErrorView'),
      appBar: appBar,
      title: notFound ? l10n.doctorNotFoundTitle : l10n.doctorDetailErrorTitle,
      message: doctorErrorMessage(_controller.error, l10n),
      actions: <Widget>[
        if (notFound)
          AppButton(
            key: const Key('backToDoctorsButton'),
            label: l10n.backAction,
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).maybePop(),
            expand: true,
          )
        else
          AppButton(
            key: const Key('retryDoctorDetailsButton'),
            label: l10n.retryAction,
            onPressed: _controller.retry,
            expand: true,
          ),
      ],
    );
  }

  Widget _buildDetails(Doctor doctor, AppBar appBar, AppLocalizations l10n) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        top: false,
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
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.medical_services_outlined,
                        size: 48,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    doctor.fullName,
                    style: textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    doctor.specialization,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    child: DoctorAvailabilityBadge(
                      status: doctor.availabilityStatus,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppCard(
                    key: const Key('doctorDetailsCard'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _DoctorDetailRow(
                          label: l10n.doctorSpecializationLabel,
                          value: doctor.specialization,
                        ),
                        const Divider(height: AppSpacing.xl),
                        _DoctorDetailRow(
                          label: l10n.doctorConsultationDurationLabel,
                          value: formatDoctorConsultationDuration(
                            doctor.consultationDurationMinutes,
                            l10n,
                          ),
                        ),
                        const Divider(height: AppSpacing.xl),
                        _DoctorDetailRow(
                          label: l10n.doctorAvailabilityLabel,
                          value: doctorAvailabilityLabel(
                            doctor.availabilityStatus,
                            l10n,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (doctor.isActive)
                    AppButton(
                      key: const Key('bookAppointmentButton'),
                      label: l10n.appointmentBookingTitle,
                      onPressed: () => _openBooking(doctor),
                      expand: true,
                    )
                  else
                    AppNotice(
                      key: const Key('doctorUnavailableNotice'),
                      type: AppNoticeType.warning,
                      message: l10n.doctorNotAvailableForBooking,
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

class _DoctorDetailRow extends StatelessWidget {
  const _DoctorDetailRow({required this.label, required this.value});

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
          style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(value, style: textTheme.bodyLarge),
      ],
    );
  }
}
