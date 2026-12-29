// ignore_for_file: prefer_initializing_formals

import 'package:dharampal_care/features/appointments/application/appointment_list_controller.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/doctors/application/doctor_list_controller.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/home/domain/upcoming_appointment.dart';
import 'package:flutter/foundation.dart';

/// Coordinates the independently loaded doctor and appointment sections of the
/// patient home dashboard.
///
/// The dashboard reuses [DoctorListController] and [AppointmentListController]
/// so it keeps their loading, error, retry and repository-notification
/// behaviour without adding another API or service layer.
class HomeDashboardController extends ChangeNotifier {
  HomeDashboardController({
    required DoctorRepository doctorRepository,
    required AppointmentRepository appointmentRepository,
    DateTime Function()? clock,
  }) : doctors = DoctorListController(repository: doctorRepository),
       appointments = AppointmentListController(
         repository: appointmentRepository,
       ),
       _clock = clock ?? DateTime.now {
    doctors.addListener(_forwardChange);
    appointments.addListener(_forwardChange);
  }

  final DoctorListController doctors;
  final AppointmentListController appointments;
  final DateTime Function() _clock;
  bool _disposed = false;

  /// The next booked appointment in the future, if one exists.
  Appointment? get upcomingAppointment =>
      findUpcomingAppointment(appointments.appointments, now: _clock());

  /// Starts loading both dashboard sections independently.
  Future<void> load() async {
    await Future.wait<void>(<Future<void>>[
      doctors.load(),
      appointments.load(),
    ]);
  }

  Future<void> retryDoctors() => doctors.retry();

  Future<void> retryAppointments() => appointments.retry();

  void _forwardChange() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    doctors.removeListener(_forwardChange);
    appointments.removeListener(_forwardChange);
    doctors.dispose();
    appointments.dispose();
    super.dispose();
  }
}
