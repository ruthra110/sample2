import 'package:material_ui/material_ui.dart';
import 'package:sleep_pilot/core/accessibility/voice_assistance_button.dart';

import '../../habits/data/habit_entry_storage.dart';
import '../../habits/presentation/habit_tracker_screen.dart';
import '../../insights/presentation/sleep_insights_screen.dart';
import '../../notifications/presentation/notification_settings_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../accessibility/presentation/accessibility_settings_screen.dart';
import '../../sleep/data/sleep_log_storage.dart';
import '../../sleep/presentation/sleep_history_screen.dart';
import '../../sleep/presentation/sleep_log_screen.dart';
import '../../tips/presentation/sleep_tips_screen.dart';
import 'weekly_report_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _sleepLogStorage = SleepLogStorage();
  final _habitStorage = HabitEntryStorage();
  late Future<List<SleepLog>> _sleepLogs;
  late Future<HabitEntry?> _todayHabits;

  @override
  void initState() {
    super.initState();
    _sleepLogs = _sleepLogStorage.load();
    _todayHabits = _loadTodayHabits();
  }

  Future<void> _openSleepLog() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const SleepLogScreen()),
    );
    if (saved == true && mounted) {
      setState(() {
        _sleepLogs = _sleepLogStorage.load();
      });
    }
  }

  Future<void> _openSleepHistory() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const SleepHistoryScreen()),
    );
    if (mounted) {
      setState(() {
        _sleepLogs = _sleepLogStorage.load();
      });
    }
  }

  void _openWeeklyReport(List<SleepLog?> entries) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => WeeklyReportScreen(entries: entries),
      ),
    );
  }

  void _openProfile() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen()));
  }

  void _openSleepInsights() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const SleepInsightsScreen()),
    );
  }

  void _openSleepTips() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const SleepTipsScreen()),
    );
  }

  void _openNotificationSettings() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const NotificationSettingsScreen(),
      ),
    );
  }

  void _openAccessibilitySettings() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const AccessibilitySettingsScreen(),
      ),
    );
  }

  Future<void> _openHabitTracker() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const HabitTrackerScreen()),
    );
    if (saved == true && mounted) {
      setState(() {
        _todayHabits = _loadTodayHabits();
      });
    }
  }

  Future<HabitEntry?> _loadTodayHabits() async {
    final entries = await _habitStorage.load();
    final now = DateTime.now();
    for (final entry in entries) {
      if (entry.date.year == now.year &&
          entry.date.month == now.month &&
          entry.date.day == now.day) {
        return entry;
      }
    }
    return null;
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    return '${minutes ~/ 60}h ${minutes % 60}m';
  }

  List<SleepLog?> _logsForCurrentWeek(List<SleepLog> logs) {
    final now = DateTime.now();
    final weekStart = DateTime(
      now.year,
      now.month,
      now.day - (now.weekday - 1),
    );
    return List.generate(7, (index) {
      final date = weekStart.add(Duration(days: index));
      for (final log in logs) {
        if (log.wakeUp.year == date.year &&
            log.wakeUp.month == date.month &&
            log.wakeUp.day == date.day) {
          return log;
        }
      }
      return null;
    });
  }

  Widget _buildDashboard(List<SleepLog> logs) {
    final theme = Theme.of(context);
    final latestLog = logs.isEmpty ? null : logs.first;
    final weekLogs = _logsForCurrentWeek(logs);

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
      children: [
        Text(
          'Rest well,\nfeel your best.',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 10),
        Text(
          'Your sleep at a glance.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        Text('Latest sleep', style: theme.textTheme.titleLarge),
        const SizedBox(height: 14),
        _DurationSummaryCard(
          duration: latestLog == null
              ? 'Not logged'
              : _formatDuration(latestLog.duration),
          wakeUpDate: latestLog == null
              ? null
              : MaterialLocalizations.of(context)
                    .formatMediumDate(latestLog.wakeUp),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _TimeSummaryCard(
                title: 'Bedtime',
                time: latestLog == null
                    ? '—'
                    : TimeOfDay.fromDateTime(latestLog.bedtime).format(context),
                icon: Icons.bedtime_rounded,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _TimeSummaryCard(
                title: 'Wake-up',
                time: latestLog == null
                    ? '—'
                    : TimeOfDay.fromDateTime(latestLog.wakeUp).format(context),
                icon: Icons.wb_sunny_outlined,
              ),
            ),
          ],
        ),
        if (latestLog != null) ...[
          const SizedBox(height: 14),
          _DisturbanceSummaryCard(log: latestLog),
        ],
        const SizedBox(height: 28),
        const SizedBox(height: 28),
        _WeeklyProgressCard(entries: weekLogs, formatDuration: _formatDuration),
        const SizedBox(height: 28),
        Text('Today’s habits', style: theme.textTheme.titleLarge),
        const SizedBox(height: 14),
        FutureBuilder<HabitEntry?>(
          future: _todayHabits,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Today’s habits could not be loaded.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              );
            }
            if (!snapshot.hasData &&
                snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            return _HabitSummaryCard(log: snapshot.data);
          },
        ),
        const SizedBox(height: 28),
        Text('Quick actions', style: theme.textTheme.titleLarge),
        const SizedBox(height: 14),
        _QuickActionCard(
          icon: Icons.add_circle_outline_rounded,
          title: 'Log sleep',
          description: 'Record sleep times and nighttime awakenings.',
          onTap: _openSleepLog,
        ),
        const SizedBox(height: 14),
        _QuickActionCard(
          icon: Icons.history_rounded,
          title: 'Sleep history',
          description: 'Review, edit, or remove previous sleep records.',
          onTap: _openSleepHistory,
        ),
        const SizedBox(height: 14),
        _QuickActionCard(
          icon: Icons.checklist_rounded,
          title: 'Track daily habits',
          description: 'Record coffee, exercise, naps, and mobile use.',
          onTap: _openHabitTracker,
        ),
        const SizedBox(height: 14),
        _QuickActionCard(
          icon: Icons.account_circle_outlined,
          title: 'View profile',
          description: 'Update your personal details and photo.',
          onTap: _openProfile,
        ),
        const SizedBox(height: 14),
        _QuickActionCard(
          key: const Key('home-weekly-report'),
          icon: Icons.bar_chart_rounded,
          title: 'Weekly report',
          description: 'Explore your seven-day sleep patterns.',
          onTap: () => _openWeeklyReport(weekLogs),
        ),
        const SizedBox(height: 14),
        _QuickActionCard(
          key: const Key('home-sleep-insights'),
          icon: Icons.lightbulb_outline_rounded,
          title: 'Sleep insights',
          description: 'Review schedule patterns and daily habits.',
          onTap: _openSleepInsights,
        ),
        const SizedBox(height: 14),
        _QuickActionCard(
          key: const Key('home-sleep-tips'),
          icon: Icons.self_improvement_rounded,
          title: 'Sleep tips & routine',
          description: 'Get today’s tip and a gentle bedtime routine.',
          onTap: _openSleepTips,
        ),
        const SizedBox(height: 14),
        _QuickActionCard(
          key: const Key('home-notification-settings'),
          icon: Icons.notifications_active_outlined,
          title: 'Notifications',
          description: 'Set bedtime, wake-up, and daily tip reminders.',
          onTap: _openNotificationSettings,
        ),
        const SizedBox(height: 14),
        _QuickActionCard(
          key: const Key('home-accessibility-settings'),
          icon: Icons.accessibility_new_rounded,
          title: 'Accessibility',
          description: 'Adjust text size, contrast, and voice assistance.',
          onTap: _openAccessibilitySettings,
        ),
        const SizedBox(height: 28),
        Text('Small steps for better rest', style: theme.textTheme.titleLarge),
        const SizedBox(height: 14),
        const _SleepTipCard(
          icon: Icons.schedule_rounded,
          title: 'Keep a steady routine',
          description:
              'Going to bed and waking up around the same time can help.',
        ),
        const SizedBox(height: 14),
        const _SleepTipCard(
          icon: Icons.lightbulb_rounded,
          title: 'Wind down gently',
          description:
              'A quiet, relaxing activity can help prepare you for sleep.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 68,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(
              Icons.nights_stay_rounded,
              color: Theme.of(context).colorScheme.primary,
              size: 28,
            ),
          ),
        ),
        title: const Text('Sleep Pilot'),
        actions: [
          const VoiceAssistanceButton(
            text: 'Sleep Pilot dashboard. Review your latest sleep, weekly progress, and daily habits. Use the large quick action cards to reach sleep logging, history, reports, insights, tips, and settings.',
          ),
          IconButton(
            key: const Key('home-accessibility-appbar'),
            tooltip: 'Accessibility settings',
            onPressed: _openAccessibilitySettings,
            icon: const Icon(Icons.accessibility_new_rounded),
          ),
          IconButton(
            tooltip: 'Profile',
            onPressed: _openProfile,
            icon: const Icon(Icons.account_circle_outlined, size: 30),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<SleepLog>>(
          future: _sleepLogs,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Sleep data could not be loaded.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {
                          setState(() {
                            _sleepLogs = _sleepLogStorage.load();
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
            return _buildDashboard(snapshot.data!);
          },
        ),
      ),
    );
  }
}

class _HabitSummaryCard extends StatelessWidget {
  const _HabitSummaryCard({required this.log});

  final HabitEntry? log;

  String _formatMinutes(int minutes) {
    if (minutes == 0) return '0 min';
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (hours == 0) return '$remainingMinutes min';
    if (remainingMinutes == 0) return '${hours}h';
    return '${hours}h ${remainingMinutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (log == null) ...[
              Text(
                'No habits logged today yet.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ] else ...[
              _HabitSummaryRow(
                icon: Icons.coffee_outlined,
                label: 'Coffee',
                value:
                    '${log!.coffeeCups} ${log!.coffeeCups == 1 ? 'cup' : 'cups'}',
              ),
              const SizedBox(height: 14),
              _HabitSummaryRow(
                icon: Icons.directions_walk_rounded,
                label: 'Exercise',
                value: _formatMinutes(log!.exerciseMinutes),
              ),
              const SizedBox(height: 14),
              _HabitSummaryRow(
                icon: Icons.bedtime_outlined,
                label: 'Daytime naps',
                value: _formatMinutes(log!.napMinutes),
              ),
              const SizedBox(height: 14),
              _HabitSummaryRow(
                icon: Icons.phone_android_rounded,
                label: 'Mobile usage',
                value: _formatMinutes(log!.mobileMinutes),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HabitSummaryRow extends StatelessWidget {
  const _HabitSummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 26, color: colors.secondary),
        const SizedBox(width: 14),
        Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
        Text(value, style: theme.textTheme.titleMedium),
      ],
    );
  }
}

class _DurationSummaryCard extends StatelessWidget {
  const _DurationSummaryCard({
    required this.duration,
    required this.wakeUpDate,
  });

  final String duration;
  final String? wakeUpDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: colors.primaryContainer,
              child: Icon(
                Icons.nights_stay_rounded,
                color: colors.primary,
                size: 32,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sleep duration', style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 4),
                  Text(duration, style: theme.textTheme.headlineMedium),
                  if (wakeUpDate != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Woke up $wakeUpDate',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeSummaryCard extends StatelessWidget {
  const _TimeSummaryCard({
    required this.title,
    required this.time,
    required this.icon,
  });

  final String title;
  final String time;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28, color: colors.secondary),
            const SizedBox(height: 12),
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: theme.textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyProgressCard extends StatelessWidget {
  const _WeeklyProgressCard({
    required this.entries,
    required this.formatDuration,
  });

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final List<SleepLog?> entries;
  final String Function(Duration) formatDuration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final loggedEntries = entries.whereType<SleepLog>().toList();
    final totalMinutes = loggedEntries.fold<int>(
      0,
      (total, entry) => total + entry.duration.inMinutes,
    );
    final totalDisturbances = loggedEntries.fold<int>(
      0,
      (total, entry) => total + entry.disturbanceCount,
    );
    final averageDuration = loggedEntries.isEmpty
        ? null
        : Duration(minutes: totalMinutes ~/ loggedEntries.length);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Weekly progress', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${loggedEntries.length} of 7 nights logged',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(entries.length, (index) {
                final entry = entries[index];
                final barHeight = entry == null
                    ? 4.0
                    : (entry.duration.inMinutes / (12 * 60) * 72)
                          .clamp(8.0, 72.0)
                          .toDouble();

                return Expanded(
                  child: Column(
                    children: [
                      Text(
                        entry == null ? '—' : '${entry.duration.inHours}h',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 76,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: 22,
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: entry == null
                                  ? colors.surfaceContainerHighest
                                  : colors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(_days[index], style: theme.textTheme.bodyMedium),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            if (averageDuration == null)
              Text(
                'Log sleep to start building your weekly view.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              )
            else
              Text(
                'Average this week: ${formatDuration(averageDuration)}',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (loggedEntries.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '$totalDisturbances nighttime ${totalDisturbances == 1 ? 'awakening' : 'awakenings'} this week',
                style: theme.textTheme.bodyMedium?.copyWith(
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

class _DisturbanceSummaryCard extends StatelessWidget {
  const _DisturbanceSummaryCard({required this.log});

  final SleepLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: colors.secondaryContainer,
              child: Icon(
                Icons.notifications_active_outlined,
                color: colors.secondary,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sleep disturbances', style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 4),
                  Text(
                    '${log.disturbanceCount} ${log.disturbanceCount == 1 ? 'night waking' : 'night wakings'}',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    log.disturbanceTypes.isEmpty
                        ? 'No disturbance types selected'
                        : log.disturbanceTypes
                              .map((type) => SleepLog.disturbanceLabels[type]!)
                              .join(', '),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (log.disturbanceNotes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      log.disturbanceNotes,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: colors.primaryContainer,
                child: Icon(icon, color: colors.primary, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.primary,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SleepTipCard extends StatelessWidget {
  const _SleepTipCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: colors.secondaryContainer,
              child: Icon(icon, color: colors.secondary, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
