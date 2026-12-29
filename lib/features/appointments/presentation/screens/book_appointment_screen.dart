import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_card.dart';
import 'package:dharampal_care/core/widgets/app_notice.dart';
import 'package:dharampal_care/core/widgets/app_text_field.dart';
import 'package:dharampal_care/features/appointments/application/appointment_booking_controller.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/presentation/appointment_display.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/presentation/doctor_display.dart';
import 'package:flutter/material.dart';

/// Booking screen opened from an existing active doctor's detail screen.
///
/// Collects a future local date and time, waits for form validation, and
/// submits `POST /appointments` with only the backend's `doctorId` and
/// `scheduledAt` fields.
class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({
    super.key,
    required this.doctor,
    required this.appointmentRepository,
  });

  final Doctor doctor;
  final AppointmentRepository appointmentRepository;

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  late AppointmentBookingController _controller;

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _hasSubmitted = false;

  @override
  void initState() {
    super.initState();
    _controller = AppointmentBookingController(
      repository: widget.appointmentRepository,
    );
  }

  @override
  void didUpdateWidget(covariant BookAppointmentScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appointmentRepository != widget.appointmentRepository) {
      _controller.dispose();
      _controller = AppointmentBookingController(
        repository: widget.appointmentRepository,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  DateTime? get _scheduledAt {
    final DateTime? date = _selectedDate;
    final TimeOfDay? time = _selectedTime;
    if (date == null || time == null) {
      return null;
    }
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime initialDate =
        _selectedDate ?? today.add(const Duration(days: 1));
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: DateTime(now.year + 1, now.month, now.day),
      helpText: AppLocalizations.of(context).appointmentDatePickerHelp,
    );
    if (picked == null || !mounted) {
      return;
    }
    final MaterialLocalizations materialLocalizations =
        MaterialLocalizations.of(context);
    setState(() {
      _selectedDate = picked;
      _dateController.text = materialLocalizations.formatFullDate(picked);
      _controller.clearError();
    });
    _revalidateIfSubmitted();
  }

  Future<void> _pickTime() async {
    final DateTime now = DateTime.now();
    final TimeOfDay initialTime =
        _selectedTime ??
        TimeOfDay.fromDateTime(now.add(const Duration(hours: 1)));
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: AppLocalizations.of(context).appointmentTimePickerHelp,
    );
    if (picked == null || !mounted) {
      return;
    }
    final MaterialLocalizations materialLocalizations =
        MaterialLocalizations.of(context);
    final bool use24HourFormat =
        MediaQuery.maybeOf(context)?.alwaysUse24HourFormat ?? false;
    setState(() {
      _selectedTime = picked;
      _timeController.text = materialLocalizations.formatTimeOfDay(
        picked,
        alwaysUse24HourFormat: use24HourFormat,
      );
      _controller.clearError();
    });
    _revalidateIfSubmitted();
  }

  void _revalidateIfSubmitted() {
    if (!_hasSubmitted) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _formKey.currentState?.validate();
      }
    });
  }

  String? _validateDate(String? value) {
    if (_selectedDate == null) {
      return AppLocalizations.of(context).appointmentDateRequired;
    }
    return null;
  }

  String? _validateTime(String? value) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (_selectedTime == null) {
      return l10n.appointmentTimeRequired;
    }
    if (_selectedDate == null) {
      return null;
    }
    return validateAppointmentScheduledAt(_scheduledAt, DateTime.now(), l10n);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_hasSubmitted) {
      setState(() {
        _hasSubmitted = true;
      });
    }
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    final DateTime? scheduledAt = _scheduledAt;
    if (scheduledAt == null || !scheduledAt.isAfter(DateTime.now())) {
      form.validate();
      return;
    }
    await _controller.submit(
      doctorId: widget.doctor.id,
      scheduledAt: scheduledAt,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        final Appointment? booked = _controller.bookedAppointment;
        if (booked != null) {
          return _buildSuccess(l10n, booked);
        }
        return _buildForm(l10n);
      },
    );
  }

  Widget _buildForm(AppLocalizations l10n) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appointmentBookingTitle)),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _DoctorSummaryCard(doctor: widget.doctor),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      l10n.appointmentBookingHeading,
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.appointmentBookingSubtitle,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      key: const Key('appointmentDateField'),
                      label: l10n.appointmentDateLabel,
                      hintText: l10n.appointmentDateHint,
                      controller: _dateController,
                      readOnly: true,
                      onTap: _pickDate,
                      prefixIcon: const Icon(Icons.calendar_today_outlined),
                      validator: _validateDate,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      key: const Key('appointmentTimeField'),
                      label: l10n.appointmentTimeLabel,
                      hintText: l10n.appointmentTimeHint,
                      controller: _timeController,
                      readOnly: true,
                      onTap: _pickTime,
                      prefixIcon: const Icon(Icons.schedule_outlined),
                      validator: _validateTime,
                    ),
                    if (_controller.error != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      AppNotice(
                        key: const Key('bookingErrorNotice'),
                        type: AppNoticeType.error,
                        message: appointmentErrorMessage(
                          _controller.error,
                          l10n,
                          context: AppointmentErrorContext.booking,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(
                      key: const Key('submitAppointmentBookingButton'),
                      label: l10n.appointmentBookingSubmitAction,
                      onPressed: _controller.isSubmitting ? null : _submit,
                      isLoading: _controller.isSubmitting,
                      expand: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccess(AppLocalizations l10n, Appointment appointment) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Doctor doctor = widget.doctor;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appointmentBookingTitle)),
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
                        color: AppColors.successContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_outline,
                        size: 44,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    l10n.appointmentBookingSuccessTitle,
                    style: textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.appointmentBookingSuccessMessage,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppCard(
                    key: const Key('bookingConfirmationCard'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _BookingDetailRow(
                          label: l10n.appointmentDoctorLabel,
                          value: doctor.fullName,
                        ),
                        const Divider(height: AppSpacing.xl),
                        _BookingDetailRow(
                          label: l10n.doctorSpecializationLabel,
                          value: doctor.specialization,
                        ),
                        const Divider(height: AppSpacing.xl),
                        _BookingDetailRow(
                          label: l10n.appointmentDateTimeLabel,
                          value: formatAppointmentDateTime(
                            appointment.scheduledAt,
                            context,
                          ),
                        ),
                        const Divider(height: AppSpacing.xl),
                        _BookingDetailRow(
                          label: l10n.appointmentDurationLabel,
                          value: formatAppointmentDuration(
                            appointment.durationMinutes,
                            l10n,
                          ),
                        ),
                        const Divider(height: AppSpacing.xl),
                        _BookingDetailRow(
                          label: l10n.appointmentStatusLabel,
                          value: appointmentStatusLabel(
                            appointment.status,
                            l10n,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    key: const Key('bookingDoneButton'),
                    label: l10n.appointmentBookingDoneAction,
                    onPressed: () => Navigator.of(context).pop(appointment),
                    expand: true,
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

class _DoctorSummaryCard extends StatelessWidget {
  const _DoctorSummaryCard({required this.doctor});

  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AppCard(
      key: const Key('bookingDoctorCard'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.medical_services_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(doctor.fullName, style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  doctor.specialization,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.schedule_outlined,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      formatDoctorConsultationDuration(
                        doctor.consultationDurationMinutes,
                        l10n,
                      ),
                      style: textTheme.labelMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingDetailRow extends StatelessWidget {
  const _BookingDetailRow({required this.label, required this.value});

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
