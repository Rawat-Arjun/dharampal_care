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
import '../test_helpers.dart';

const String _doctorOneId = '64b7f0c2a1b2c3d4e5f60718';
const String _doctorTwoId = '64b7f0c2a1b2c3d4e5f60719';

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

  testWidgets('authenticated Home loads doctors and detail over HTTP', (
    WidgetTester tester,
  ) async {
    final FakeAuthService auth = FakeAuthService(currentUser: _patient);
    final List<http.Request> requests = <http.Request>[];
    final DoctorRepository repository = DoctorRepository(
      service: ApiDoctorService(
        createTestApiClient(
          authService: auth,
          handler: (http.Request request) async {
            requests.add(request);
            if (request.url.path == '/doctors') {
              return jsonResponse(<String, Object>{
                'status': 'ok',
                'doctors': <Object>[
                  doctorJson(),
                  doctorJson(
                    id: _doctorTwoId,
                    fullName: 'Dr. Priya Singh',
                    specialization: 'Dermatology',
                    consultationDurationMinutes: 15,
                  ),
                ],
              }, 200);
            }
            if (request.url.path == '/doctors/$_doctorOneId') {
              return jsonResponse(<String, Object>{
                'status': 'ok',
                'doctor': doctorJson(),
              }, 200);
            }
            return jsonResponse(<String, Object>{
              'status': 'error',
              'message': 'Doctor not found',
            }, 404);
          },
        ).client,
      ),
    );

    await pumpTestApp(
      tester,
      authService: auth,
      profileService: FakePatientProfileService(
        profile: samplePatientProfile(),
      ),
      doctorRepository: repository,
    );

    expect(requests, hasLength(1));
    expect(requests.single.method, 'GET');
    expect(requests.single.url.toString(), 'https://api.example.com/doctors');
    expect(
      requests.single.headers['authorization'],
      'Bearer fake-firebase-id-token',
    );
    expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
    expect(find.text('Dr. Priya Singh'), findsOneWidget);
    expect(find.text('20 minutes'), findsOneWidget);
    expect(find.text('15 minutes'), findsOneWidget);

    await tapFinder(tester, find.byKey(const Key('doctorCard_$_doctorOneId')));

    expect(requests, hasLength(2));
    expect(requests.last.method, 'GET');
    expect(
      requests.last.url.toString(),
      'https://api.example.com/doctors/$_doctorOneId',
    );
    expect(
      requests.last.headers['authorization'],
      'Bearer fake-firebase-id-token',
    );
    expect(find.byType(DoctorDetailScreen), findsOneWidget);
    expect(find.text('Doctor details'), findsOneWidget);
    expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
    expect(find.text('Cardiology'), findsNWidgets(2));
    expect(find.text('20 minutes'), findsOneWidget);
    expect(find.text('Active'), findsNWidgets(2));
  });

  testWidgets('HTTP list failure shows localized error and retries', (
    WidgetTester tester,
  ) async {
    final FakeAuthService auth = FakeAuthService(currentUser: _patient);
    final List<http.Request> requests = <http.Request>[];
    int listAttempts = 0;
    final DoctorRepository repository = DoctorRepository(
      service: ApiDoctorService(
        createTestApiClient(
          authService: auth,
          handler: (http.Request request) async {
            requests.add(request);
            if (request.url.path == '/doctors') {
              listAttempts++;
              if (listAttempts == 1) {
                return jsonResponse(<String, Object>{
                  'status': 'error',
                  'message': 'Internal server error',
                }, 500);
              }
              return jsonResponse(<String, Object>{
                'status': 'ok',
                'doctors': <Object>[doctorJson()],
              }, 200);
            }
            return jsonResponse(<String, Object>{'status': 'error'}, 404);
          },
        ).client,
      ),
    );

    await pumpTestApp(
      tester,
      authService: auth,
      profileService: FakePatientProfileService(
        profile: samplePatientProfile(),
      ),
      doctorRepository: repository,
    );

    expect(find.byKey(const Key('homeDoctorsError')), findsOneWidget);
    expect(find.text("We couldn't load doctors"), findsOneWidget);
    expect(
      find.text(
        'The hospital service is having trouble right now. Please try again '
        'in a moment.',
      ),
      findsOneWidget,
    );
    expect(requests, hasLength(1));

    await tapFinder(tester, find.byKey(const Key('homeRetryDoctorsButton')));

    expect(requests, hasLength(2));
    expect(requests.last.url.path, '/doctors');
    expect(
      requests.last.headers['authorization'],
      'Bearer fake-firebase-id-token',
    );
    expect(find.byKey(const Key('homeDoctorsError')), findsNothing);
    expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
  });
}
