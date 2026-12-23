import 'package:dharampal_care/app/app.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void useViewport(WidgetTester tester, Size logicalSize) {
  tester.view.physicalSize = logicalSize * 3;
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<LocaleController> loadController() async {
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  return LocaleController.load(preferences: preferences);
}

/// Pumps the real app on a phone-sized viewport.
///
/// Set [hindi] to start with Hindi saved as the preferred language.
Future<LocaleController> pumpApp(
  WidgetTester tester, {
  bool hindi = false,
  Size size = const Size(390, 844),
}) async {
  useViewport(tester, size);
  if (hindi) {
    SharedPreferences.setMockInitialValues(<String, Object>{
      LocaleController.preferenceKey: 'hi',
    });
  }
  final LocaleController controller = await loadController();
  await tester.pumpWidget(DharampalCareApp(localeController: controller));
  await tester.pumpAndSettle();
  return controller;
}

Future<void> tapFinder(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> enterField(WidgetTester tester, Key key, String text) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(key), text);
  await tester.pumpAndSettle();
}

String fieldText(WidgetTester tester, Key key) {
  return editableFor(tester, key).controller.text;
}

EditableText editableFor(WidgetTester tester, Key key) {
  return tester.widget<EditableText>(
    find.descendant(of: find.byKey(key), matching: find.byType(EditableText)),
  );
}

void expectSnackBar(WidgetTester tester, String message) {
  expect(
    find.descendant(of: find.byType(SnackBar), matching: find.text(message)),
    findsOneWidget,
  );
}

void expectNoException(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

/// Lets the auto-dismiss timer of a SnackBar finish so it no longer covers
/// buttons near the bottom of a form.
Future<void> dismissSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}
