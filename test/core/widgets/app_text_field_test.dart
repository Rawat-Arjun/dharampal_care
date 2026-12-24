import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/core/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(24), child: child),
    ),
  );
}

void main() {
  group('AppTextField', () {
    testWidgets('shows label, hint and prefix icon and reports changes', (
      WidgetTester tester,
    ) async {
      String latest = '';
      await tester.pumpWidget(
        _wrap(
          AppTextField(
            label: 'Mobile number',
            hintText: 'Enter your mobile number',
            prefixIcon: const Icon(Icons.phone_outlined),
            keyboardType: TextInputType.phone,
            onChanged: (String value) => latest = value,
          ),
        ),
      );

      expect(find.text('Mobile number'), findsOne);
      expect(find.text('Enter your mobile number'), findsOne);
      expect(find.byIcon(Icons.phone_outlined), findsOne);

      await tester.enterText(find.byType(TextFormField), '9876543210');
      expect(latest, '9876543210');
    });

    testWidgets('shows errorText and styles the field as an error', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const AppTextField(label: 'Mobile number', errorText: 'Required'),
        ),
      );

      expect(find.text('Required'), findsOne);

      final InputDecorator decorator = tester.widget<InputDecorator>(
        find.byType(InputDecorator),
      );
      expect(decorator.decoration.errorText, 'Required');
      expect(
        find.descendant(
          of: find.byType(TextFormField),
          matching: find.text('Required'),
        ),
        findsOne,
      );
    });

    testWidgets('supports validation through a Form', (
      WidgetTester tester,
    ) async {
      final GlobalKey<FormState> formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        _wrap(
          Form(
            key: formKey,
            child: AppTextField(
              label: 'Full name',
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your full name';
                }
                return null;
              },
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Please enter your full name'), findsOne);

      await tester.enterText(find.byType(TextFormField), 'Anita Sharma');
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Please enter your full name'), findsNothing);
    });

    testWidgets('obscures password text and toggles visibility', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const AppTextField(
            label: 'Password',
            obscureText: true,
            prefixIcon: Icon(Icons.lock_outline),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'secret123');
      await tester.pump();

      EditableText editable = tester.widget<EditableText>(
        find.byType(EditableText),
      );
      expect(editable.obscureText, isTrue);
      expect(find.byTooltip('Show password'), findsOne);

      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();

      editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.obscureText, isFalse);
      expect(find.byTooltip('Hide password'), findsOne);

      await tester.tap(find.byTooltip('Hide password'));
      await tester.pump();

      editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.obscureText, isTrue);
    });

    testWidgets('uses custom visibility tooltips when provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const AppTextField(
            label: 'Password',
            obscureText: true,
            showPasswordTooltip: 'Show password localized',
            hidePasswordTooltip: 'Hide password localized',
          ),
        ),
      );

      expect(find.byTooltip('Show password localized'), findsOne);
      await tester.tap(find.byTooltip('Show password localized'));
      await tester.pump();
      expect(find.byTooltip('Hide password localized'), findsOne);
    });

    testWidgets('shows helper text below the field', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const AppTextField(
            label: 'Password',
            helperText: 'At least 8 characters',
          ),
        ),
      );

      expect(find.text('At least 8 characters'), findsOne);
    });

    testWidgets('does not add a visibility toggle for non-password fields', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const AppTextField(label: 'Full name', hintText: 'Your name')),
      );

      expect(find.byTooltip('Show password'), findsNothing);
      expect(find.byTooltip('Hide password'), findsNothing);
      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('shows a custom suffix icon and handles its tap', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(
          AppTextField(
            label: 'Search',
            suffixIcon: const Icon(Icons.clear),
            onSuffixIconPressed: () => taps++,
          ),
        ),
      );

      expect(find.byIcon(Icons.clear), findsOne);

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('disabled field ignores input', (WidgetTester tester) async {
      int changes = 0;
      await tester.pumpWidget(
        _wrap(
          AppTextField(
            label: 'Hospital ID',
            enabled: false,
            onChanged: (_) => changes++,
          ),
        ),
      );

      final TextFormField field = tester.widget<TextFormField>(
        find.byType(TextFormField),
      );
      expect(field.enabled, isFalse);

      await tester.enterText(find.byType(TextFormField), 'HC-001');
      expect(changes, 0);
    });
  });
}
