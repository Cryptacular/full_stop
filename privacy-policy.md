# Full Stop — Privacy Policy

**Effective date:** 22 December 2026
**Last updated:** 22 December 2026

## Overview

Full Stop is a period tracker app for Android and iOS. This policy explains what
the app does with your information. In short: Full Stop stores your period records on your device. Depending on
your device backup settings, your operating system may include app data in a
device backup. If you connect Google Calendar, Full Stop sends period dates and
event titles to your Google account to create and update your calendar. There
are no Full Stop accounts, analytics, advertising, or crash reporting.

## Who we are

Full Stop is provided by [Cryptacular](https://github.com/Cryptacular).
Questions about this policy or your data can be sent to [fullstop@thecrypt.co.nz](mailto:fullstop@thecrypt.co.nz).

## Information stored on your device

The app stores the following locally on your device:

- the period records you enter (start date, and end date when you enter one);
- your reminder switches (which reminder groups are on or off);
- the colour palette you pick;
- if you connect Google Calendar: the connection status, the ID of the Full Stop
  calendar, the Google account email address shown as "Connected as ...", and
  whether the last sync succeeded.

Full Stop has no developer-operated server. The app does not send these locally
stored records or settings to the developer. Operating-system backups may copy
app data as described under "Device backups". Google Calendar and Google
Sign-In transfers are described below.

## Notifications and reminders

Full Stop can show optional local reminders on your device at 09:00 local time
on dates around your estimated next period (three days before, the day of, and
two and five days after). Reminders are scheduled and delivered on your device.
Notification content does not leave your device. You can turn reminders off and
turn off notification permission at any time; the app then works without them.

## Optional Google Calendar connection

Connecting Google Calendar is optional and off by default. If you tap "Connect
Google Calendar" and approve the Google sign-in prompt:

- **Sign-in:** Google Sign-In asks you to authenticate with your Google account
  and asks for permission to use the scope
  `https://www.googleapis.com/auth/calendar.app.created`. This scope lets Full
  Stop create and manage only the calendars that Full Stop itself creates. Full
  Stop uses Google's Sign-In service to authenticate and authorize the
  connection; Google processes the account and authorization information needed
  for sign-in. The app receives your Google account email address and an OAuth
  access token. Full Stop does not save the access token; it asks Google
  Sign-In for an access token when it needs to sync. The email address is
  stored locally to show which account is connected.
- **What is sent to Google:** Google's Calendar API
  (`https://www.googleapis.com/calendar/v3`). The app creates a secondary Google
  Calendar named "Full Stop" in your Google account and adds all-day events to
  that calendar. The events contain the period dates you logged with the title
  "Period", and the next three estimated period dates with the title
  "Period (estimated)". When the calendar is updated, the app deletes the events
  it added to the Full Stop calendar and adds them again. The app does not read
  or change other calendars in your account.
- **Who receives it:** the data goes directly from the app to Google and is
  stored in your Google account. It is not sent to the developer. Google's
  handling of your data is governed by Google's Privacy Policy
  (https://policies.google.com/privacy).
- **Disconnecting:** In Settings, tap "Disconnect". Full Stop asks Google to
  delete the "Full Stop" calendar and its events, then signs out and clears the
  Calendar connection details stored on your device. If the deletion request
  fails (for example, because there is no internet connection), the app still
  signs out and clears the local connection; the calendar may remain in your
  Google account. If it does, delete it in Google Calendar yourself. You can
  also revoke Full Stop's access at https://myaccount.google.com/permissions.
- If the calendar was already deleted in Google Calendar, the app creates it
  again the next time it syncs.

## What Full Stop does not do

- It does not require or create a Full Stop account.
- It does not collect analytics, usage data, or crash reports, and it includes no
  advertising, tracking, or crash-reporting SDKs.
- It does not sell your information. When you connect Google Calendar, the
  period dates and event titles described above are sent to Google. Google
  Sign-In also processes the account and authorization information needed to
  connect.
- It does not use your information for advertising.
- Full Stop's own network requests send period dates and event titles only to
  Google Calendar after you connect it. Device backups are controlled by your
  operating system and backup settings, not by Full Stop.

Full Stop is built with open-source packages: `shared_preferences` (on-device
storage), `flutter_local_notifications`, `timezone`, `flutter_timezone` (local
reminders), `app_settings` (open system notification settings),
`google_sign_in` (optional Google sign-in) and `http` (Google Calendar requests
only).

## Device backups

Android and iOS may back up app data as part of their device backup services,
depending on your device and account settings. If enabled, a backup may include
period records stored by Full Stop and may be associated with your device or
backup account. These backups are handled by your operating system and backup
provider; Full Stop does not control or manage them.

## Permissions

- **Notifications** (`POST_NOTIFICATIONS`): optional, used only for local
  reminders.
- **Run at startup** (`RECEIVE_BOOT_COMPLETED`): used to schedule reminders
  again after your device restarts.
- **Internet access**: used for the optional Google Calendar connection (Google
  sign-in and the Google Calendar API). The rest of the app works without it.
- The app does not request exact-alarm, location, contacts, camera, or
  microphone permissions.

## Data retention and deletion

- **On your device:** period records remain until you delete them individually
  in History, clear the app's storage, or uninstall the app. Your other settings
  remain until you change them, clear the app's storage, or uninstall the app.
  Disconnecting Google Calendar removes the locally stored Calendar connection
  details; it does not delete your period records or other settings.
- **Device backups:** backed-up data may remain with your operating-system
  backup provider according to that provider's settings and retention practices.
- **Google Calendar:** if you connect Google Calendar, the "Full Stop" calendar
  and its events remain in your Google account until Google successfully
  processes Full Stop's deletion request or you delete the calendar yourself.
  If the app cannot complete the deletion request, the calendar may remain
  after you disconnect; see "Optional Google Calendar connection".
- **The developer:** holds no copy of your data.

## Children's privacy

Full Stop is not directed at children under 13. The Play
Store listing is intended for ages 13 and over. If you believe a child has
provided personal information to the app, please contact [fullstop@thecrypt.co.nz](mailto:fullstop@thecrypt.co.nz).

## Changes to this policy

If this policy changes, the updated version will be posted at the same URL with
a new "Last updated" date.

## Contact

[Cryptacular](https://github.com/Cryptacular)
[fullstop@thecrypt.co.nz](mailto:fullstop@thecrypt.co.nz)
[Website](https://github.com/Cryptacular/full_stop)
