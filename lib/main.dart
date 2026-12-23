import 'package:dharampal_care/app/app.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final LocaleController localeController = await LocaleController.load();
  runApp(DharampalCareApp(localeController: localeController));
}
