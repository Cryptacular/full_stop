import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../logic/reminder_plan.dart';
import '../models/reminder_type.dart';

const String startNowActionId = 'start_now';
const String finishNowActionId = 'finish_now';
const String turnOffActionId = 'turn_off';

const String _channelId = 'reminders';
const String _channelName = 'Reminders';
const String _startCategoryId = 'reminders';
const String _finishedCategoryId = 'reminders_finished';

const Map<ReminderType, String> _bodies = {
  ReminderType.threeDaysBefore: 'Your period may start in 3 days.',
  ReminderType.dayOf: 'Your period may start today.',
  ReminderType.twoDaysLate: 'Your period may be 2 days late. Has it started?',
  ReminderType.sevenDaysLate:
      'Your period may be a week late. Open Full Stop to update it.',
  ReminderType.periodFinished:
      'Your period started 3 days ago. Has it finished?',
};

/// Actions for the reminders that ask whether a period has started.
final DarwinNotificationCategory _startCategory = DarwinNotificationCategory(
  _startCategoryId,
  actions: [
    DarwinNotificationAction.plain(
      startNowActionId,
      'Start now',
      options: {DarwinNotificationActionOption.foreground},
    ),
    DarwinNotificationAction.plain(turnOffActionId, 'Turn off reminders'),
  ],
);

/// Actions for the reminder that asks whether a period has finished.
final DarwinNotificationCategory _finishedCategory = DarwinNotificationCategory(
  _finishedCategoryId,
  actions: [
    DarwinNotificationAction.plain(
      finishNowActionId,
      'Period finished',
      options: {DarwinNotificationActionOption.foreground},
    ),
    DarwinNotificationAction.plain(turnOffActionId, 'Turn off reminders'),
  ],
);

const List<AndroidNotificationAction> _startActions = [
  AndroidNotificationAction(
    startNowActionId,
    'Start now',
    showsUserInterface: true,
  ),
  AndroidNotificationAction(turnOffActionId, 'Turn off reminders'),
];

const List<AndroidNotificationAction> _finishedActions = [
  AndroidNotificationAction(
    finishNowActionId,
    'Period finished',
    showsUserInterface: true,
  ),
  AndroidNotificationAction(turnOffActionId, 'Turn off reminders'),
];

/// Runs in a separate isolate when "Turn off reminders" is tapped without
/// opening the app. It may only use plugins and plain functions.
@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  if (response.actionId != turnOffActionId) return;
  final prefs = await SharedPreferences.getInstance();
  for (final type in ReminderType.values) {
    await prefs.setBool(type.prefKey, false);
  }
  await FlutterLocalNotificationsPlugin().cancelAll();
}

/// Wraps `flutter_local_notifications`. Owns the OS permission state.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// Kept up to date by [refreshPermission] and by the settings screen.
  final ValueNotifier<bool> permissionGranted = ValueNotifier<bool>(false);

  void Function(String actionId)? _onForegroundAction;

  Future<void> init({
    required void Function(String actionId) onForegroundAction,
  }) async {
    _onForegroundAction = onForegroundAction;
    await _initTimeZone();

    final settings = InitializationSettings(
      android: const AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        notificationCategories: [_startCategory, _finishedCategory],
      ),
    );

    try {
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _handleResponse,
        onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
      );
    } catch (error) {
      debugPrint('Could not initialise notifications: $error');
    }
  }

  Future<void> _initTimeZone() async {
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (error) {
      debugPrint('Could not read the device time zone: $error');
    }
  }

  void _handleResponse(NotificationResponse response) {
    final actionId = response.actionId;
    if (actionId == startNowActionId || actionId == finishNowActionId) {
      _onForegroundAction?.call(actionId!);
    }
  }

  Future<bool> isPermissionGranted() async {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await android?.areNotificationsEnabled() ?? false;
      case TargetPlatform.iOS:
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final options = await ios?.checkPermissions();
        return options?.isEnabled ?? false;
      default:
        return false;
    }
  }

  /// Reads the OS permission into [permissionGranted] and returns it.
  Future<bool> refreshPermission() async {
    final granted = await isPermissionGranted();
    permissionGranted.value = granted;
    return granted;
  }

  /// Triggers the OS permission dialog where the OS still allows one.
  Future<bool> requestPermission() async {
    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          await _plugin
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>()
              ?.requestNotificationsPermission();
        case TargetPlatform.iOS:
          await _plugin
              .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin>()
              ?.requestPermissions(alert: true, badge: true, sound: true);
        default:
          return false;
      }
    } catch (error) {
      debugPrint('Could not request notification permission: $error');
    }
    return refreshPermission();
  }

  Future<void> openSystemSettings() async {
    try {
      await AppSettings.openAppSettings(type: AppSettingsType.notification);
    } catch (error) {
      debugPrint('Could not open system settings: $error');
    }
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (error) {
      debugPrint('Could not cancel notifications: $error');
    }
  }

  Future<void> rescheduleAll(List<PlannedReminder> plan) async {
    await cancelAll();
    for (final reminder in plan) {
      try {
        await _plugin.zonedSchedule(
          id: reminder.type.index + 1,
          title: 'Full Stop',
          body: _bodies[reminder.type],
          scheduledDate: tz.TZDateTime(
            tz.local,
            reminder.when.year,
            reminder.when.month,
            reminder.when.day,
            reminder.when.hour,
          ),
          notificationDetails: _detailsFor(reminder.type),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: reminder.type.name,
        );
      } catch (error) {
        debugPrint('Could not schedule ${reminder.type.name}: $error');
      }
    }
  }

  NotificationDetails _detailsFor(ReminderType type) {
    final String? categoryId;
    final List<AndroidNotificationAction>? actions;
    switch (type) {
      case ReminderType.sevenDaysLate:
        categoryId = null;
        actions = null;
      case ReminderType.periodFinished:
        categoryId = _finishedCategoryId;
        actions = _finishedActions;
      default:
        categoryId = _startCategoryId;
        actions = _startActions;
    }

    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Period reminders',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        category: AndroidNotificationCategory.reminder,
        actions: actions,
      ),
      iOS: DarwinNotificationDetails(categoryIdentifier: categoryId),
    );
  }

  /// Returns the action id when the app was launched by "Start now" or
  /// "Period finished".
  Future<String?> launchActionIfAny() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details == null || !details.didNotificationLaunchApp) return null;
      final actionId = details.notificationResponse?.actionId;
      if (actionId == startNowActionId || actionId == finishNowActionId) {
        return actionId;
      }
      return null;
    } catch (error) {
      debugPrint('Could not read the launch notification: $error');
      return null;
    }
  }
}
