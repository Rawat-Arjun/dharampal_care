import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_card.dart';
import 'package:dharampal_care/core/widgets/app_notice.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/features/appointments/application/appointment_detail_controller.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:dharampal_care/features/appointments/presentation/appointment_display.dart';
import 'package:dharampal_care/features/appointments/presentation/widgets/appointment_status_badge.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:flutter/material.dart';

/// Detail screen for one appointment fetched from `GET /appointments/:id`.
///
/// Booked appointments can be cancelled through
/// `PATCH /appointments/:id/cancel`. The backend response updates the
/// displayed status.
class AppointmentDetailScreen extends StatefulWidget {
  const AppointmentDetailScreen({
    super.key,
    required this.appointmentId,
    required this.appointmentRepository,
    this.doctorRepository,
  });

  final String appointmentId;
  final AppointmentRepository appointmentRepository;
  final DoctorRepository? doctorRepository;

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  late AppointmentDetailController _controller;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  @override
  void didUpdateWidget(covariant AppointmentDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appointmentId != widget.appointmentId ||
        oldWidget.appointmentRepository != widget.appointmentRepository ||
        oldWidget.doctorRepository != widget.doctorRepository) {
      _controller.dispose();
      _createController();
    }
  }

  void _createController() {
    _controller = AppointmentDetailController(
      repository: widget.appointmentRepository,
      appointmentId: widget.appointmentId,
      doctorRepository: widget.doctorRepository,
    );
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirmCancel() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.appointmentCancelConfirmTitle),
          content: Text(l10n.appointmentCancelConfirmMessage),
          actions: <Widget>[
            TextButton(
              key: const Key('keepAppointmentButton'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.appointmentCancelConfirmKeep),
            ),
            FilledButton(
              key: const Key('confirmCancelAppointmentButton'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.appointmentCancelAction),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      await _controller.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppBar appBar = AppBar(title: Text(l10n.appointmentDetailTitle));

    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        final AppointmentDetailStatus status = _controller.status;
        if (status == AppointmentDetailStatus.initial ||
            status == AppointmentDetailStatus.loading) {
          return AppLoadingView(
            key: const Key('appointmentDetailLoadingView'),
            appBar: appBar,
            message: l10n.appointmentDetailLoadingMessage,
          );
        }

        if (status == AppointmentDetailStatus.error) {
          return _buildError(appBar, l10n);
        }

        final Appointment? appointment = _controller.appointment;
        if (appointment == null) {
          return _buildError(appBar, l10n);
        }
        return _buildDetails(appointment, appBar, l10n);
      },
    );
  }

  Widget _buildError(AppBar appBar, AppLocalizations l10n) {
    final AppointmentErrorCode? error = _controller.error;
    final bool terminal =
        error == AppointmentErrorCode.notFound ||
        error == AppointmentErrorCode.forbidden;
    return AppErrorState(
      key: const Key('appointmentDetailErrorView'),
      appBar: appBar,
      title: error == AppointmentErrorCode.notFound
          ? l10n.appointmentNotFoundTitle
          : l10n.appointmentDetailErrorTitle,
      message: appointmentErrorMessage(
        error,
        l10n,
        context: AppointmentErrorContext.detail,
      ),
      actions: <Widget>[
        if (terminal)
          AppButton(
            key: const Key('backToAppointmentsButton'),
            label: l10n.backAction,
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).maybePop(),
            expand: true,
          )
        else
          AppButton(
            key: const Key('retryAppointmentDetailsButton'),
            label: l10n.retryAction,
            onPressed: _controller.retry,
            expand: true,
          ),
      ],
    );
  }

  Widget _buildDetails(
    Appointment appointment,
    AppBar appBar,
    AppLocalizations l10n,
  ) {
    final Doctor? doctor = _controller.doctor;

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
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.calendar_month_outlined,
                        size: 40,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Align(
                    child: AppointmentStatusBadge(status: appointment.status),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppCard(
                    key: const Key('appointmentDetailsCard'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (doctor != null) ...<Widget>[
                          _AppointmentDetailRow(
                            label: l10n.appointmentDoctorLabel,
                            value: doctor.fullName,
                          ),
                          const Divider(height: AppSpacing.xl),
                          _AppointmentDetailRow(
                            label: l10n.doctorSpecializationLabel,
                            value: doctor.specialization,
                          ),
                          const Divider(height: AppSpacing.xl),
                        ],
                        _AppointmentDetailRow(
                          label: l10n.appointmentDateTimeLabel,
                          value: formatAppointmentDateTime(
                            appointment.scheduledAt,
                            context,
                          ),
                        ),
                        const Divider(height: AppSpacing.xl),
                        _AppointmentDetailRow(
                          label: l10n.appointmentDurationLabel,
                          value: formatAppointmentDuration(
                            appointment.durationMinutes,
                            l10n,
                          ),
                        ),
                        const Divider(height: AppSpacing.xl),
                        _AppointmentDetailRow(
                          label: l10n.appointmentStatusLabel,
                          value: appointmentStatusLabel(
                            appointment.status,
                            l10n,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_controller.cancelError != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    AppNotice(
                      key: const Key('cancelAppointmentErrorNotice'),
                      type: AppNoticeType.error,
                      message: appointmentErrorMessage(
                        _controller.cancelError,
                        l10n,
                        context: AppointmentErrorContext.cancel,
                      ),
                    ),
                  ],
                  if (_controller.cancelSucceeded) ...<Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    AppNotice(
                      key: const Key('appointmentCancelledNotice'),
                      type: AppNoticeType.success,
                      message: l10n.appointmentCancelSuccessMessage,
                    ),
                  ],
                  if (appointment.isBooked) ...<Widget>[
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(
                      key: const Key('cancelAppointmentButton'),
                      label: l10n.appointmentCancelAction,
                      variant: AppButtonVariant.secondary,
                      onPressed: _controller.isCancelling
                          ? null
                          : _confirmCancel,
                      isLoading: _controller.isCancelling,
                      expand: true,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppointmentDetailRow extends StatelessWidget {
  const _AppointmentDetailRow({required this.label, required this.value});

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
