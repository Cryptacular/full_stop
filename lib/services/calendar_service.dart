import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../logic/calendar_events.dart';
import '../logic/date_utils.dart';
import '../models/period_record.dart';
import '../state/settings_store.dart';

/// The only code in the app that talks to the network.
///
/// It sends the calendar name, the event titles "Period" / "Period
/// (estimated)" and the event dates to Google Calendar, and nothing else.
class CalendarService {
  CalendarService({required this.settings, this.client});

  static const String _baseUrl = 'https://www.googleapis.com/calendar/v3';
  static const String _scope =
      'https://www.googleapis.com/auth/calendar.app.created';
  static const String _calendarSummary = 'Full Stop';

  final SettingsStore settings;
  /// Created on first use so tests that never connect create no HttpClient.
  http.Client? client;

  http.Client get _httpClient => client ??= http.Client();

  Future<void>? _initFuture;
  bool _syncing = false;
  bool _syncAgain = false;

  /// Signs in, creates the calendar and stores the connection.
  Future<void> connect() async {
    if (!googleConfigured) {
      throw StateError('not configured');
    }
    await _ensureInitialized();
    final account = await GoogleSignIn.instance.authenticate(
      scopeHint: const [_scope],
    );
    final authorization =
        await account.authorizationClient.authorizeScopes(const [_scope]);
    final calendarId = await _createCalendar(authorization.accessToken);
    await settings.setGcal(
      connected: true,
      calendarId: calendarId,
      email: account.email,
      lastSyncOk: true,
    );
  }

  /// Deletes the calendar, signs out and clears the connection.
  Future<void> disconnect() async {
    final calendarId = settings.gcalCalendarId;
    if (calendarId != null) {
      try {
        final token = await _freshToken();
        await _deleteCalendar(calendarId, token);
      } catch (error) {
        debugPrint('Could not delete the Full Stop calendar: $error');
      }
    }
    try {
      await GoogleSignIn.instance.signOut();
    } catch (error) {
      debugPrint('Could not sign out of Google: $error');
    }
    await settings.clearGcal();
  }

  /// Rewrites the Full Stop calendar. Does nothing when not connected and
  /// never throws.
  Future<void> sync(List<PeriodRecord> records) async {
    if (!settings.gcalConnected) return;
    if (_syncing) {
      _syncAgain = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _syncAgain = false;
        await _runSync(records);
      } while (_syncAgain);
    } finally {
      _syncing = false;
    }
  }

  Future<void> _runSync(List<PeriodRecord> records) async {
    try {
      final token = await _freshToken();
      var calendarId = settings.gcalCalendarId;
      if (calendarId == null || !await _calendarExists(calendarId, token)) {
        calendarId = await _createCalendar(token);
        await settings.setGcal(calendarId: calendarId);
      }

      await _deleteAllEvents(calendarId, token);
      for (final event in buildCalendarEvents(records, today())) {
        await _insertEvent(calendarId, token, event);
      }
      await settings.setGcal(lastSyncOk: true);
    } catch (error) {
      debugPrint('Calendar sync failed: $error');
      await settings.setGcal(lastSyncOk: false);
    }
  }

  Future<void> _ensureInitialized() {
    return _initFuture ??= GoogleSignIn.instance.initialize(
      clientId: googleIosClientId.isEmpty ? null : googleIosClientId,
      serverClientId:
          googleServerClientId.isEmpty ? null : googleServerClientId,
    );
  }

  /// A fresh access token for this operation. Tokens are never stored.
  Future<String> _freshToken() async {
    await _ensureInitialized();
    final authorization = await GoogleSignIn.instance.authorizationClient
        .authorizationForScopes(const [_scope]);
    if (authorization == null) {
      throw StateError('Google Calendar is not authorised');
    }
    return authorization.accessToken;
  }

  Map<String, String> _headers(String token) => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  Future<String> _createCalendar(String token) async {
    final response = await _httpClient.post(
      Uri.parse('$_baseUrl/calendars'),
      headers: _headers(token),
      body: jsonEncode({'summary': _calendarSummary}),
    );
    if (response.statusCode != 200) {
      throw StateError('Could not create the calendar (${response.statusCode})');
    }
    final body = jsonDecode(response.body);
    final id = body is Map<String, dynamic> ? body['id'] as String? : null;
    if (id == null) {
      throw StateError('The calendar response had no id');
    }
    return id;
  }

  Future<bool> _calendarExists(String calendarId, String token) async {
    final response = await _httpClient.get(
      Uri.parse('$_baseUrl/calendars/$calendarId'),
      headers: _headers(token),
    );
    if (response.statusCode == 404) return false;
    if (response.statusCode != 200) {
      throw StateError('Could not read the calendar (${response.statusCode})');
    }
    return true;
  }

  Future<void> _deleteAllEvents(String calendarId, String token) async {
    final eventIds = <String>[];
    String? pageToken;
    do {
      final response = await _httpClient.get(
        Uri.parse('$_baseUrl/calendars/$calendarId/events').replace(
          queryParameters: {
            'maxResults': '250',
            'pageToken': ?pageToken,
          },
        ),
        headers: _headers(token),
      );
      if (response.statusCode != 200) {
        throw StateError('Could not list events (${response.statusCode})');
      }
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) {
        final items = body['items'];
        if (items is List) {
          for (final item in items) {
            if (item is Map<String, dynamic>) {
              final id = item['id'] as String?;
              if (id != null) eventIds.add(id);
            }
          }
        }
        pageToken = body['nextPageToken'] as String?;
      } else {
        pageToken = null;
      }
    } while (pageToken != null);

    for (final eventId in eventIds) {
      final response = await _httpClient.delete(
        Uri.parse('$_baseUrl/calendars/$calendarId/events/$eventId'),
        headers: _headers(token),
      );
      if (response.statusCode != 204 &&
          response.statusCode != 200 &&
          response.statusCode != 404) {
        throw StateError('Could not delete an event (${response.statusCode})');
      }
    }
  }

  Future<void> _insertEvent(
    String calendarId,
    String token,
    CalendarEventSpec event,
  ) async {
    final response = await _httpClient.post(
      Uri.parse('$_baseUrl/calendars/$calendarId/events'),
      headers: _headers(token),
      body: jsonEncode({
        'summary': event.title,
        'start': {'date': toIso(event.firstDay)},
        // Calendar all-day ends are exclusive.
        'end': {'date': toIso(addDays(event.lastDay, 1))},
        'transparency': 'transparent',
      }),
    );
    if (response.statusCode != 200) {
      throw StateError('Could not add an event (${response.statusCode})');
    }
  }

  Future<void> _deleteCalendar(String calendarId, String token) async {
    final response = await _httpClient.delete(
      Uri.parse('$_baseUrl/calendars/$calendarId'),
      headers: _headers(token),
    );
    if (response.statusCode != 204 &&
        response.statusCode != 200 &&
        response.statusCode != 404) {
      throw StateError('Could not delete the calendar (${response.statusCode})');
    }
  }
}
