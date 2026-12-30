import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sleep_pilot/core/accessibility/voice_assistance_button.dart';

import '../data/sleep_log_storage.dart';
import 'sleep_log_screen.dart';

class SleepHistoryScreen extends StatefulWidget {
  const SleepHistoryScreen({super.key});

  @override
  State<SleepHistoryScreen> createState() => _SleepHistoryScreenState();
}

class _SleepHistoryScreenState extends State<SleepHistoryScreen> {
  final _storage = SleepLogStorage();
  late Future<List<SleepLog>> _logs;

  @override
  void initState() {
    super.initState();
    _logs = _storage.load();
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    return '${minutes ~/ 60}h ${minutes % 60}m';
  }

  Future<void> _editLog(SleepLog log) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => SleepLogScreen(existingLog: log)),
    );
    if (saved == true && mounted) {
      setState(() {
        _logs = _storage.load();
      });
    }
  }

  Future<void> _deleteLog(SleepLog log) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete sleep record?'),
        content: const Text(
          'This sleep record will be permanently removed from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('sleep-history-confirm-delete'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;

    try {
      await _storage.delete(log);
      if (mounted) {
        setState(() {
          _logs = _storage.load();
        });
      }
    } on PlatformException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not delete the sleep record: ${error.message ?? error.code}',
            ),
          ),
        );
      }
    } on StateError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message.toString())));
      }
    }
  }

  Widget _buildLogCard(SleepLog log, int index) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final wakeUpDate = MaterialLocalizations.of(context)
        .formatMediumDate(log.wakeUp);
    final bedtime = TimeOfDay.fromDateTime(log.bedtime).format(context);
    final wakeUp = TimeOfDay.fromDateTime(log.wakeUp).format(context);
    final disturbanceTypes = log.disturbanceTypes
        .map((type) => SleepLog.disturbanceLabels[type]!)
        .join(', ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(wakeUpDate, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              '${_formatDuration(log.duration)} of sleep',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text('Bedtime $bedtime  ·  Wake-up $wakeUp'),
            const SizedBox(height: 4),
            Text(
              '${log.disturbanceCount} night '
              '${log.disturbanceCount == 1 ? 'waking' : 'wakings'}',
            ),
            if (disturbanceTypes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(disturbanceTypes),
            ],
            if (log.disturbanceNotes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(log.disturbanceNotes),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton.icon(
                  key: Key('sleep-history-edit-$index'),
                  onPressed: () => _editLog(log),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  key: Key('sleep-history-delete-$index'),
                  onPressed: () => _deleteLog(log),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep history'),
        actions: [
          const VoiceAssistanceButton(
            text:
                'Sleep history. Review your saved sleep records. Each record has options to edit or delete it.',
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<SleepLog>>(
          future: _logs,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Sleep history could not be loaded.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {
                          setState(() {
                            _logs = _storage.load();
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
            final logs = snapshot.data!;
            if (logs.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.nights_stay_outlined,
                        size: 56,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No sleep records yet',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your saved sleep records will appear here.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: logs.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) =>
                  _buildLogCard(logs[index], index),
            );
          },
        ),
      ),
    );
  }
}
