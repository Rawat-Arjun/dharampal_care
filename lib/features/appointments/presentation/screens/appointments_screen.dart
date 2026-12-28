import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/features/appointments/application/appointment_list_controller.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/data/unconfigured_appointment_service.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/presentation/appointment_display.dart';
import 'package:dharampal_care/features/appointments/presentation/screens/appointment_detail_screen.dart';
import 'package:dharampal_care/features/appointments/presentation/widgets/appointment_card.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:flutter/material.dart';

/// Appointments destination showing the signed-in patient's appointments.
///
/// The list is loaded from `GET /appointments/me` through
/// [AppointmentRepository]. Tapping an appointment opens
/// [AppointmentDetailScreen], which fetches `GET /appointments/:id`.
class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({
    super.key,
    this.appointmentRepository,
    this.doctorRepository,
  });

  final AppointmentRepository? appointmentRepository;

  /// Optional doctor directory used to show doctor details on appointment
  /// detail screens.
  final DoctorRepository? doctorRepository;

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late final AppointmentRepository _fallbackRepository = AppointmentRepository(
    service: const UnconfiguredAppointmentService(),
  );
  late AppointmentListController _controller;

  AppointmentRepository get _repository =>
      widget.appointmentRepository ?? _fallbackRepository;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  @override
  void didUpdateWidget(covariant AppointmentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appointmentRepository != widget.appointmentRepository) {
      _controller.dispose();
      _createController();
    }
  }

  void _createController() {
    _controller = AppointmentListController(repository: _repository);
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openAppointment(Appointment appointment) {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => AppointmentDetailScreen(
            appointmentId: appointment.id,
            appointmentRepository: _repository,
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
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        final AppointmentListStatus status = _controller.status;
        if (status == AppointmentListStatus.initial ||
            status == AppointmentListStatus.loading) {
          return AppLoadingView(
            key: const Key('appointmentsLoadingView'),
            message: l10n.appointmentsLoadingMessage,
          );
        }

        if (status == AppointmentListStatus.error) {
          return AppErrorState(
            key: const Key('appointmentsErrorView'),
            title: l10n.appointmentsErrorTitle,
            message: appointmentErrorMessage(
              _controller.error,
              l10n,
              context: AppointmentErrorContext.list,
            ),
            actions: <Widget>[
              AppButton(
                key: const Key('retryAppointmentsButton'),
                label: l10n.retryAction,
                onPressed: _controller.retry,
                expand: true,
              ),
            ],
          );
        }

        final List<Appointment> appointments = _controller.appointments;
        if (appointments.isEmpty) {
          return AppEmptyState(
            key: const Key('appointmentsEmptyState'),
            icon: Icons.calendar_month_outlined,
            title: l10n.appointmentsEmptyTitle,
            message: l10n.appointmentsEmptyMessage,
            action: AppButton(
              key: const Key('refreshAppointmentsButton'),
              label: l10n.appointmentsRefreshAction,
              variant: AppButtonVariant.secondary,
              onPressed: _controller.retry,
              expand: true,
            ),
          );
        }

        return _buildAppointments(appointments, l10n);
      },
    );
  }

  Widget _buildAppointments(
    List<Appointment> appointments,
    AppLocalizations l10n,
  ) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            key: const Key('appointmentsListView'),
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: <Widget>[
              Text(l10n.appointmentsHeading, style: textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.appointmentsSubtitle,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final Appointment appointment in appointments) ...<Widget>[
                AppointmentCard(
                  key: Key('appointmentCard_${appointment.id}'),
                  appointment: appointment,
                  onTap: () => _openAppointment(appointment),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                key: const Key('refreshAppointmentsButton'),
                label: l10n.appointmentsRefreshAction,
                variant: AppButtonVariant.secondary,
                onPressed: _controller.retry,
                expand: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
