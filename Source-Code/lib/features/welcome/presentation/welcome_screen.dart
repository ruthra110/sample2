import 'package:material_ui/material_ui.dart';
import 'package:sleep_pilot/core/accessibility/voice_assistance_button.dart';

import '../../auth/presentation/login_screen.dart';
import '../../home/presentation/home_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _openHome(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(28, 36, 28, 32),
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: VoiceAssistanceButton(
                    text:
                        'Welcome to Sleep Pilot. Get started to explore sleep tracking, or log in to view the login form.',
                  ),
                ),
                Center(
                  child: Container(
                    width: 116,
                    height: 116,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.nights_stay_rounded,
                          size: 64,
                          color: colors.primary,
                        ),
                        Positioned(
                          top: 20,
                          right: 22,
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            size: 22,
                            color: colors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Welcome to Sleep Pilot',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                Text(
                  'Gentle guidance to help you build calming routines and feel more rested.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  height: 64,
                  child: FilledButton.icon(
                    onPressed: () => _openHome(context),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 26),
                    label: const Text('Get started'),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 64,
                  child: OutlinedButton.icon(
                    onPressed: () => _openLogin(context),
                    icon: const Icon(Icons.login_rounded, size: 24),
                    label: const Text('Log in'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primary,
                      side: BorderSide(color: colors.primary, width: 1.5),
                      textStyle: theme.textTheme.labelLarge,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
