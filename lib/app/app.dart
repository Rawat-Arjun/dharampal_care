import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';

/// Root widget of the Dharampal Care application.
///
/// Owns application-level configuration such as the title, theme and the
/// initial screen, keeping it separate from feature-specific UI.
class DharampalCareApp extends StatelessWidget {
  const DharampalCareApp({super.key});

  static const String _appTitle = 'Dharampal Care';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: _appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      home: const HomeScreen(),
    );
  }
}
