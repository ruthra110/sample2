import 'package:material_ui/material_ui.dart';
import 'package:sleep_pilot/core/accessibility/voice_assistance_button.dart';

import '../domain/sleep_tip_content.dart';

class SleepTipsScreen extends StatelessWidget {
  const SleepTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tip = SleepTipContent.tipForDate(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep tips & routine'),
        actions: [
          VoiceAssistanceButton(
            text:
                'Tip of the day: ${tip.title}. ${tip.description} Bedtime routine: ${SleepTipContent.bedtimeRoutine.map((step) => '${step.title}. ${step.description}').join(' ')}',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Text(
              'A little better, day by day',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Choose the ideas that feel comfortable and useful for you.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Text('Tip of the day', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Card(
              color: colors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: colors.surface,
                      child: Icon(
                        Icons.lightbulb_rounded,
                        color: colors.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tip.title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tip.description,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text('A gentle bedtime routine', style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'A familiar sequence can make evenings feel more settled. Adjust it to your needs.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Column(
                children: [
                  for (
                    var index = 0;
                    index < SleepTipContent.bedtimeRoutine.length;
                    index++
                  ) ...[
                    _RoutineStepTile(
                      step: SleepTipContent.bedtimeRoutine[index],
                      number: index + 1,
                    ),
                    if (index < SleepTipContent.bedtimeRoutine.length - 1)
                      const Divider(height: 1, indent: 72, endIndent: 18),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'These are general wellness suggestions, not medical advice. If sleep problems are persistent or worrying, consider discussing them with a healthcare professional.',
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

class _RoutineStepTile extends StatelessWidget {
  const _RoutineStepTile({required this.step, required this.number});

  final BedtimeRoutineStep step;
  final int number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: colors.secondaryContainer,
            child: Text(
              '$number',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onSecondaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(step.description, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
