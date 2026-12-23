import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/features/auth/presentation/screens/welcome_screen.dart';
import 'package:flutter/material.dart';

/// Root widget of the Dharampal Care application.
///
/// Owns application-level configuration such as the title, theme, locale and
/// the initial screen, keeping it separate from feature-specific UI. The app
/// rebuilds whenever [localeController] changes language. It starts on the
/// onboarding welcome screen; the main patient shell is reached only after
/// real authentication is connected in a later milestone.
class DharampalCareApp extends StatelessWidget {
  const DharampalCareApp({super.key, required this.localeController});

  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localeController,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          onGenerateTitle: (BuildContext context) =>
              AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          themeMode: ThemeMode.light,
          locale: localeController.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WelcomeScreen(localeController: localeController),
        );
      },
    );
  }
}
