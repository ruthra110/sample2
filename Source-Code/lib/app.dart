import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/splash/presentation/splash_screen.dart';

class SleepPilotApp extends StatelessWidget {
  const SleepPilotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sleep Pilot',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
    );
  }
}
