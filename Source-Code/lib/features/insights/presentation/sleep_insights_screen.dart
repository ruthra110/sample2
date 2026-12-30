import 'package:material_ui/material_ui.dart';
import 'package:sleep_pilot/core/accessibility/voice_assistance_button.dart';

import '../../habits/data/habit_entry_storage.dart';
import '../../sleep/data/sleep_log_storage.dart';

class SleepInsightsScreen extends StatefulWidget {
  const SleepInsightsScreen({super.key});

  @override
  State<SleepInsightsScreen> createState() => _SleepInsightsScreenState();
}

class _SleepInsightsScreenState extends State<SleepInsightsScreen> {
  final _sleepStorage = SleepLogStorage();
  final _habitStorage = HabitEntryStorage();
  late Future<({List<SleepLog> sleepLogs, List<HabitEntry> habits})> _entries;

  @override
  void initState() {
    super.initState();
    _entries = _loadEntries();
  }

  Future<({List<SleepLog> sleepLogs, List<HabitEntry> habits})>
  _loadEntries() async {
    final sleepLogs = _sleepStorage.load();
    final habits = _habitStorage.load();
    return (sleepLogs: await sleepLogs, habits: await habits);
  }

  List<_SleepInsight> _analyze(
    List<SleepLog> sleepLogs,
    List<HabitEntry> habits,
  ) {
    final today = DateUtils.dateOnly(DateTime.now());
    final start = today.subtract(const Duration(days: 6));

    bool isInWindow(DateTime date) {
      final day = DateUtils.dateOnly(date);
      return !day.isBefore(start) && !day.isAfter(today);
    }

    final recentSleep = sleepLogs
        .where((log) => isInWindow(log.wakeUp))
        .toList();
    final recentHabits = habits
        .where((entry) => isInWindow(entry.date))
        .toList();
    final insights = <_SleepInsight>[];

    if (recentSleep.isEmpty) {
      insights.add(
        const _SleepInsight(
          title: 'Start with a few sleep records',
          detail: 'Log bedtime and wake-up time to see duration and schedule patterns here.',
          icon: Icons.nights_stay_outlined,
        ),
      );
    } else {
      final totalMinutes = recentSleep.fold<int>(
        0,
        (total, log) => total + log.duration.inMinutes,
      );
      final averageMinutes = totalMinutes ~/ recentSleep.length;
      final shorterNights = recentSleep
          .where((log) => log.duration < const Duration(hours: 7))
          .length;
      insights.add(
        _SleepInsight(
          title: 'Sleep duration',
          detail:
              'Your average was ${_formatDuration(averageMinutes)} across '
              '${recentSleep.length} ${recentSleep.length == 1 ? 'night' : 'nights'}. '
              '$shorterNights ${shorterNights == 1 ? 'night was' : 'nights were'} '
              'under the 7-hour review threshold.',
          icon: Icons.timelapse_rounded,
          needsReview: averageMinutes < const Duration(hours: 7).inMinutes,
        ),
      );

      if (recentSleep.length < 3) {
        insights.add(
          const _SleepInsight(
            title: 'Schedule consistency',
            detail: 'Record at least 3 nights in the past 7 days to check bedtime and wake-up variation.',
            icon: Icons.schedule_rounded,
          ),
        );
      } else {
        final bedtimeSpread = _circularRange(
          recentSleep.map((log) => log.bedtime).toList(),
        );
        final wakeUpSpread = _circularRange(
          recentSleep.map((log) => log.wakeUp).toList(),
        );
        insights
          ..add(
            _SleepInsight(
              title: 'Bedtime regularity',
              detail:
                  'Your bedtimes spanned about ${_formatVariation(bedtimeSpread)} '
                  'across these ${recentSleep.length} nights.',
              icon: Icons.bedtime_rounded,
              needsReview: bedtimeSpread > 60,
            ),
          )
          ..add(
            _SleepInsight(
              title: 'Wake-up regularity',
              detail:
                  'Your wake-up times spanned about ${_formatVariation(wakeUpSpread)} '
                  'across these ${recentSleep.length} nights.',
              icon: Icons.wb_sunny_outlined,
              needsReview: wakeUpSpread > 60,
            ),
          );
      }
    }

    if (recentHabits.isEmpty) {
      insights.add(
        const _SleepInsight(
          title: 'Habit patterns',
          detail: 'Track daily habits to review coffee, exercise, naps, and mobile use alongside sleep.',
          icon: Icons.checklist_rounded,
        ),
      );
    } else {
      final coffeeDays = recentHabits
          .where((entry) => entry.coffeeCups >= 3)
          .length;
      final lowExerciseDays = recentHabits
          .where((entry) => entry.exerciseMinutes < 30)
          .length;
      final longNapDays = recentHabits
          .where((entry) => entry.napMinutes > 30)
          .length;
      final highMobileDays = recentHabits
          .where((entry) => entry.mobileMinutes >= 240)
          .length;

      insights.addAll([
        _SleepInsight(
          title: 'Coffee',
          detail:
              'You recorded 3 or more cups on $coffeeDays of '
              '${recentHabits.length} tracked ${recentHabits.length == 1 ? 'day' : 'days'}. '
              'Coffee timing is not recorded.',
          icon: Icons.coffee_outlined,
          needsReview: coffeeDays > 0,
        ),
        _SleepInsight(
          title: 'Exercise',
          detail:
              'You recorded under 30 minutes of exercise on $lowExerciseDays of '
              '${recentHabits.length} tracked ${recentHabits.length == 1 ? 'day' : 'days'}.',
          icon: Icons.directions_walk_rounded,
          needsReview: lowExerciseDays > 0,
        ),
        _SleepInsight(
          title: 'Daytime naps',
          detail:
              'You recorded naps longer than 30 minutes on $longNapDays of '
              '${recentHabits.length} tracked ${recentHabits.length == 1 ? 'day' : 'days'}.',
          icon: Icons.bedtime_outlined,
          needsReview: longNapDays > 0,
        ),
        _SleepInsight(
          title: 'Mobile use',
          detail:
              'You recorded 4 or more hours of mobile use on $highMobileDays of '
              '${recentHabits.length} tracked ${recentHabits.length == 1 ? 'day' : 'days'}. '
              'Usage timing is not recorded.',
          icon: Icons.phone_android_rounded,
          needsReview: highMobileDays > 0,
        ),
      ]);
    }

    return insights;
  }

  int _circularRange(List<DateTime> times) {
    final minutes = times.map((time) => time.hour * 60 + time.minute).toList()
      ..sort();
    if (minutes.length < 2) return 0;

    var largestGap = minutes.first + 24 * 60 - minutes.last;
    for (var index = 1; index < minutes.length; index++) {
      final gap = minutes[index] - minutes[index - 1];
      if (gap > largestGap) largestGap = gap;
    }
    return 24 * 60 - largestGap;
  }

  String _formatDuration(int minutes) {
    return '${minutes ~/ 60}h ${minutes % 60}m';
  }

  String _formatVariation(int minutes) {
    if (minutes < 60) return '$minutes minutes';
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (remainingMinutes == 0) return '${hours}h';
    return '${hours}h ${remainingMinutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep insights'),
        actions: [
          const VoiceAssistanceButton(
            text:
                'Sleep insights. Review general prompts about recent sleep duration, schedule regularity, and recorded habits. These are not a medical assessment.',
          ),
        ],
      ),
      body: SafeArea(
        child:
            FutureBuilder<
              ({List<SleepLog> sleepLogs, List<HabitEntry> habits})
            >(
              future: _entries,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Recorded data could not be analyzed.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () {
                              setState(() {
                                _entries = _loadEntries();
                              });
                            },
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final insights = _analyze(
                  snapshot.data!.sleepLogs,
                  snapshot.data!.habits,
                );
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  children: [
                    Text(
                      'Patterns to review',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Based on records from the past 7 days. These are general prompts, not a medical assessment.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final insight in insights) ...[
                      _InsightCard(insight: insight),
                      const SizedBox(height: 12),
                    ],
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Text(
                          'Review thresholds: average sleep under 7 hours, schedule variation over 60 minutes, 3 or more coffees, exercise under 30 minutes, naps over 30 minutes, or mobile use of 4 or more hours. These simple thresholds are not clinical cutoffs. Coffee and mobile-use timing are not recorded.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
      ),
    );
  }
}

class _SleepInsight {
  const _SleepInsight({
    required this.title,
    required this.detail,
    required this.icon,
    this.needsReview = false,
  });

  final String title;
  final String detail;
  final IconData icon;
  final bool needsReview;
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight});

  final _SleepInsight insight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = insight.needsReview ? colors.secondary : colors.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: insight.needsReview
                  ? colors.secondaryContainer
                  : colors.primaryContainer,
              child: Icon(insight.icon, color: accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(insight.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(insight.detail, style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
