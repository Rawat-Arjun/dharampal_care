import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/navigation/app_destination.dart';
import 'package:dharampal_care/features/appointments/presentation/screens/appointments_screen.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/home/presentation/screens/home_screen.dart';
import 'package:dharampal_care/features/profile/presentation/screens/profile_screen.dart';
import 'package:dharampal_care/features/queue/presentation/screens/queue_screen.dart';
import 'package:dharampal_care/features/records/presentation/screens/records_screen.dart';
import 'package:flutter/material.dart';

/// Persistent navigation shell for the patient application.
///
/// Owns the bottom [NavigationBar], the app bar title for the active
/// destination and the [IndexedStack] that keeps every destination alive.
/// Screens only render their own content and do not know about navigation.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.localeController,
    required this.authController,
  });

  final LocaleController localeController;
  final AuthController authController;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const List<AppDestination> _destinations = AppDestination.values;

  int _selectedIndex = 0;

  /// Built once so switching tabs keeps the same screen instances (and their
  /// state) instead of rebuilding them from scratch.
  late final List<Widget> _screens = <Widget>[
    HomeScreen(localeController: widget.localeController),
    const QueueScreen(),
    const AppointmentsScreen(),
    const RecordsScreen(),
    ProfileScreen(authController: widget.authController),
  ];

  void _onDestinationSelected(int index) {
    if (index == _selectedIndex) {
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppDestination current = _destinations[_selectedIndex];

    return Scaffold(
      appBar: AppBar(title: Text(current.title(l10n))),
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: <NavigationDestination>[
          for (final AppDestination destination in _destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.navigationLabel(l10n),
            ),
        ],
      ),
    );
  }
}
