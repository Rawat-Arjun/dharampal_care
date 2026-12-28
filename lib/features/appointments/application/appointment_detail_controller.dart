// ignore_for_file: prefer_initializing_formals

import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';
import 'package:flutter/foundation.dart';

/// Loading state of a single appointment's detail screen.
enum AppointmentDetailStatus { initial, loading, loaded, error }

/// Coordinates loading, doctor enrichment, cancellation and retry for one
/// appointment.
class AppointmentDetailController extends ChangeNotifier {
  AppointmentDetailController({
    required AppointmentRepository repository,
    required String appointmentId,
    DoctorRepository? doctorRepository,
  }) : _repository = repository,
       _appointmentId = appointmentId,
       _doctorRepository = doctorRepository;

  final AppointmentRepository _repository;
  final String _appointmentId;
  final DoctorRepository? _doctorRepository;

  AppointmentDetailStatus _status = AppointmentDetailStatus.initial;
  Appointment? _appointment;
  Doctor? _doctor;
  AppointmentErrorCode? _error;
  AppointmentErrorCode? _cancelError;
  bool _isCancelling = false;
  bool _cancelSucceeded = false;
  int _requestToken = 0;
  bool _disposed = false;

  AppointmentDetailStatus get status => _status;
  Appointment? get appointment => _appointment;

  /// Doctor details resolved from the existing doctor API, when available.
  Doctor? get doctor => _doctor;
  AppointmentErrorCode? get error => _error;
  AppointmentErrorCode? get cancelError => _cancelError;
  bool get isCancelling => _isCancelling;
  bool get cancelSucceeded => _cancelSucceeded;

  Future<void> load() async {
    final int token = ++_requestToken;
    _status = AppointmentDetailStatus.loading;
    _error = null;
    _cancelError = null;
    _cancelSucceeded = false;
    _notify();
    try {
      final Appointment appointment = await _repository.getAppointmentById(
        _appointmentId,
      );
      Doctor? doctor;
      final DoctorRepository? doctorRepository = _doctorRepository;
      if (doctorRepository != null) {
        try {
          doctor = await doctorRepository.getDoctorById(appointment.doctorId);
        } on DoctorException {
          doctor = null;
        } catch (_) {
          doctor = null;
        }
      }
      if (!_isActive(token)) {
        return;
      }
      _appointment = appointment;
      _doctor = doctor;
      _status = AppointmentDetailStatus.loaded;
      _notify();
    } on AppointmentException catch (error) {
      _setError(token, error.code);
    } catch (_) {
      _setError(token, AppointmentErrorCode.unknown);
    }
  }

  Future<void> retry() => load();

  Future<void> cancel() async {
    final Appointment? current = _appointment;
    if (_disposed || _isCancelling || current == null || !current.isBooked) {
      return;
    }
    _isCancelling = true;
    _cancelError = null;
    _cancelSucceeded = false;
    _notify();
    try {
      final Appointment updated = await _repository.cancelAppointment(
        current.id,
      );
      if (_disposed) {
        return;
      }
      _appointment = updated;
      _isCancelling = false;
      _cancelSucceeded = true;
      _notify();
    } on AppointmentException catch (error) {
      _setCancelError(error.code);
    } catch (_) {
      _setCancelError(AppointmentErrorCode.unknown);
    }
  }

  void clearCancelError() {
    if (_cancelError == null || _disposed) {
      return;
    }
    _cancelError = null;
    _notify();
  }

  void _setError(int token, AppointmentErrorCode code) {
    if (!_isActive(token)) {
      return;
    }
    _appointment = null;
    _doctor = null;
    _error = code;
    _status = AppointmentDetailStatus.error;
    _notify();
  }

  void _setCancelError(AppointmentErrorCode code) {
    if (_disposed) {
      return;
    }
    _isCancelling = false;
    _cancelError = code;
    _notify();
  }

  bool _isActive(int token) => !_disposed && token == _requestToken;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _requestToken++;
    super.dispose();
  }
}
