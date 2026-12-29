// ignore_for_file: prefer_initializing_formals

import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';
import 'package:flutter/foundation.dart';

/// Loading state of a single doctor's detail screen.
enum DoctorDetailStatus { initial, loading, loaded, error }

/// Coordinates loading, error reporting and retry for doctor details.
class DoctorDetailController extends ChangeNotifier {
  DoctorDetailController({
    required DoctorRepository repository,
    required String doctorId,
  }) : _repository = repository,
       _doctorId = doctorId;

  final DoctorRepository _repository;
  final String _doctorId;

  DoctorDetailStatus _status = DoctorDetailStatus.initial;
  Doctor? _doctor;
  DoctorErrorCode? _error;
  int _requestToken = 0;
  bool _disposed = false;

  DoctorDetailStatus get status => _status;
  Doctor? get doctor => _doctor;
  DoctorErrorCode? get error => _error;

  Future<void> load() async {
    final int token = ++_requestToken;
    _status = DoctorDetailStatus.loading;
    _error = null;
    _notify();
    try {
      final Doctor doctor = await _repository.getDoctorById(_doctorId);
      if (!_isActive(token)) {
        return;
      }
      _doctor = doctor;
      _status = DoctorDetailStatus.loaded;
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
    _doctor = null;
    _error = code;
    _status = DoctorDetailStatus.error;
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
