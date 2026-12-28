import 'dart:convert';

import 'package:dharampal_care/features/appointments/data/api_appointment_service.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/doctors/data/api_doctor_service.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/presentation/screens/doctor_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/fakes.dart';
import '../../auth/presentation/auth_test_helpers.dart';
import '../../doctors/test_helpers.dart';
import '../test_helpers.dart';

const String _doctorId = '64b7f0c2a1b2c3d4e5f60718';
const String _appointmentId = '64b7f0c2a1b2c3d4e5f60720';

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
    'authenticated patient books, views and cancels an appointment over HTTP',
    (WidgetTester tester) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _patient);
      final List<http.Request> requests = <http.Request>[];
      Map<String, dynamic>? bookingBody;
      Map<String, dynamic> currentAppointment = appointmentJson(
        id: _appointmentId,
        doctorId: _doctorId,
      );

      Future<http.Response> handle(http.Request request) async {
        requests.add(request);
        final String path = request.url.path;
        if (request.method == 'GET' && path == '/doctors') {
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'doctors': <Object>[doctorJson(id: _doctorId)],
          }, 200);
        }
        if (request.method == 'GET' && path == '/doctors/$_doctorId') {
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'doctor': doctorJson(id: _doctorId),
          }, 200);
        }
        if (request.method == 'POST' && path == '/appointments') {
          bookingBody = jsonDecode(request.body) as Map<String, dynamic>;
          currentAppointment = appointmentJson(
            id: _appointmentId,
            doctorId: _doctorId,
            scheduledAt: bookingBody!['scheduledAt'] as String,
          );
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'message': 'Appointment booked',
            'appointment': currentAppointment,
          }, 201);
        }
        if (request.method == 'GET' && path == '/appointments/me') {
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'appointments': <Object>[currentAppointment],
          }, 200);
        }
        if (request.method == 'GET' &&
            path == '/appointments/$_appointmentId') {
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'appointment': currentAppointment,
          }, 200);
        }
        if (request.method == 'PATCH' &&
            path == '/appointments/$_appointmentId/cancel') {
          currentAppointment = <String, dynamic>{
            ...currentAppointment,
            'status': 'cancelled',
            'updatedAt': '2026-12-27T11:00:00.000Z',
          };
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'message': 'Appointment cancelled',
            'appointment': currentAppointment,
          }, 200);
        }
        return jsonResponse(<String, Object>{
          'status': 'error',
          'message': 'Not found',
        }, 404);
      }

      final DoctorRepository doctorRepository = DoctorRepository(
        service: ApiDoctorService(
          createTestApiClient(authService: auth, handler: handle).client,
        ),
      );
      final AppointmentRepository appointmentRepository = AppointmentRepository(
        service: ApiAppointmentService(
          createTestApiClient(authService: auth, handler: handle).client,
        ),
      );

      await pumpTestApp(
        tester,
        authService: auth,
        profileService: FakePatientProfileService(
          profile: samplePatientProfile(),
        ),
        doctorRepository: doctorRepository,
        appointmentRepository: appointmentRepository,
      );

      expect(requests, hasLength(2));
      expect(
        requests.map((http.Request request) => request.url.path).toSet(),
        <String>{'/doctors', '/appointments/me'},
      );

      await tapFinder(tester, find.byKey(const Key('doctorCard_$_doctorId')));
      expect(find.byType(DoctorDetailScreen), findsOneWidget);
      expect(requests.last.url.path, '/doctors/$_doctorId');

      await tapFinder(tester, find.byKey(const Key('bookAppointmentButton')));
      expect(find.widgetWithText(AppBar, 'Book appointment'), findsOneWidget);

      await tapFinder(tester, find.byKey(const Key('appointmentDateField')));
      await tapFinder(tester, find.text('OK'));
      await tapFinder(tester, find.byKey(const Key('appointmentTimeField')));
      await tapFinder(tester, find.text('OK'));
      await tapFinder(
        tester,
        find.byKey(const Key('submitAppointmentBookingButton')),
      );

      expect(bookingBody, isNotNull);
      expect(bookingBody!.keys.toSet(), <String>{'doctorId', 'scheduledAt'});
      expect(bookingBody!['doctorId'], _doctorId);
      expect(bookingBody!['scheduledAt'], endsWith('Z'));
      final http.Request bookingRequest = requests.firstWhere(
        (http.Request request) => request.method == 'POST',
      );
      expect(bookingRequest.method, 'POST');
      expect(
        bookingRequest.url.toString(),
        'https://api.example.com/appointments',
      );
      expect(
        bookingRequest.headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(find.text('Appointment booked'), findsOneWidget);

      await tapFinder(tester, find.byKey(const Key('bookingDoneButton')));
      expect(find.byType(DoctorDetailScreen), findsOneWidget);
      await tapFinder(tester, find.byType(BackButton));

      await tapFinder(tester, find.text('Appointments').last);
      final http.Request listRequest = requests.last;
      expect(listRequest.method, 'GET');
      expect(listRequest.url.path, '/appointments/me');
      expect(
        listRequest.headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(
        find.byKey(const Key('appointmentCard_$_appointmentId')),
        findsOneWidget,
      );
      expect(find.text('Booked'), findsOneWidget);
      final int listRequestsBeforeCancel = requests
          .where(
            (http.Request request) =>
                request.method == 'GET' &&
                request.url.path == '/appointments/me',
          )
          .length;

      await tapFinder(
        tester,
        find.byKey(const Key('appointmentCard_$_appointmentId')),
      );
      expect(
        requests.where(
          (http.Request request) =>
              request.method == 'GET' &&
              request.url.path == '/appointments/$_appointmentId',
        ),
        hasLength(1),
      );
      expect(find.byKey(const Key('appointmentDetailsCard')), findsOneWidget);

      await tapFinder(tester, find.byKey(const Key('cancelAppointmentButton')));
      await tapFinder(
        tester,
        find.byKey(const Key('confirmCancelAppointmentButton')),
      );

      final http.Request cancelRequest = requests.firstWhere(
        (http.Request request) => request.method == 'PATCH',
      );
      expect(cancelRequest.url.path, '/appointments/$_appointmentId/cancel');
      expect(cancelRequest.body, isEmpty);
      expect(
        cancelRequest.headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(find.text('Cancelled'), findsNWidgets(2));
      expect(find.text('Appointment cancelled.'), findsOneWidget);
      expect(
        requests
            .where(
              (http.Request request) =>
                  request.method == 'GET' &&
                  request.url.path == '/appointments/me',
            )
            .length,
        greaterThan(listRequestsBeforeCancel),
      );
      await tapFinder(tester, find.byType(BackButton));
      expect(
        find.byKey(const Key('appointmentCard_$_appointmentId')),
        findsOneWidget,
      );
      expect(find.text('Cancelled'), findsOneWidget);
    },
  );
}
