// ignore_for_file: prefer_initializing_formals

import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:flutter/foundation.dart';

/// Coordinates booking submission, loading and error state for one doctor.
class AppointmentBookingController extends ChangeNotifier {
  AppointmentBookingController({required AppointmentRepository repository})
    : _repository = repository;

  final AppointmentRepository _repository;

  bool _isSubmitting = false;
  AppointmentErrorCode? _error;
  Appointment? _bookedAppointment;
  bool _disposed = false;

  bool get isSubmitting => _isSubmitting;
  AppointmentErrorCode? get error => _error;
  Appointment? get bookedAppointment => _bookedAppointment;

  /// Submits the booking request. Returns true when the backend created the
  /// appointment and false when validation or transport failed.
  Future<bool> submit({
    required String doctorId,
    required DateTime scheduledAt,
  }) async {
    if (_disposed || _isSubmitting) {
      return false;
    }
    _isSubmitting = true;
    _error = null;
    _notify();
    try {
      final Appointment appointment = await _repository.bookAppointment(
        doctorId: doctorId,
        scheduledAt: scheduledAt,
      );
      if (_disposed) {
        return false;
      }
      _bookedAppointment = appointment;
      _isSubmitting = false;
      _notify();
      return true;
    } on AppointmentException catch (error) {
      _setError(error.code);
      return false;
    } catch (_) {
      _setError(AppointmentErrorCode.unknown);
      return false;
    }
  }

  void clearError() {
    if (_error == null || _disposed) {
      return;
    }
    _error = null;
    _notify();
  }

  void _setError(AppointmentErrorCode code) {
    if (_disposed) {
      return;
    }
    _isSubmitting = false;
    _error = code;
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
