import 'fakes.dart';

const String sampleQueueEstimateNoteJson = sampleQueueEstimateNote;

Map<String, dynamic> queueEntryJson({
  String id = fakeQueueEntryId,
  String patientId = fakeQueuePatientId,
  String doctorId = fakeQueueDoctorId,
  String? appointmentId,
  int tokenNumber = 1,
  String queueDate = '2026-12-27',
  String priority = 'normal',
  String status = 'waiting',
  String createdAt = '2026-12-27T09:00:00.000Z',
  String updatedAt = '2026-12-27T09:00:00.000Z',
}) {
  return <String, dynamic>{
    'id': id,
    'patientId': patientId,
    'doctorId': doctorId,
    'appointmentId': appointmentId,
    'tokenNumber': tokenNumber,
    'queueDate': queueDate,
    'priority': priority,
    'status': status,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}

Map<String, dynamic> queueStatusJson({
  Map<String, dynamic>? queueEntry,
  int? position = 1,
  int estimatedWaitMinutes = 0,
  String estimateNote = sampleQueueEstimateNote,
}) {
  return <String, dynamic>{
    'status': 'ok',
    'queueEntry': queueEntry ?? queueEntryJson(),
    'position': position,
    'estimatedWaitMinutes': estimatedWaitMinutes,
    'estimateNote': estimateNote,
  };
}
