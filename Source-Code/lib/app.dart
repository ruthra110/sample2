import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'core/accessibility/accessibility_preferences.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/presentation/splash_screen.dart';

class SleepPilotApp extends StatefulWidget {
  const SleepPilotApp({super.key});

  @override
  State<SleepPilotApp> createState() => _SleepPilotAppState();
}

class _SleepPilotAppState extends State<SleepPilotApp> {
  final _accessibility = AccessibilityPreferencesController();

  @override
  void initState() {
    super.initState();
    unawaited(_accessibility.load());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _accessibility,
      builder: (context, child) {
        final preferences = _accessibility.preferences;
        return MaterialApp(
          title: 'Sleep Pilot',
          debugShowCheckedModeBanner: false,
          theme: preferences.highContrast
              ? AppTheme.highContrastLight
              : AppTheme.light,
          darkTheme: preferences.highContrast
              ? AppTheme.highContrastDark
              : AppTheme.dark,
          themeMode: ThemeMode.system,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final systemScale = media.textScaler.scale(14) / 14;
            return AccessibilityPreferencesScope(
              controller: _accessibility,
              child: MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(
                    systemScale * preferences.textScaleFactor,
                  ),
                ),
                child: child!,
              ),
            );
          },
          home: const SplashScreen(),
        );
      },
    );
  }

  @override
  void dispose() {
    _accessibility.dispose();
    super.dispose();
  }
}
