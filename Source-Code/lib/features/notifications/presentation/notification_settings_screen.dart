import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sleep_pilot/core/accessibility/voice_assistance_button.dart';

import '../data/reminder_settings_storage.dart';
import '../data/sleep_notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key, this.scheduler});

  final SleepReminderScheduler? scheduler;

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  final _storage = ReminderSettingsStorage();
  late final SleepReminderScheduler _notificationService;
  late Future<SleepReminderSettings> _settingsFuture;
  SleepReminderSettings? _settings;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _notificationService =
        widget.scheduler ?? SleepNotificationService.instance;
    _settingsFuture = _loadSettings();
  }

  Future<SleepReminderSettings> _loadSettings() async {
    final settings = await _storage.load();
    _settings = settings;
    return settings;
  }

  Future<void> _updateSettings(
    SleepReminderSettings updated, {
    required bool requestPermission,
  }) async {
    final previous = _settings;
    if (previous == null || _isUpdating) return;

    setState(() => _isUpdating = true);
    try {
      await _notificationService.initialize();
      if (requestPermission &&
          !await _notificationService.requestPermission()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Notifications are not allowed. Enable them in Android settings to receive reminders.',
              ),
            ),
          );
        }
        return;
      }

      try {
        await _notificationService.applySettings(updated);
        await _storage.save(updated);
      } on PlatformException {
        await _notificationService.applySettings(previous);
        rethrow;
      } on StateError {
        await _notificationService.applySettings(previous);
        rethrow;
      }

      if (mounted) setState(() => _settings = updated);
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(
          'Could not update reminders: ${error.message ?? error.code}',
        );
      }
    } on StateError catch (error) {
      if (mounted) _showError(error.message.toString());
    } on UnsupportedError catch (error) {
      if (mounted) _showError(error.message ?? 'Reminders are unavailable.');
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _chooseTime({
    required ReminderTime initialTime,
    required SleepReminderSettings Function(
      SleepReminderSettings settings,
      ReminderTime time,
    )
    updateTime,
    required bool requestPermission,
  }) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: initialTime.hour,
        minute: initialTime.minute,
      ),
      helpText: 'Choose reminder time',
    );
    if (selected == null || !mounted || _settings == null) return;

    final updated = updateTime(
      _settings!,
      ReminderTime(hour: selected.hour, minute: selected.minute),
    );
    await _updateSettings(updated, requestPermission: requestPermission);
  }

  String _formatTime(BuildContext context, ReminderTime time) {
    return TimeOfDay(hour: time.hour, minute: time.minute).format(context);
  }

  Widget _reminderCard({
    required String keyName,
    required String title,
    required String description,
    required ReminderTime time,
    required bool enabled,
    required ValueChanged<bool> onToggle,
    required VoidCallback onChooseTime,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            SwitchListTile(
              key: Key('notification-$keyName-toggle'),
              value: enabled,
              onChanged: _isUpdating ? null : onToggle,
              title: Text(title, style: theme.textTheme.titleMedium),
              subtitle: Text(
                description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 12, bottom: 8),
                child: TextButton.icon(
                  key: Key('notification-$keyName-time'),
                  onPressed: _isUpdating ? null : onChooseTime,
                  icon: const Icon(Icons.schedule_rounded),
                  label: Text(_formatTime(context, time)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettings(SleepReminderSettings settings) {
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        Text(
          'Gentle reminders, on your schedule.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Choose which reminders you would like to receive. All are off until you turn them on.',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        _reminderCard(
          keyName: 'bedtime',
          title: 'Bedtime reminder',
          description: 'A gentle nudge to begin winding down.',
          time: settings.bedtime,
          enabled: settings.bedtimeEnabled,
          onToggle: (enabled) => _updateSettings(
            settings.copyWith(bedtimeEnabled: enabled),
            requestPermission: enabled,
          ),
          onChooseTime: () => _chooseTime(
            initialTime: settings.bedtime,
            updateTime: (settings, time) => settings.copyWith(bedtime: time),
            requestPermission: settings.bedtimeEnabled,
          ),
        ),
        _reminderCard(
          keyName: 'wake-up',
          title: 'Wake-up reminder',
          description: 'A friendly start to your morning.',
          time: settings.wakeUp,
          enabled: settings.wakeUpEnabled,
          onToggle: (enabled) => _updateSettings(
            settings.copyWith(wakeUpEnabled: enabled),
            requestPermission: enabled,
          ),
          onChooseTime: () => _chooseTime(
            initialTime: settings.wakeUp,
            updateTime: (settings, time) => settings.copyWith(wakeUp: time),
            requestPermission: settings.wakeUpEnabled,
          ),
        ),
        _reminderCard(
          keyName: 'daily-tip',
          title: 'Daily sleep tip',
          description: 'A daily notification to visit your tip of the day.',
          time: settings.dailyTip,
          enabled: settings.dailyTipEnabled,
          onToggle: (enabled) => _updateSettings(
            settings.copyWith(dailyTipEnabled: enabled),
            requestPermission: enabled,
          ),
          onChooseTime: () => _chooseTime(
            initialTime: settings.dailyTip,
            updateTime: (settings, time) => settings.copyWith(dailyTip: time),
            requestPermission: settings.dailyTipEnabled,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Android may deliver reminders a little later to save battery. Notification permission is requested only when you turn a reminder on.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          const VoiceAssistanceButton(
            text:
                'Notification settings. Turn on bedtime, wake-up, or daily sleep tip reminders, then choose the time for each.',
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<SleepReminderSettings>(
          future: _settingsFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Notification settings could not be loaded.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {
                          setState(() {
                            _settingsFuture = _loadSettings();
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

            final settings = _settings ?? snapshot.data!;
            if (!_notificationService.isSupported) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Scheduled reminders are currently available on Android.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              );
            }
            return _buildSettings(settings);
          },
        ),
      ),
    );
  }
}
