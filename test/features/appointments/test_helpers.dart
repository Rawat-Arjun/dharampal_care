Map<String, dynamic> appointmentJson({
  String id = '64b7f0c2a1b2c3d4e5f60720',
  String patientId = '64b7f0c2a1b2c3d4e5f60721',
  String doctorId = '64b7f0c2a1b2c3d4e5f60718',
  String scheduledAt = '2026-12-28T10:00:00.000Z',
  int durationMinutes = 20,
  String status = 'booked',
  String createdAt = '2026-12-27T09:30:00.000Z',
  String updatedAt = '2026-12-27T09:30:00.000Z',
}) {
  return <String, dynamic>{
    'id': id,
    'patientId': patientId,
    'doctorId': doctorId,
    'scheduledAt': scheduledAt,
    'durationMinutes': durationMinutes,
    'status': status,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}
