// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../config.dart';
import '../models/palette.dart';
import '../models/reminder_group.dart';
import '../services/calendar_service.dart';
import '../services/notification_service.dart';
import '../state/period_store.dart';
import '../state/settings_store.dart';
import '../theme.dart';
import '../widgets/big_button.dart';
import '../widgets/palette_option.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.periods,
    required this.settings,
    required this.notifications,
    required this.calendar,
    required this.onNotificationsChanged,
  });

  final PeriodStore periods;
  final SettingsStore settings;
  final NotificationService notifications;
  final CalendarService calendar;

  /// Asks the app coordinator to reschedule after a permission change.
  final Future<void> Function() onNotificationsChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _connecting = false;
  bool _disconnecting = false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _allowNotifications() async {
    await widget.notifications.requestPermission();
    await widget.onNotificationsChanged();
    if (!widget.notifications.permissionGranted.value) {
      await widget.notifications.openSystemSettings();
    }
  }

  Future<void> _connectCalendar() async {
    if (!googleConfigured) {
      _showMessage('Google sign-in is not set up yet');
      return;
    }
    setState(() => _connecting = true);
    try {
      await widget.calendar.connect();
    } on StateError {
      _showMessage('Google sign-in is not set up yet');
    } catch (error) {
      debugPrint('Could not connect to Google Calendar: $error');
      _showMessage('Could not connect to Google Calendar. Try again.');
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  Future<void> _disconnectCalendar() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Disconnect Google Calendar?'),
        content: const Text(
          'This removes the Full Stop calendar from your Google account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _disconnecting = true);
    try {
      await widget.calendar.disconnect();
    } catch (error) {
      debugPrint('Could not disconnect Google Calendar: $error');
      if (mounted) _showMessage('Could not disconnect. Try again.');
    } finally {
      if (mounted) setState(() => _disconnecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(kScreenPadding),
          children: [
            Text('Notifications', style: textTheme.headlineMedium),
            const SizedBox(height: kSpaceWithinGroup),
            ValueListenableBuilder<bool>(
              valueListenable: widget.notifications.permissionGranted,
              builder: (context, allowed, _) {
                return ListenableBuilder(
                  listenable: widget.settings,
                  builder: (context, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        allowed
                            ? 'Notifications are allowed'
                            : 'Notifications are off',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: kSpaceWithinGroup),
                      if (allowed)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: widget.notifications.openSystemSettings,
                            child: const Text('Manage in system settings'),
                          ),
                        )
                      else
                        BigButton(
                          label: 'Allow notifications',
                          secondary: true,
                          onPressed: _allowNotifications,
                        ),
                      const SizedBox(height: kSpaceWithinGroup),
                      for (final group in ReminderGroup.values)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(group.label, style: textTheme.bodyLarge),
                          value: widget.settings.isGroupEnabled(group),
                          onChanged: allowed
                              ? (value) =>
                                  widget.settings.setGroupEnabled(
                                    group,
                                    value,
                                  )
                              : null,
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: kSpaceBetweenGroups),
            Text('Colour palette', style: textTheme.headlineMedium),
            const SizedBox(height: kSpaceWithinGroup),
            ListenableBuilder(
              listenable: widget.settings,
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final palette in palettes)
                    PaletteOption(
                      palette: palette,
                      selected: palette.id == widget.settings.paletteId,
                      onTap: () => widget.settings.setPalette(palette.id),
                    ),
                ],
              ),
            ),
            const SizedBox(height: kSpaceBetweenGroups),
            Text('Google Calendar', style: textTheme.headlineMedium),
            const SizedBox(height: kSpaceWithinGroup),
            ListenableBuilder(
              listenable: widget.settings,
              builder: (context, _) => _googleSection(textTheme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _googleSection(TextTheme textTheme) {
    if (!widget.settings.gcalConnected) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Add your periods to a calendar called Full Stop',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: kSpaceWithinGroup),
          BigButton(
            label: _connecting ? 'Connecting…' : 'Connect Google Calendar',
            secondary: true,
            onPressed: _connecting ? null : _connectCalendar,
          ),
        ],
      );
    }

    final email = widget.settings.gcalEmail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          email == null ? 'Connected' : 'Connected as $email',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Text(
          widget.settings.gcalLastSyncOk
              ? 'Synced'
              : 'Sync failed. Will retry on next change',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: kSpaceWithinGroup),
        BigButton(
          label: _disconnecting ? 'Disconnecting…' : 'Disconnect',
          secondary: true,
          onPressed: _disconnecting ? null : _disconnectCalendar,
        ),
      ],
    );
  }
}
