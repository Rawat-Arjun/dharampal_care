import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/navigation/app_destination.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/presentation/screens/appointments_screen.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/home/presentation/screens/home_screen.dart';
import 'package:dharampal_care/features/profile/presentation/screens/profile_screen.dart';
import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:dharampal_care/features/queue/presentation/screens/queue_screen.dart';
import 'package:dharampal_care/features/records/presentation/screens/records_screen.dart';
import 'package:flutter/material.dart';

/// Persistent navigation shell for the patient application.
///
/// Owns the bottom [NavigationBar], the app bar title for the active
/// destination and the [IndexedStack] that keeps visited destinations alive.
/// Destinations are created lazily on first visit so inactive tabs do not
/// build screens or start work before the patient opens them, then stay
/// mounted with the same widget instances so switching tabs does not rebuild
/// or reset their state. Screens only render their own content and do not know
/// about navigation.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.localeController,
    required this.authController,
    this.doctorRepository,
    this.appointmentRepository,
    this.queueRepository,
  });

  final LocaleController localeController;
  final AuthController authController;
  final DoctorRepository? doctorRepository;
  final AppointmentRepository? appointmentRepository;
  final QueueRepository? queueRepository;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const List<AppDestination> _destinations = AppDestination.values;

  int _selectedIndex = 0;

  /// Cached destination widgets keyed by [AppDestination] index. A null entry
  /// means the destination has not been opened yet and is not built.
  late final List<Widget?> _screens = List<Widget?>.filled(
    _destinations.length,
    null,
  );

  @override
  void initState() {
    super.initState();
    _screens[AppDestination.home.index] = _createScreen(AppDestination.home);
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.localeController != widget.localeController ||
            oldWidget.authController != widget.authController ||
            oldWidget.doctorRepository != widget.doctorRepository ||
            oldWidget.appointmentRepository != widget.appointmentRepository) &&
        _screens[AppDestination.home.index] != null) {
      _screens[AppDestination.home.index] = _createScreen(AppDestination.home);
    }
    if ((oldWidget.doctorRepository != widget.doctorRepository ||
            oldWidget.appointmentRepository != widget.appointmentRepository) &&
        _screens[AppDestination.appointments.index] != null) {
      _screens[AppDestination.appointments.index] = _createScreen(
        AppDestination.appointments,
      );
    }
    if (oldWidget.queueRepository != widget.queueRepository &&
        _screens[AppDestination.queue.index] != null) {
      _screens[AppDestination.queue.index] = _createScreen(
        AppDestination.queue,
      );
    }
    if (oldWidget.authController != widget.authController &&
        _screens[AppDestination.profile.index] != null) {
      _screens[AppDestination.profile.index] = _createScreen(
        AppDestination.profile,
      );
    }
  }

  Widget _createScreen(AppDestination destination) {
    return switch (destination) {
      AppDestination.home => HomeScreen(
        localeController: widget.localeController,
        authController: widget.authController,
        onOpenAppointments: () =>
            _onDestinationSelected(AppDestination.appointments.index),
        onOpenQueue: () => _onDestinationSelected(AppDestination.queue.index),
        doctorRepository: widget.doctorRepository,
        appointmentRepository: widget.appointmentRepository,
      ),
      AppDestination.queue => QueueScreen(
        queueRepository: widget.queueRepository,
      ),
      AppDestination.appointments => AppointmentsScreen(
        appointmentRepository: widget.appointmentRepository,
        doctorRepository: widget.doctorRepository,
      ),
      AppDestination.records => const RecordsScreen(),
      AppDestination.profile => ProfileScreen(
        authController: widget.authController,
      ),
    };
  }

  void _onDestinationSelected(int index) {
    if (index == _selectedIndex) {
      return;
    }
    setState(() {
      _screens[index] ??= _createScreen(_destinations[index]);
      _selectedIndex = index;
    });
  }

  void _handleSystemBack() {
    if (_selectedIndex == AppDestination.home.index) {
      return;
    }
    _onDestinationSelected(AppDestination.home.index);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppDestination current = _destinations[_selectedIndex];

    return PopScope(
      canPop: _selectedIndex == AppDestination.home.index,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          _handleSystemBack();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(current.title(l10n))),
        body: IndexedStack(
          index: _selectedIndex,
          children: <Widget>[
            for (int index = 0; index < _destinations.length; index++)
              _screens[index] ?? const SizedBox.shrink(),
          ],
        ),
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
      ),
    );
  }
}
