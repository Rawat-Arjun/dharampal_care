import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/features/queue/application/queue_controller.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/domain/queue_service.dart';
import 'package:dharampal_care/features/queue/presentation/queue_display.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('queue display helpers', () {
    late AppLocalizations en;
    late AppLocalizations hi;

    setUpAll(() async {
      en = await AppLocalizations.delegate.load(const Locale('en'));
      hi = await AppLocalizations.delegate.load(const Locale('hi'));
    });

    test('formats backend queue dates without timezone shifts', () {
      expect(formatQueueDate('2026-12-27'), '27/12/2026');
      expect(formatQueueDate('2027-01-05'), '05/01/2027');
      expect(formatQueueDate('not-a-date'), 'not-a-date');
    });

    test('maps every queue status and priority to localized labels', () {
      expect(queueStatusLabel(QueueStatus.waiting, en), 'Waiting');
      expect(queueStatusLabel(QueueStatus.called, en), 'Called');
      expect(queueStatusLabel(QueueStatus.serving, en), 'Now serving');
      expect(queueStatusLabel(QueueStatus.completed, en), 'Completed');
      expect(queueStatusLabel(QueueStatus.skipped, en), 'Skipped');
      expect(queueStatusLabel(QueueStatus.cancelled, en), 'Cancelled');
      expect(queueStatusLabel(QueueStatus.waiting, hi), 'प्रतीक्षा में');

      expect(queuePriorityLabel(QueuePriority.normal, en), 'Normal');
      expect(queuePriorityLabel(QueuePriority.emergency, en), 'Emergency');
      expect(queuePriorityLabel(QueuePriority.emergency, hi), 'आपातकाल');
    });

    test('provides terminal messages only for terminal statuses', () {
      expect(queueTerminalMessage(QueueStatus.waiting, en), isNull);
      expect(queueTerminalMessage(QueueStatus.called, en), isNull);
      expect(queueTerminalMessage(QueueStatus.serving, en), isNull);
      expect(
        queueTerminalMessage(QueueStatus.completed, en),
        'Your visit for this token is complete.',
      );
      expect(
        queueTerminalMessage(QueueStatus.skipped, en),
        'This token was skipped in the queue.',
      );
      expect(
        queueTerminalMessage(QueueStatus.cancelled, en),
        'This queue token was cancelled.',
      );
      expect(
        queueTerminalMessage(QueueStatus.cancelled, hi),
        'यह कतार टोकन रद्द कर दिया गया।',
      );
    });

    test('maps queue errors using failure stage for notFound', () {
      expect(
        queueErrorMessage(
          QueueErrorCode.notFound,
          en,
          stage: QueueErrorStage.activeList,
        ),
        "We couldn't find your patient profile. Please sign out and sign in "
        'again.',
      );
      expect(
        queueErrorMessage(
          QueueErrorCode.notFound,
          en,
          stage: QueueErrorStage.status,
        ),
        'This queue entry could not be found. Refresh to see your latest '
        'queue status.',
      );
      expect(
        queueErrorMessage(QueueErrorCode.network, en),
        "We couldn't reach the hospital service. Check your internet "
        'connection and try again.',
      );
      expect(
        queueErrorMessage(QueueErrorCode.unauthorized, en),
        'Please log in again to continue.',
      );
      expect(
        queueErrorMessage(QueueErrorCode.forbidden, en),
        'You do not have access to this queue entry.',
      );
      expect(queueErrorMessage(null, en), en.queueErrorUnknown);
    });
  });
}
