import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

import 'accessibility_preferences.dart';

class VoiceAssistanceButton extends StatelessWidget {
  static final _engine = FlutterTts();

  const VoiceAssistanceButton({
    super.key,
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    final preferences = AccessibilityPreferencesScope.of(
      context,
    ).preferences;
    if (!preferences.voiceAssistanceEnabled) return const SizedBox.shrink();

    return IconButton(
      tooltip: 'Read this screen aloud',
      onPressed: () async {
        try {
          await _speak(text);
        } on PlatformException catch (error) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Voice assistance could not start: '
                  '${error.message ?? error.code}',
                ),
              ),
            );
          }
        }
      },
      icon: const Icon(Icons.volume_up_outlined),
    );
  }

  static Future<void> _speak(String text) async {
    await _engine.stop();
    await _engine.setSpeechRate(0.45);
    await _engine.speak(text);
  }
}
