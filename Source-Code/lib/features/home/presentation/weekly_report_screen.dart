import 'package:material_ui/material_ui.dart';
import 'package:sleep_pilot/core/accessibility/voice_assistance_button.dart';

import '../../sleep/data/sleep_log_storage.dart';

class WeeklyReportScreen extends StatelessWidget {
  const WeeklyReportScreen({super.key, required this.entries});

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final List<SleepLog?> entries;

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    return '${minutes ~/ 60}h ${minutes % 60}m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final loggedEntries = entries.whereType<SleepLog>().toList();
    final totalMinutes = loggedEntries.fold<int>(
      0,
      (total, entry) => total + entry.duration.inMinutes,
    );
    final averageDuration = loggedEntries.isEmpty
        ? null
        : Duration(minutes: totalMinutes ~/ loggedEntries.length);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly report'),
        actions: [
          const VoiceAssistanceButton(
            text:
                'Weekly sleep report. View sleep duration for each of the seven days and compare bedtime-to-wake-up intervals.',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Text('Your sleep this week', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'A seven-night view of your sleep duration and schedule.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: _ReportMetric(
                        label: 'Nights logged',
                        value: '${loggedEntries.length} of 7',
                        icon: Icons.nights_stay_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ReportMetric(
                        label: 'Average sleep',
                        value: averageDuration == null
                            ? '—'
                            : _formatDuration(averageDuration),
                        icon: Icons.timelapse_rounded,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _SleepDurationChart(entries: entries, days: _days),
            const SizedBox(height: 16),
            _SleepScheduleChart(entries: entries, days: _days),
            if (loggedEntries.isEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Log sleep to start building your seven-day report.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReportMetric extends StatelessWidget {
  const _ReportMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 28, color: colors.secondary),
        const SizedBox(height: 10),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.titleLarge),
      ],
    );
  }
}

class _SleepDurationChart extends StatelessWidget {
  const _SleepDurationChart({required this.entries, required this.days});

  final List<SleepLog?> entries;
  final List<String> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sleep duration', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Hours each night · the line marks the 8-hour goal',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 142,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const chartTop = 24.0;
                  const chartBottom = 22.0;
                  final chartHeight =
                      constraints.maxHeight - chartTop - chartBottom;

                  return Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: chartTop,
                        bottom: chartBottom,
                        child: CustomPaint(
                          painter: _DurationGuidesPainter(
                            lineColor: colors.outlineVariant,
                            goalColor: colors.secondary.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: List.generate(days.length, (index) {
                          final entry = entries[index];
                          final minutes = entry?.duration.inMinutes ?? 0;
                          final barHeight = entry == null
                              ? 4.0
                              : (minutes / (12 * 60) * chartHeight)
                                    .clamp(6.0, chartHeight)
                                    .toDouble();
                          final durationText = entry == null
                              ? '—'
                              : '${minutes ~/ 60}h';

                          return Expanded(
                            child: Semantics(
                              label: entry == null
                                  ? '${_dayName(index)}: no sleep record'
                                  : '${_dayName(index)}: '
                                        '${minutes ~/ 60} hours '
                                        '${minutes % 60} minutes',
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: chartTop,
                                    child: Center(
                                      child: Text(
                                        durationText,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Container(
                                        key: Key('weekly-report-bar-$index'),
                                        width: 18,
                                        height: barHeight,
                                        decoration: BoxDecoration(
                                          color: entry == null
                                              ? colors.surfaceContainerHighest
                                              : colors.primary,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          gradient: entry == null
                                              ? null
                                              : LinearGradient(
                                                  begin: Alignment.bottomCenter,
                                                  end: Alignment.topCenter,
                                                  colors: [
                                                    colors.secondary,
                                                    colors.primary,
                                                  ],
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: chartBottom,
                                    child: Center(
                                      child: Text(
                                        days[index],
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 18,
                  height: 3,
                  decoration: BoxDecoration(
                    color: colors.secondary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Text('8-hour goal', style: theme.textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _dayName(int index) {
    return const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ][index];
  }
}

class _DurationGuidesPainter extends CustomPainter {
  const _DurationGuidesPainter({
    required this.lineColor,
    required this.goalColor,
  });

  final Color lineColor;
  final Color goalColor;

  @override
  void paint(Canvas canvas, Size size) {
    final guidePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;
    for (var index = 1; index <= 3; index++) {
      final y = size.height * index / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), guidePaint);
    }

    final goalPaint = Paint()
      ..color = goalColor
      ..strokeWidth = 2;
    final goalY = size.height / 3;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(
        Offset(x, goalY),
        Offset((x + 4).clamp(0, size.width).toDouble(), goalY),
        goalPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_DurationGuidesPainter oldDelegate) {
    return lineColor != oldDelegate.lineColor ||
        goalColor != oldDelegate.goalColor;
  }
}

class _SleepScheduleChart extends StatelessWidget {
  const _SleepScheduleChart({required this.entries, required this.days});

  final List<SleepLog?> entries;
  final List<String> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final timeOfDayFormat = MaterialLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sleep schedule', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Bedtime to wake-up · each bar spans an overnight sleep',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['6 PM', 'Midnight', '6 AM', 'Noon', '6 PM']
                  .map(
                    (label) => Text(
                      label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            ...List.generate(days.length, (index) {
              final entry = entries[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Semantics(
                  label: entry == null
                      ? '${_dayName(index)}: no sleep record'
                      : '${_dayName(index)}: bedtime '
                            '${timeOfDayFormat.formatTimeOfDay(TimeOfDay.fromDateTime(entry.bedtime))}, '
                            'wake-up '
                            '${timeOfDayFormat.formatTimeOfDay(TimeOfDay.fromDateTime(entry.wakeUp))}',
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 38,
                            child: Text(
                              days[index],
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          Expanded(
                            child: _ScheduleTrack(
                              key: Key('weekly-report-schedule-$index'),
                              entry: entry,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 38, top: 3),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            entry == null
                                ? 'No record'
                                : '${timeOfDayFormat.formatTimeOfDay(TimeOfDay.fromDateTime(entry.bedtime))} – '
                                      '${timeOfDayFormat.formatTimeOfDay(TimeOfDay.fromDateTime(entry.wakeUp))}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _dayName(int index) {
    return const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ][index];
  }
}

class _ScheduleTrack extends StatelessWidget {
  const _ScheduleTrack({super.key, required this.entry});

  final SleepLog? entry;

  double _position(DateTime time) {
    final minutes = time.hour * 60 + time.minute;
    return ((minutes - 18 * 60) % (24 * 60)) / (24 * 60);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final log = entry;

    return LayoutBuilder(
      builder: (context, constraints) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 16,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                    ),
                  ),
                ),
                if (log != null)
                  Positioned(
                    left: constraints.maxWidth * _position(log.bedtime),
                    width:
                        constraints.maxWidth *
                        (log.duration.inMinutes / (24 * 60)),
                    top: 0,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [colors.secondary, colors.primary],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
