import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/domain/queue_service.dart';
import 'package:dharampal_care/features/queue/presentation/screens/queue_screen.dart';
import 'package:dharampal_care/features/queue/presentation/widgets/queue_entry_card.dart';
import 'package:dharampal_care/features/queue/presentation/widgets/queue_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/presentation/auth_test_helpers.dart';
import '../fakes.dart';

class _QueueTestApp extends StatelessWidget {
  const _QueueTestApp({
    required this.localeController,
    required this.queueRepository,
  });

  final LocaleController localeController;
  final QueueRepository queueRepository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localeController,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          theme: AppTheme.light,
          locale: localeController.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) {
              final AppLocalizations l10n = AppLocalizations.of(context);
              return Scaffold(
                appBar: AppBar(title: Text(l10n.queueTitle)),
                body: QueueScreen(queueRepository: queueRepository),
              );
            },
          ),
        );
      },
    );
  }
}

Future<LocaleController> _pumpQueue(
  WidgetTester tester, {
  required FakeQueueService service,
  bool hindi = false,
  Size size = const Size(390, 844),
}) async {
  useViewport(tester, size);
  SharedPreferences.setMockInitialValues(<String, Object>{
    if (hindi) LocaleController.preferenceKey: 'hi',
  });
  final LocaleController localeController = await loadController();
  await tester.pumpWidget(
    _QueueTestApp(
      localeController: localeController,
      queueRepository: QueueRepository(service: service),
    ),
  );
  return localeController;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Queue screen', () {
    testWidgets('shows loading then active token, position and wait', (
      WidgetTester tester,
    ) async {
      final QueueEntry entry = sampleQueueEntry(
        tokenNumber: 5,
        queueDate: '2026-12-27',
        priority: QueuePriority.emergency,
        status: QueueStatus.waiting,
      );
      final QueueStatusView view = sampleQueueStatusView(
        entry: entry,
        position: 3,
        estimatedWaitMinutes: 40,
        estimateNote: 'Backend estimate note for this visit.',
      );
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[entry],
        statusViews: <String, QueueStatusView>{entry.id: view},
      );
      final Completer<void> gate = Completer<void>();
      service.listGate = gate;

      await _pumpQueue(tester, service: service);
      await tester.pump();

      expect(find.byKey(const Key('queueLoadingView')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading your queue status...'), findsOneWidget);
      expect(find.byType(QueueEntryCard), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('queueLoadingView')), findsNothing);
      expect(find.byKey(const Key('queueListView')), findsOneWidget);
      expect(find.text('Your live queue'), findsOneWidget);
      expect(
        find.text('Track your token, position and estimated wait.'),
        findsOneWidget,
      );
      expect(find.byKey(Key('queueEntryCard_${entry.id}')), findsOneWidget);
      expect(find.byType(QueueEntryCard), findsOneWidget);
      expect(find.byType(QueueStatusBadge), findsOneWidget);
      expect(find.text('Token 5'), findsOneWidget);
      expect(find.text('Waiting'), findsOneWidget);
      expect(find.text('Queue date'), findsOneWidget);
      expect(find.text('27/12/2026'), findsOneWidget);
      expect(find.text('Priority'), findsOneWidget);
      expect(find.text('Emergency'), findsOneWidget);
      expect(find.text('Queue position'), findsOneWidget);
      expect(find.text('Position 3'), findsOneWidget);
      expect(find.text('Estimated waiting time'), findsOneWidget);
      expect(find.text('40 min'), findsOneWidget);
      expect(
        find.text('Backend estimate note for this visit.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('refreshQueueButton')), findsOneWidget);
      expect(service.listCallCount, 1);
      expect(service.statusCallCount, 1);
      expect(service.requestedStatusIds, <String>[entry.id]);
      expectNoException(tester);
    });

    testWidgets('shows an empty state when there is no active queue', (
      WidgetTester tester,
    ) async {
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[],
      );

      await _pumpQueue(tester, service: service);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('queueEmptyState')), findsOneWidget);
      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(find.text('No active queue'), findsOneWidget);
      expect(
        find.text(
          'You do not have an active queue token right now. When hospital '
          'staff add you to a queue, your token will appear here.',
        ),
        findsOneWidget,
      );
      expect(find.byType(QueueEntryCard), findsNothing);
      expect(find.byKey(const Key('refreshQueueButton')), findsOneWidget);

      await tapFinder(tester, find.byKey(const Key('refreshQueueButton')));
      expect(service.listCallCount, 2);
      expect(service.statusCallCount, 0);
      expectNoException(tester);
    });

    testWidgets('shows network error and retries the active queue request', (
      WidgetTester tester,
    ) async {
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[sampleQueueEntry()],
      )..listError = const QueueException(QueueErrorCode.network);

      await _pumpQueue(tester, service: service);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('queueErrorView')), findsOneWidget);
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text("We couldn't load your queue"), findsOneWidget);
      expect(
        find.text(
          "We couldn't reach the hospital service. Check your internet "
          'connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('retryQueueButton')), findsOneWidget);
      expect(service.listCallCount, 1);

      service.listError = null;
      await tapFinder(tester, find.byKey(const Key('retryQueueButton')));

      expect(find.byKey(const Key('queueErrorView')), findsNothing);
      expect(find.byKey(const Key('queueListView')), findsOneWidget);
      expect(find.text('Token 1'), findsOneWidget);
      expect(service.listCallCount, 2);
      expectNoException(tester);
    });

    testWidgets('uses list and status specific messages for 404 errors', (
      WidgetTester tester,
    ) async {
      final FakeQueueService listService = FakeQueueService()
        ..listError = const QueueException(QueueErrorCode.notFound);
      await _pumpQueue(tester, service: listService);
      await tester.pumpAndSettle();

      expect(
        find.text(
          "We couldn't find your patient profile. Please sign out and sign in "
          'again.',
        ),
        findsOneWidget,
      );

      final QueueEntry entry = sampleQueueEntry();
      final FakeQueueService statusService =
          FakeQueueService(queueEntries: <QueueEntry>[entry])
            ..statusErrorsById[entry.id] = const QueueException(
              QueueErrorCode.notFound,
            );
      await _pumpQueue(tester, service: statusService);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('queueErrorView')), findsOneWidget);
      expect(
        find.text(
          'This queue entry could not be found. Refresh to see your latest '
          'queue status.',
        ),
        findsOneWidget,
      );
      expectNoException(tester);
    });

    testWidgets('manual refresh updates token status and wait estimate', (
      WidgetTester tester,
    ) async {
      final QueueEntry waitingEntry = sampleQueueEntry(
        tokenNumber: 4,
        status: QueueStatus.waiting,
      );
      final QueueStatusView waitingView = sampleQueueStatusView(
        entry: waitingEntry,
        position: 2,
        estimatedWaitMinutes: 20,
      );
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[waitingEntry],
        statusViews: <String, QueueStatusView>{waitingEntry.id: waitingView},
      );

      await _pumpQueue(tester, service: service);
      await tester.pumpAndSettle();

      expect(find.text('Token 4'), findsOneWidget);
      expect(find.text('Waiting'), findsOneWidget);
      expect(find.text('Position 2'), findsOneWidget);
      expect(find.text('20 min'), findsOneWidget);

      final QueueEntry servingEntry = sampleQueueEntry(
        tokenNumber: 4,
        status: QueueStatus.serving,
      );
      service
        ..queueEntries = <QueueEntry>[servingEntry]
        ..setStatus(
          sampleQueueStatusView(
            entry: servingEntry,
            position: 1,
            estimatedWaitMinutes: 0,
          ),
        );

      await tapFinder(tester, find.byKey(const Key('refreshQueueButton')));

      expect(find.text('Now serving'), findsOneWidget);
      expect(find.text('Position 1'), findsOneWidget);
      expect(find.text('0 min'), findsOneWidget);
      expect(service.listCallCount, 2);
      expect(service.statusCallCount, 2);
      expectNoException(tester);
    });

    testWidgets('shows a completed queue entry returned by a status refresh', (
      WidgetTester tester,
    ) async {
      final QueueEntry active = sampleQueueEntry(tokenNumber: 6);
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[active],
      );
      await _pumpQueue(tester, service: service);
      await tester.pumpAndSettle();

      final QueueEntry completed = sampleQueueEntry(
        tokenNumber: 6,
        status: QueueStatus.completed,
      );
      service
        ..queueEntries = <QueueEntry>[]
        ..setStatus(
          sampleQueueStatusView(
            entry: completed,
            position: null,
            estimatedWaitMinutes: 0,
          ),
        );

      await tapFinder(tester, find.byKey(const Key('refreshQueueButton')));

      expect(find.byKey(const Key('queueListView')), findsOneWidget);
      expect(find.text('Recent queue status'), findsOneWidget);
      expect(find.text('Token 6'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(
        find.text('Your visit for this token is complete.'),
        findsOneWidget,
      );
      expect(find.text('Queue position'), findsNothing);
      expect(find.text('Estimated waiting time'), findsNothing);
      expect(find.text('No active queue'), findsNothing);
      expectNoException(tester);
    });

    testWidgets('shows skipped and cancelled terminal states accurately', (
      WidgetTester tester,
    ) async {
      for (final (QueueStatus status, String label, String message)
          in <(QueueStatus, String, String)>[
            (
              QueueStatus.skipped,
              'Skipped',
              'This token was skipped in the queue.',
            ),
            (
              QueueStatus.cancelled,
              'Cancelled',
              'This queue token was cancelled.',
            ),
          ]) {
        final QueueEntry entry = sampleQueueEntry(
          id: '64b7f0c2a1b2c3d4e5f60721',
          tokenNumber: 8,
          status: status,
        );
        final FakeQueueService service = FakeQueueService(
          queueEntries: <QueueEntry>[entry],
          statusViews: <String, QueueStatusView>{
            entry.id: sampleQueueStatusView(
              entry: entry,
              position: null,
              estimatedWaitMinutes: 0,
            ),
          },
        );

        await _pumpQueue(tester, service: service);
        await tester.pumpAndSettle();

        expect(find.text(label), findsOneWidget);
        expect(find.text(message), findsOneWidget);
        expect(find.text('Queue position'), findsNothing);
        expect(find.text('Estimated waiting time'), findsNothing);
        expectNoException(tester);
      }
    });

    testWidgets('shows null active position from the backend as unavailable', (
      WidgetTester tester,
    ) async {
      final QueueEntry entry = sampleQueueEntry(tokenNumber: 2);
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[entry],
        statusViews: <String, QueueStatusView>{
          entry.id: sampleQueueStatusView(
            entry: entry,
            position: null,
            estimatedWaitMinutes: 0,
          ),
        },
      );

      await _pumpQueue(tester, service: service);
      await tester.pumpAndSettle();

      expect(find.text('Position not available right now.'), findsOneWidget);
      expect(find.text('Queue position'), findsOneWidget);
      expectNoException(tester);
    });

    testWidgets('renders Hindi queue card on a narrow phone', (
      WidgetTester tester,
    ) async {
      final QueueEntry entry = sampleQueueEntry(
        tokenNumber: 5,
        queueDate: '2026-12-27',
        priority: QueuePriority.normal,
        status: QueueStatus.waiting,
      );
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[entry],
        statusViews: <String, QueueStatusView>{
          entry.id: sampleQueueStatusView(
            entry: entry,
            position: 3,
            estimatedWaitMinutes: 40,
            estimateNote: 'अनुमानित समय केवल एक अनुमान है।',
          ),
        },
      );

      await _pumpQueue(
        tester,
        service: service,
        hindi: true,
        size: const Size(320, 640),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'मेरी कतार'), findsOneWidget);
      expect(find.text('आपकी लाइव कतार'), findsOneWidget);
      expect(find.text('टोकन 5'), findsOneWidget);
      expect(find.text('प्रतीक्षा में'), findsOneWidget);
      expect(find.text('कतार की तारीख'), findsOneWidget);
      expect(find.text('27/12/2026'), findsOneWidget);
      expect(find.text('प्राथमिकता'), findsOneWidget);
      expect(find.text('सामान्य'), findsOneWidget);
      expect(find.text('कतार में स्थान'), findsOneWidget);
      expect(find.text('स्थान 3'), findsOneWidget);
      expect(find.text('अनुमानित प्रतीक्षा समय'), findsOneWidget);
      expect(find.text('40 मिनट'), findsOneWidget);
      expect(find.text('अनुमानित समय केवल एक अनुमान है।'), findsOneWidget);
      await tester.dragUntilVisible(
        find.byKey(const Key('refreshQueueButton')),
        find.byType(ListView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      expect(find.text('कतार रीफ़्रेश करें'), findsOneWidget);
      expectNoException(tester);
    });
  });
}
