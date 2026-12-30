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
- `lib/features/home/presentation/` contains the home screen.
- `android/` contains the Android application wrapper.
- `test/` contains widget tests.

The app uses Flutter's Material widgets and `shared_preferences` for local
preferences and sleep data.

