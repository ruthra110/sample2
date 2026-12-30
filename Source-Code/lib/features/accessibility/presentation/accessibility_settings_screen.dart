import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/accessibility_preferences.dart';
import '../../../core/accessibility/voice_assistance_button.dart';

class AccessibilitySettingsScreen extends StatelessWidget {
  const AccessibilitySettingsScreen({super.key});

  Future<void> _save(
    BuildContext context,
    AccessibilityPreferencesController controller,
    AccessibilityPreferences settings,
  ) async {
    try {
      await controller.update(settings);
    } on PlatformException catch (error) {
      if (context.mounted) {
        _showError(
          context,
          'Could not save accessibility settings: '
          '${error.message ?? error.code}',
        );
      }
    } on StateError catch (error) {
      if (context.mounted) _showError(context, error.message.toString());
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final controller = AccessibilityPreferencesScope.of(context);
    final preferences = controller.preferences;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accessibility'),
        actions: [
          VoiceAssistanceButton(
            text: 'Accessibility settings. Adjust text size, contrast, voice assistance, and navigation.',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Text(
              'Make Sleep Pilot easier to use',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Choose the display and assistance options that feel best for you.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (controller.loadError != null) ...[
              const SizedBox(height: 14),
              Card(
                color: colors.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '${controller.loadError} Using the default options for now.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onErrorContainer,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text('Text size', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Larger text is used throughout the app. Your phone’s own text setting is still respected.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final scale in AccessibilityPreferences.textScaleChoices)
                  ChoiceChip(
                    key: Key('accessibility-text-scale-$scale'),
                    label: Text('${(scale * 100).round()}%'),
                    selected: preferences.textScaleFactor == scale,
                    onSelected: (selected) {
                      if (selected) {
                        _save(
                          context,
                          controller,
                          preferences.copyWith(textScaleFactor: scale),
                        );
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: SwitchListTile(
                key: const Key('accessibility-high-contrast'),
                value: preferences.highContrast,
                onChanged: (enabled) => _save(
                  context,
                  controller,
                  preferences.copyWith(highContrast: enabled),
                ),
                title: Text(
                  'High contrast',
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(
                  'Use stronger text and control outlines for easier viewing.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                key: const Key('accessibility-voice-assistance'),
                value: preferences.voiceAssistanceEnabled,
                onChanged: (enabled) => _save(
                  context,
                  controller,
                  preferences.copyWith(voiceAssistanceEnabled: enabled),
                ),
                title: Text(
                  'Voice assistance',
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(
                  'Show a Read aloud button on screens. Android text-to-speech is used when you tap it.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.explore_outlined,
                      size: 28,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Easy navigation',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'The dashboard has large, full-width shortcuts for sleep logging, history, reports, habits, and settings.',
                            style: theme.textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'TalkBack labels remain available whether voice assistance is on or off.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
