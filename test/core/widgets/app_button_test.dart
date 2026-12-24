import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('AppButton', () {
    testWidgets('primary variant renders a filled button and handles taps', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(AppButton(label: 'Book appointment', onPressed: () => taps++)),
      );

      expect(find.widgetWithText(FilledButton, 'Book appointment'), findsOne);
      expect(find.byType(OutlinedButton), findsNothing);

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('secondary variant renders an outlined button', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(
          AppButton(
            label: 'Cancel',
            variant: AppButtonVariant.secondary,
            onPressed: () => taps++,
          ),
        ),
      );

      expect(find.widgetWithText(OutlinedButton, 'Cancel'), findsOne);
      expect(find.byType(FilledButton), findsNothing);

      await tester.tap(find.byType(OutlinedButton));
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('is disabled when onPressed is null', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_wrap(const AppButton(label: 'Continue')));

      final FilledButton button = tester.widget<FilledButton>(
        find.byType(FilledButton),
      );
      expect(button.onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('loading state shows a spinner and ignores taps', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(
          AppButton(
            label: 'Sign in',
            isLoading: true,
            onPressed: () => taps++,
            expand: true,
          ),
        ),
      );

      expect(find.text('Sign in'), findsOne);
      expect(find.byType(CircularProgressIndicator), findsOne);

      final FilledButton button = tester.widget<FilledButton>(
        find.byType(FilledButton),
      );
      expect(button.onPressed, isNull);

      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('secondary loading state stays an outlined button', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const AppButton(
            label: 'Checking',
            variant: AppButtonVariant.secondary,
            isLoading: true,
          ),
        ),
      );

      expect(find.byType(OutlinedButton), findsOne);
      expect(find.byType(CircularProgressIndicator), findsOne);
      final OutlinedButton button = tester.widget<OutlinedButton>(
        find.byType(OutlinedButton),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('expand fills the available width with an accessible height', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 320,
            child: AppButton(label: 'Continue', onPressed: () {}, expand: true),
          ),
        ),
      );

      final Size size = tester.getSize(find.byType(FilledButton));
      expect(size.width, 320);
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('long labels wrap instead of overflowing on narrow widths', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 200,
            child: AppButton(
              label: 'Send reset link',
              onPressed: () {},
              expand: true,
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Send reset link'), findsOne);
      expect(
        tester.getSize(find.byType(FilledButton)).height,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('default button height meets the 48dp touch target', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(AppButton(label: 'Continue', onPressed: () {})),
      );

      final Size size = tester.getSize(find.byType(FilledButton));
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });
}
