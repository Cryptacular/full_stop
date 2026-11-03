// dart format width=80
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering

// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AppGenerator
// **************************************************************************

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:widgetbook/widgetbook.dart' as _widgetbook;

import 'catalog/history_use_cases.dart'
    as _asset_full_stop_widgetbook_catalog_history_use_cases;
import 'catalog/home_use_cases.dart'
    as _asset_full_stop_widgetbook_catalog_home_use_cases;
import 'catalog/settings_use_cases.dart'
    as _asset_full_stop_widgetbook_catalog_settings_use_cases;

final directories = <_widgetbook.WidgetbookNode>[
  _widgetbook.WidgetbookFolder(
    name: 'screens',
    children: [
      _widgetbook.WidgetbookComponent(
        name: 'HistoryScreen',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Empty: no periods logged',
            builder: _asset_full_stop_widgetbook_catalog_history_use_cases
                .historyEmpty,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Long list: eight periods',
            builder: _asset_full_stop_widgetbook_catalog_history_use_cases
                .historyLongList,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'One finished period',
            builder: _asset_full_stop_widgetbook_catalog_history_use_cases
                .historyOnePeriod,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Open period: ongoing',
            builder: _asset_full_stop_widgetbook_catalog_history_use_cases
                .historyOngoing,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Open period: past its estimated finish',
            builder: _asset_full_stop_widgetbook_catalog_history_use_cases
                .historyOverdueOpenPeriod,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Several finished periods, newest first',
            builder: _asset_full_stop_widgetbook_catalog_history_use_cases
                .historySeveralPeriods,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'HomeScreen',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Empty: no periods logged',
            builder:
                _asset_full_stop_widgetbook_catalog_home_use_cases.homeEmpty,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Finished: next period expected today',
            builder: _asset_full_stop_widgetbook_catalog_home_use_cases
                .homeNextPeriodToday,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Finished: next period in 18 days',
            builder: _asset_full_stop_widgetbook_catalog_home_use_cases
                .homeNextPeriodIn18Days,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Finished: next period overdue',
            builder: _asset_full_stop_widgetbook_catalog_home_use_cases
                .homeNextPeriodOverdue,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Finished: too old to predict',
            builder: _asset_full_stop_widgetbook_catalog_home_use_cases
                .homeTooOldToPredict,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'On period: day 1',
            builder:
                _asset_full_stop_widgetbook_catalog_home_use_cases.homeDay1,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'On period: day 4 of a 28-day cycle',
            builder:
                _asset_full_stop_widgetbook_catalog_home_use_cases.homeDay4,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'On period: estimated finish today',
            builder: _asset_full_stop_widgetbook_catalog_home_use_cases
                .homeEstimatedFinishToday,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'On period: past the estimated finish',
            builder: _asset_full_stop_widgetbook_catalog_home_use_cases
                .homePastEstimatedFinish,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'SettingsScreen',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Google Calendar: connected',
            builder: _asset_full_stop_widgetbook_catalog_settings_use_cases
                .settingsCalendarConnected,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Google Calendar: connected without an email',
            builder: _asset_full_stop_widgetbook_catalog_settings_use_cases
                .settingsCalendarConnectedNoEmail,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Google Calendar: not connected',
            builder: _asset_full_stop_widgetbook_catalog_settings_use_cases
                .settingsCalendarNotConnected,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Google Calendar: sync failed',
            builder: _asset_full_stop_widgetbook_catalog_settings_use_cases
                .settingsCalendarSyncFailed,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Notifications allowed',
            builder: _asset_full_stop_widgetbook_catalog_settings_use_cases
                .settingsNotificationsAllowed,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Notifications allowed, reminders off',
            builder: _asset_full_stop_widgetbook_catalog_settings_use_cases
                .settingsRemindersOff,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Notifications off',
            builder: _asset_full_stop_widgetbook_catalog_settings_use_cases
                .settingsNotificationsOff,
          ),
          _widgetbook.WidgetbookUseCase(
            name: 'Palette: Purple selected',
            builder: _asset_full_stop_widgetbook_catalog_settings_use_cases
                .settingsPurplePalette,
          ),
        ],
      ),
    ],
  ),
];
