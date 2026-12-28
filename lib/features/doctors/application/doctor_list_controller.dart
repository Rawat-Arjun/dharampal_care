// ignore_for_file: prefer_initializing_formals

import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';
import 'package:flutter/foundation.dart';

/// Loading state of the active doctor list.
enum DoctorListStatus { initial, loading, loaded, error }

/// Coordinates loading, error reporting and retry for the doctor list.
class DoctorListController extends ChangeNotifier {
  DoctorListController({required DoctorRepository repository})
    : _repository = repository;

  final DoctorRepository _repository;

  DoctorListStatus _status = DoctorListStatus.initial;
  List<Doctor> _doctors = const <Doctor>[];
  DoctorErrorCode? _error;
  int _requestToken = 0;
  bool _disposed = false;

  DoctorListStatus get status => _status;
  List<Doctor> get doctors => _doctors;
  DoctorErrorCode? get error => _error;

  Future<void> load() async {
    final int token = ++_requestToken;
    _status = DoctorListStatus.loading;
    _error = null;
    _notify();
    try {
      final List<Doctor> doctors = await _repository.getActiveDoctors();
      if (!_isActive(token)) {
        return;
      }
      _doctors = doctors;
      _status = DoctorListStatus.loaded;
      _notify();
    } on DoctorException catch (error) {
      _setError(token, error.code);
    } catch (_) {
      _setError(token, DoctorErrorCode.unknown);
    }
  }

  Future<void> retry() => load();

  void _setError(int token, DoctorErrorCode code) {
    if (!_isActive(token)) {
      return;
    }
    _doctors = const <Doctor>[];
    _error = code;
    _status = DoctorListStatus.error;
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
