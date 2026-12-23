import 'package:flutter/foundation.dart';

/// Opaque patient profile returned by the Dharampal Hospital backend.
///
/// The backend contract was not available when this milestone was built, so
/// no backend-specific fields are invented here. Once the real patient profile
/// API is provided, this model should be expanded to contain only the fields
/// that API actually returns and the app needs.
@immutable
class PatientProfile {
  const PatientProfile();
}
