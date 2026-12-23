import 'package:dharampal_care/app/app.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DharampalCareApp shows the themed HomeScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DharampalCareApp());

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Dharampal Care'), findsWidgets);

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(app.theme?.colorScheme.primary, AppColors.primary);
    expect(app.theme?.scaffoldBackgroundColor, AppColors.background);
    expect(app.themeMode, ThemeMode.light);
    expect(app.darkTheme, isNull);
  });

  testWidgets('Continue button shows the coming soon message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DharampalCareApp());

    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('Patient services will be available soon.'),
      findsOneWidget,
    );
  });
}
