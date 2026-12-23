import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// The five primary patient destinations reachable from the bottom
/// navigation bar.
///
/// The order of the values is the order shown in the navigation bar.
enum AppDestination { home, queue, appointments, records, profile }

/// Navigation metadata for each [AppDestination].
///
/// Labels are read from [AppLocalizations] so the navigation bar and app bar
/// follow the selected language automatically.
extension AppDestinationNavigation on AppDestination {
  /// Outlined icon shown when the destination is not selected.
  IconData get icon => switch (this) {
    AppDestination.home => Icons.home_outlined,
    AppDestination.queue => Icons.people_outline,
    AppDestination.appointments => Icons.calendar_month_outlined,
    AppDestination.records => Icons.description_outlined,
    AppDestination.profile => Icons.person_outline,
  };

  /// Filled icon shown when the destination is selected.
  IconData get selectedIcon => switch (this) {
    AppDestination.home => Icons.home,
    AppDestination.queue => Icons.people,
    AppDestination.appointments => Icons.calendar_month,
    AppDestination.records => Icons.description,
    AppDestination.profile => Icons.person,
  };

  /// Short label shown under the icon in the bottom navigation bar.
  String navigationLabel(AppLocalizations l10n) => switch (this) {
    AppDestination.home => l10n.navHome,
    AppDestination.queue => l10n.navQueue,
    AppDestination.appointments => l10n.navAppointments,
    AppDestination.records => l10n.navRecords,
    AppDestination.profile => l10n.navProfile,
  };

  /// Title shown in the app bar while this destination is selected.
  String title(AppLocalizations l10n) => switch (this) {
    AppDestination.home => l10n.appTitle,
    AppDestination.queue => l10n.queueTitle,
    AppDestination.appointments => l10n.appointmentsTitle,
    AppDestination.records => l10n.recordsTitle,
    AppDestination.profile => l10n.profileTitle,
  };
}
