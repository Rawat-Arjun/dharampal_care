import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/doctors/application/doctor_list_controller.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/presentation/doctor_display.dart';
import 'package:dharampal_care/features/doctors/presentation/screens/doctor_detail_screen.dart';
import 'package:dharampal_care/features/doctors/presentation/widgets/doctor_card.dart';
import 'package:flutter/material.dart';

/// Full directory of active doctors opened from the home dashboard preview.
class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({
    super.key,
    required this.doctorRepository,
    this.appointmentRepository,
  });

  final DoctorRepository doctorRepository;
  final AppointmentRepository? appointmentRepository;

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  late DoctorListController _controller;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  @override
  void didUpdateWidget(covariant DoctorsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.doctorRepository != widget.doctorRepository) {
      _controller.dispose();
      _createController();
    }
  }

  void _createController() {
    _controller = DoctorListController(repository: widget.doctorRepository);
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
            doctorRepository: widget.doctorRepository,
            appointmentRepository: widget.appointmentRepository,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppBar appBar = AppBar(title: Text(l10n.doctorsHeading));

    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        final DoctorListStatus status = _controller.status;
        if (status == DoctorListStatus.initial ||
            status == DoctorListStatus.loading) {
          return AppLoadingView(
            key: const Key('doctorsLoadingView'),
            appBar: appBar,
            message: l10n.doctorsLoadingMessage,
          );
        }

        if (status == DoctorListStatus.error) {
          return AppErrorState(
            key: const Key('doctorsErrorView'),
            appBar: appBar,
            title: l10n.doctorsErrorTitle,
            message: doctorErrorMessage(_controller.error, l10n),
            actions: <Widget>[
              AppButton(
                key: const Key('retryDoctorsButton'),
                label: l10n.retryAction,
                onPressed: _controller.retry,
                expand: true,
              ),
            ],
          );
        }

        final List<Doctor> doctors = _controller.doctors;
        if (doctors.isEmpty) {
          return Scaffold(
            appBar: appBar,
            body: AppEmptyState(
              key: const Key('doctorsEmptyState'),
              icon: Icons.medical_services_outlined,
              title: l10n.doctorsEmptyTitle,
              message: l10n.doctorsEmptyMessage,
            ),
          );
        }

        return Scaffold(
          appBar: appBar,
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ListView(
                  key: const Key('doctorsListView'),
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  children: <Widget>[
                    Text(
                      l10n.doctorsSubtitle,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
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
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
