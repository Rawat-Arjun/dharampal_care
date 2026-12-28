// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:flutter/foundation.dart';

/// Loading state of the signed-in patient's appointment list.
enum AppointmentListStatus { initial, loading, loaded, error }

/// Coordinates loading, error reporting, retry and refresh for appointments.
class AppointmentListController extends ChangeNotifier {
  AppointmentListController({required AppointmentRepository repository})
    : _repository = repository {
    _repository.addListener(_onRepositoryChanged);
  }

  final AppointmentRepository _repository;

  AppointmentListStatus _status = AppointmentListStatus.initial;
  List<Appointment> _appointments = const <Appointment>[];
  AppointmentErrorCode? _error;
  int _requestToken = 0;
  bool _disposed = false;

  AppointmentListStatus get status => _status;
  List<Appointment> get appointments => _appointments;
  AppointmentErrorCode? get error => _error;

  Future<void> load() async {
    final int token = ++_requestToken;
    _status = AppointmentListStatus.loading;
    _error = null;
    _notify();
    try {
      final List<Appointment> appointments = await _repository
          .getMyAppointments();
      if (!_isActive(token)) {
        return;
      }
      _appointments = appointments;
      _status = AppointmentListStatus.loaded;
      _notify();
    } on AppointmentException catch (error) {
      _setError(token, error.code);
    } catch (_) {
      _setError(token, AppointmentErrorCode.unknown);
    }
  }

  Future<void> retry() => load();

  void _onRepositoryChanged() {
    unawaited(load());
  }

  void _setError(int token, AppointmentErrorCode code) {
    if (!_isActive(token)) {
      return;
    }
    _appointments = const <Appointment>[];
    _error = code;
    _status = AppointmentListStatus.error;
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
    _repository.removeListener(_onRepositoryChanged);
    _disposed = true;
    _requestToken++;
    super.dispose();
  }
}
