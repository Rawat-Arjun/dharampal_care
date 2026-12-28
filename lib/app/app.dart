import 'dart:async';

import 'package:dharampal_care/app/auth/auth_gate.dart';
import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/core/network/api_client.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:flutter/material.dart';

/// Root widget of the Dharampal Care application.
///
/// Owns application-level configuration such as the title, theme, locale and
/// the global navigator. The [AuthGate] chooses between onboarding, loading,
/// profile error and the authenticated patient shell. Whenever authentication
/// starts or the session ends, any pushed auth/linking routes are dismissed so
/// the root gate is always the visible screen and duplicate navigation events
/// cannot stack routes.
class DharampalCareApp extends StatefulWidget {
  const DharampalCareApp({
    super.key,
    required this.localeController,
    required this.authController,
    this.apiClient,
  });

  final LocaleController localeController;
  final AuthController authController;

  /// Shared authenticated API client reserved for upcoming feature milestones.
  final ApiClient? apiClient;

  @override
  State<DharampalCareApp> createState() => _DharampalCareAppState();
}

class _DharampalCareAppState extends State<DharampalCareApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late AuthStatus _lastStatus;

  @override
  void initState() {
    super.initState();
    _lastStatus = widget.authController.status;
    widget.authController.addListener(_onAuthStateChanged);
    unawaited(widget.authController.initialize());
  }

  @override
  void didUpdateWidget(covariant DharampalCareApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.authController != widget.authController) {
      oldWidget.authController.removeListener(_onAuthStateChanged);
      _lastStatus = widget.authController.status;
      widget.authController.addListener(_onAuthStateChanged);
      unawaited(widget.authController.initialize());
    }
  }

  @override
  void dispose() {
    widget.authController.removeListener(_onAuthStateChanged);
    super.dispose();
  }

  void _onAuthStateChanged() {
    final AuthStatus status = widget.authController.status;
    final AuthStatus previous = _lastStatus;
    _lastStatus = status;
    if (status == previous) {
      return;
    }

    final bool authFlowFinished =
        (previous == AuthStatus.initializing ||
            previous == AuthStatus.unauthenticated) &&
        (status == AuthStatus.loadingProfile ||
            status == AuthStatus.profileCreationRequired ||
            status == AuthStatus.profileError ||
            status == AuthStatus.authenticated);

    final bool sessionEnded =
        (previous == AuthStatus.loadingProfile ||
            previous == AuthStatus.profileCreationRequired ||
            previous == AuthStatus.authenticated ||
            previous == AuthStatus.profileError) &&
        status == AuthStatus.unauthenticated;

    if (!authFlowFinished && !sessionEnded) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _navigatorKey.currentState?.popUntil(
        (Route<dynamic> route) => route.isFirst,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.localeController,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          onGenerateTitle: (BuildContext context) =>
              AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          themeMode: ThemeMode.light,
          locale: widget.localeController.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AuthGate(
            localeController: widget.localeController,
            authController: widget.authController,
          ),
        );
      },
    );
  }
}
