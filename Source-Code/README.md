# Sleep Pilot

The Flutter application lives here. Run Flutter commands from this folder.

```powershell
flutter pub get
flutter run -d <android-device>
flutter build apk --release
```

## Structure

- `lib/app.dart` configures the app and its themes.
- `lib/core/theme/` contains shared theme configuration.
- `lib/features/splash/presentation/` contains the branded startup screen.
- `lib/features/welcome/presentation/` contains the introduction and entry actions.
- `lib/features/auth/presentation/` contains login, registration, and password-reset previews; authentication and reset delivery are not connected.
- `lib/features/profile/` contains editable profile details and the local photo picker.
- `lib/features/sleep/` contains local sleep logging, history, and storage.
- `lib/features/habits/` contains daily coffee, exercise, nap, and mobile-usage tracking.
- `lib/features/insights/` contains informational sleep and habit pattern summaries.
- `lib/features/tips/` contains date-based sleep tips and a bedtime routine.
- `lib/features/notifications/` contains opt-in local reminder settings and scheduling.
- `lib/features/home/presentation/` contains the home screen and seven-day sleep report.
- `android/` contains the Android application wrapper.
- `test/` contains widget tests.

The app uses Flutter's Material widgets and `shared_preferences` for local
preferences and sleep data.
Profile details and a resized profile photo are stored locally on the device.
Sleep logs are also kept locally and drive the dashboard summaries. Users record
their nighttime awakenings and can select noise, pain, and other disturbance
types with optional notes. The dashboard displays these manually recorded
details; it does not detect disturbances automatically.
Sleep history lets users review, edit, and delete saved records.
The weekly report charts nightly sleep duration against an eight-hour goal and
shows each bedtime-to-wake-up interval for the current week.
Sleep insights use the past seven days of local sleep and habit entries to
highlight schedule variation and recorded habit patterns; these prompts are not
a medical assessment.
The sleep tips screen displays a tip that changes daily and a flexible evening
routine.
Bedtime, wake-up, and daily sleep tip notifications are opt-in and scheduled
locally on Android. Default times are 9:30 PM, 6:30 AM, and 9:00 AM; Android
may delay delivery slightly to conserve battery.
Daily habit entries are stored locally and can be updated for the current day.

