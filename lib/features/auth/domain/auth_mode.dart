/// Whether the patient is trying to log in to an existing account or create
/// a new patient account.
///
/// Both authentication methods (mobile number and email) use the same patient
/// account and are only differentiated in the UI for now.
enum AuthMode { login, register }
