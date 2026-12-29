import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/queue/data/api_queue_service.dart';
import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../appointments/fakes.dart';
import '../../auth/fakes.dart';
import '../../auth/presentation/auth_test_helpers.dart';
import '../../doctors/fakes.dart';
import '../../doctors/test_helpers.dart';
import '../fakes.dart';
import '../test_helpers.dart';

const String _queueEntryId = '64b7f0c2a1b2c3d4e5f60721';

const AuthUser _patient = AuthUser(
  uid: 'patient-1',
  email: 'anita@example.com',
  displayName: 'Anita Sharma',
  providerIds: <String>{'password'},
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
    'authenticated patient views and manually refreshes the live queue over HTTP',
    (WidgetTester tester) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _patient);
      final List<http.Request> requests = <http.Request>[];
      bool isActive = true;

      Map<String, dynamic> currentEntry() {
        return queueEntryJson(
          id: _queueEntryId,
          tokenNumber: 3,
          status: isActive ? 'waiting' : 'completed',
        );
      }

      Future<http.Response> handle(http.Request request) async {
        requests.add(request);
        final String path = request.url.path;
        if (request.method == 'GET' && path == '/queue/me') {
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'queueEntries': <Object>[if (isActive) currentEntry()],
          }, 200);
        }
        if (request.method == 'GET' && path == '/queue/$_queueEntryId/status') {
          return jsonResponse(
            queueStatusJson(
              queueEntry: currentEntry(),
              position: isActive ? 2 : null,
              estimatedWaitMinutes: isActive ? 20 : 0,
            ),
            200,
          );
        }
        return jsonResponse(<String, Object>{
          'status': 'error',
          'message': 'Not found',
        }, 404);
      }

      final QueueRepository queueRepository = QueueRepository(
        service: ApiQueueService(
          createTestApiClient(authService: auth, handler: handle).client,
        ),
      );

      await pumpTestApp(
        tester,
        authService: auth,
        profileService: FakePatientProfileService(
          profile: samplePatientProfile(),
        ),
        doctorRepository: DoctorRepository(service: FakeDoctorService()),
        appointmentRepository: AppointmentRepository(
          service: FakeAppointmentService(appointments: <Appointment>[]),
        ),
        queueRepository: queueRepository,
      );

      // The Queue tab is lazy: no queue request is made before it is opened.
      expect(requests, isEmpty);

      await tapFinder(
        tester,
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('My Queue'),
        ),
      );

      expect(requests, hasLength(2));
      expect(requests[0].method, 'GET');
      expect(requests[0].url.toString(), 'https://api.example.com/queue/me');
      expect(
        requests[0].headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(requests[0].headers.containsKey('content-type'), isFalse);
      expect(requests[0].body, isEmpty);
      expect(requests[1].method, 'GET');
      expect(
        requests[1].url.toString(),
        'https://api.example.com/queue/$_queueEntryId/status',
      );
      expect(
        requests[1].headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(requests[1].headers.containsKey('content-type'), isFalse);
      expect(requests[1].body, isEmpty);

      expect(find.text('Token 3'), findsOneWidget);
      expect(find.text('Waiting'), findsOneWidget);
      expect(find.text('Position 2'), findsOneWidget);
      expect(find.text('20 min'), findsOneWidget);
      expect(find.text(sampleQueueEstimateNote), findsOneWidget);

      // Backend staff complete the visit; the patient app only refreshes reads.
      isActive = false;
      await tapFinder(tester, find.byKey(const Key('refreshQueueButton')));

      expect(requests, hasLength(4));
      expect(
        requests.skip(2).map((http.Request request) => request.url.path),
        <String>['/queue/me', '/queue/$_queueEntryId/status'],
      );
      expect(
        requests.where((http.Request request) => request.method != 'GET'),
        isEmpty,
      );
      expect(find.text('Recent queue status'), findsOneWidget);
      expect(find.text('Token 3'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(
        find.text('Your visit for this token is complete.'),
        findsOneWidget,
      );
      expect(find.text('Position 2'), findsNothing);
      expectNoException(tester);
    },
  );
}
