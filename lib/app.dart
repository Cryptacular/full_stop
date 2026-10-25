import 'dart:async';

import 'package:flutter/material.dart';

import 'logic/prediction.dart';
import 'logic/reminder_plan.dart';
import 'screens/confirm_date_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'services/calendar_service.dart';
import 'services/notification_service.dart';
import 'state/period_store.dart';
import 'state/settings_store.dart';
import 'theme.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class App extends StatefulWidget {
  const App({
    super.key,
    required this.periods,
    required this.settings,
    required this.notifications,
    required this.calendar,
  });

  final PeriodStore periods;
  final SettingsStore settings;
  final NotificationService notifications;
  final CalendarService calendar;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.periods.addListener(_refresh);
    widget.settings.addListener(_refresh);
    _boot();
  }

  @override
  void dispose() {
    widget.periods.removeListener(_refresh);
    widget.settings.removeListener(_refresh);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _boot() async {
    await widget.notifications.init(
      onForegroundAction: _onNotificationAction,
    );
    await _refresh();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final action = await widget.notifications.launchActionIfAny();
      if (action != null) _onNotificationAction(action);
    });
  }

  /// Reschedules reminders and refreshes the calendar after any change.
  Future<void> _refresh() async {
    await _refreshNotifications();
    unawaited(widget.calendar.sync(widget.periods.records));
  }

  Future<void> _refreshNotifications() async {
    final granted = await widget.notifications.refreshPermission();
    if (granted) {
      final plan = planReminders(
        prediction: predictNext(widget.periods.records),
        openPeriodStart:
            widget.periods.isOnPeriod ? widget.periods.last!.start : null,
        isEnabled: widget.settings.isEnabled,
        now: DateTime.now(),
      );
      await widget.notifications.rescheduleAll(plan);
    } else {
      await widget.notifications.cancelAll();
    }
  }

  void _onNotificationAction(String actionId) {
    final ConfirmMode mode;
    switch (actionId) {
      case startNowActionId:
        mode = ConfirmMode.start;
      case finishNowActionId:
        mode = ConfirmMode.end;
      default:
        return;
    }
    // "Start now" only makes sense when no period is open, "Period finished"
    // only when one is.
    final canOpen = mode == ConfirmMode.start
        ? !widget.periods.isOnPeriod
        : widget.periods.isOnPeriod;
    if (!canOpen) return;

    navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ConfirmDateScreen(store: widget.periods, mode: mode),
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _onResume();
    }
  }

  Future<void> _onResume() async {
    // The background isolate may have turned reminders off.
    await widget.settings.reload();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) => MaterialApp(
        title: 'Full Stop',
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        theme: buildTheme(widget.settings.palette),
        home: HomeScreen(
          periods: widget.periods,
          settingsScreenBuilder: (_) => SettingsScreen(
            periods: widget.periods,
            settings: widget.settings,
            notifications: widget.notifications,
            calendar: widget.calendar,
            onNotificationsChanged: _refreshNotifications,
          ),
        ),
      ),
    );
  }
}
