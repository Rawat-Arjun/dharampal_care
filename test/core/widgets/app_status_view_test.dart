import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/core/widgets/app_card.dart';
import 'package:dharampal_care/core/widgets/app_notice.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(theme: AppTheme.light, home: child);
}

void main() {
  group('AppEmptyState', () {
    testWidgets('shows icon, title, message and optional action', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: AppEmptyState(
              icon: Icons.people_outline,
              title: 'My Queue',
              message: 'Your queue number will appear here.',
              action: FilledButton(
                onPressed: () => taps++,
                child: const Text('Refresh'),
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.people_outline), findsOneWidget);
      expect(find.text('My Queue'), findsOneWidget);
      expect(find.text('Your queue number will appear here.'), findsOneWidget);
      await tester.tap(find.text('Refresh'));
      expect(taps, 1);
    });

    testWidgets('omits the action when none is supplied', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: AppEmptyState(
              icon: Icons.description_outlined,
              title: 'Records',
              message: 'Your medical records will appear here.',
            ),
          ),
        ),
      );

      expect(find.byType(FilledButton), findsNothing);
      expect(find.text('Records'), findsOneWidget);
    });
  });

  group('AppLoadingView', () {
    testWidgets('shows progress indicator and message', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const AppLoadingView(
            key: Key('loading'),
            message: 'Loading your patient profile...',
          ),
        ),
      );

      expect(find.byKey(const Key('loading')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading your patient profile...'), findsOneWidget);
    });
  });

  group('AppErrorState', () {
    testWidgets('shows title, error notice, icon and actions', (
      WidgetTester tester,
    ) async {
      int retries = 0;
      int signOuts = 0;
      await tester.pumpWidget(
        _wrap(
          AppErrorState(
            title: "We couldn't load your profile",
            message: 'Check your internet connection and try again.',
            messageKey: const Key('errorMessage'),
            actions: <Widget>[
              FilledButton(
                onPressed: () => retries++,
                child: const Text('Try again'),
              ),
              OutlinedButton(
                onPressed: () => signOuts++,
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      );

      // Status icon plus the notice icon.
      expect(find.byIcon(Icons.error_outline), findsNWidgets(2));
      expect(find.text("We couldn't load your profile"), findsOneWidget);
      expect(find.byKey(const Key('errorMessage')), findsOneWidget);
      expect(find.byType(AppNotice), findsOneWidget);
      expect(
        find.text('Check your internet connection and try again.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Try again'));
      await tester.tap(find.text('Sign out'));
      expect(retries, 1);
      expect(signOuts, 1);
    });
  });

  group('AppSection states', () {
    testWidgets('shows compact section loading state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: AppSectionLoading(
              key: Key('sectionLoading'),
              message: 'Loading doctors...',
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('sectionLoading')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading doctors...'), findsOneWidget);
    });

    testWidgets('shows compact section empty state with optional action', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: AppSectionEmpty(
              key: const Key('sectionEmpty'),
              icon: Icons.event_available_outlined,
              title: 'No upcoming appointment',
              message: 'Your next visit will appear here.',
              action: FilledButton(
                onPressed: () => taps++,
                child: const Text('View all appointments'),
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('sectionEmpty')), findsOneWidget);
      expect(find.text('No upcoming appointment'), findsOneWidget);
      expect(find.text('Your next visit will appear here.'), findsOneWidget);
      await tester.tap(find.text('View all appointments'));
      expect(taps, 1);
    });

    testWidgets('shows compact section error state with optional action', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: AppSectionError(
              key: const Key('sectionError'),
              title: "We couldn't load doctors",
              message: 'Check your connection and try again.',
              action: FilledButton(
                onPressed: () => taps++,
                child: const Text('Try again'),
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('sectionError')), findsOneWidget);
      expect(find.text("We couldn't load doctors"), findsOneWidget);
      expect(find.byType(AppNotice), findsOneWidget);
      expect(find.text('Check your connection and try again.'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      expect(taps, 1);
    });
  });

  group('AppCard', () {
    testWidgets('renders child and handles taps only when interactive', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Column(
              children: <Widget>[
                const AppCard(child: Text('Static card')),
                AppCard(
                  onTap: () => taps++,
                  child: const Text('Tappable card'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Static card'), findsOneWidget);
      await tester.tap(find.text('Static card'));
      expect(taps, 0);

      await tester.tap(find.text('Tappable card'));
      expect(taps, 1);
    });
  });
}
