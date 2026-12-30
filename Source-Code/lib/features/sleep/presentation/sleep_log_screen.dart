import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sleep_pilot/core/accessibility/voice_assistance_button.dart';

import '../data/sleep_log_storage.dart';

class SleepLogScreen extends StatefulWidget {
  const SleepLogScreen({super.key, this.existingLog});

  final SleepLog? existingLog;

  @override
  State<SleepLogScreen> createState() => _SleepLogScreenState();
}

class _SleepLogScreenState extends State<SleepLogScreen> {
  final _storage = SleepLogStorage();
  final _formKey = GlobalKey<FormState>();
  final _disturbanceController = TextEditingController(text: '0');
  final _disturbanceNotesController = TextEditingController();
  final Set<String> _selectedDisturbances = {};

  DateTime _wakeUpDate = DateUtils.dateOnly(DateTime.now());
  TimeOfDay _selectedBedtime = const TimeOfDay(hour: 22, minute: 30);
  TimeOfDay _selectedWakeUp = const TimeOfDay(hour: 6, minute: 30);
  bool _isSaving = false;
  String? _durationError;

  @override
  void initState() {
    super.initState();
    final log = widget.existingLog;
    if (log != null) {
      _wakeUpDate = DateUtils.dateOnly(log.wakeUp);
      _selectedBedtime = TimeOfDay.fromDateTime(log.bedtime);
      _selectedWakeUp = TimeOfDay.fromDateTime(log.wakeUp);
      _disturbanceController.text = log.disturbanceCount.toString();
      _selectedDisturbances.addAll(log.disturbanceTypes);
      _disturbanceNotesController.text = log.disturbanceNotes;
    }
  }

  DateTime _dateAtTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _chooseDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _wakeUpDate,
      firstDate: DateTime(2000),
      lastDate: DateUtils.dateOnly(DateTime.now()),
      helpText: 'Choose wake-up date',
    );
    if (selectedDate != null) {
      setState(() => _wakeUpDate = DateUtils.dateOnly(selectedDate));
    }
  }

  Future<void> _chooseTime({
    required TimeOfDay initialTime,
    required ValueChanged<TimeOfDay> onSelected,
    required String helpText,
  }) async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: helpText,
    );
    if (selectedTime != null) {
      setState(() {
        onSelected(selectedTime);
        _durationError = null;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveLog() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    var bedtime = _dateAtTime(_wakeUpDate, _selectedBedtime);
    final wakeUp = _dateAtTime(_wakeUpDate, _selectedWakeUp);
    if (!bedtime.isBefore(wakeUp)) {
      bedtime = bedtime.subtract(const Duration(days: 1));
    }

    if (wakeUp.difference(bedtime) >= const Duration(days: 1)) {
      setState(() {
        _durationError = 'Choose a sleep period shorter than 24 hours.';
      });
      return;
    }

    setState(() => _isSaving = true);
    try {
      final updatedLog = SleepLog(
        bedtime: bedtime,
        wakeUp: wakeUp,
        disturbanceCount: int.parse(_disturbanceController.text),
        disturbanceTypes: _selectedDisturbances.toList(),
        disturbanceNotes: _disturbanceNotesController.text.trim(),
      );
      final originalLog = widget.existingLog;
      if (originalLog == null) {
        await _storage.save(updatedLog);
      } else {
        await _storage.update(originalLog, updatedLog);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(
          'Could not save your sleep log: ${error.message ?? error.code}',
        );
      }
    } on StateError catch (error) {
      if (mounted) _showError(error.message.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _timePickerCard({
    required String label,
    required TimeOfDay time,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: colors.primary, size: 28),
              const SizedBox(height: 12),
              Text(label, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(time.format(context), style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Tap to change',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingLog == null ? 'Log sleep' : 'Edit sleep'),
        actions: [
          VoiceAssistanceButton(
            text:
                '${widget.existingLog == null ? 'Log sleep' : 'Edit sleep'}. Choose a wake-up date, bedtime, wake-up time, and record any nighttime wakings or disturbances. Save when finished.',
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.existingLog == null
                          ? 'How did you sleep?'
                          : 'Update your sleep record',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Enter your bedtime and wake-up time. The date is the morning you woke up.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 28),
                    OutlinedButton.icon(
                      key: const Key('sleep-log-date'),
                      onPressed: _chooseDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        'Wake-up date: ${MaterialLocalizations.of(context).formatMediumDate(_wakeUpDate)}',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _timePickerCard(
                            label: 'Bedtime',
                            time: _selectedBedtime,
                            icon: Icons.bedtime_rounded,
                            onTap: () => _chooseTime(
                              initialTime: _selectedBedtime,
                              onSelected: (time) => _selectedBedtime = time,
                              helpText: 'Choose bedtime',
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _timePickerCard(
                            label: 'Wake-up',
                            time: _selectedWakeUp,
                            icon: Icons.wb_sunny_outlined,
                            onTap: () => _chooseTime(
                              initialTime: _selectedWakeUp,
                              onSelected: (time) => _selectedWakeUp = time,
                              helpText: 'Choose wake-up time',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const Key('sleep-log-disturbances'),
                      controller: _disturbanceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Times you woke during the night',
                        helperText: 'Enter 0 if you slept through the night.',
                        prefixIcon: Icon(Icons.notifications_active_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final count = int.tryParse(value?.trim() ?? '');
                        if (count == null || count < 0 || count > 99) {
                          return 'Enter a number from 0 to 99.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'What disturbed your sleep?',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select all that apply.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: SleepLog.disturbanceLabels.entries.map((entry) {
                        final selected = _selectedDisturbances.contains(
                          entry.key,
                        );
                        return FilterChip(
                          key: Key('disturbance-${entry.key}'),
                          avatar: Icon(_disturbanceIcon(entry.key), size: 20),
                          label: Text(entry.value),
                          selected: selected,
                          onSelected: (value) {
                            setState(() {
                              if (value) {
                                _selectedDisturbances.add(entry.key);
                              } else {
                                _selectedDisturbances.remove(entry.key);
                                if (entry.key == 'other') {
                                  _disturbanceNotesController.clear();
                                }
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    if (_selectedDisturbances.contains('other')) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const Key('sleep-log-disturbance-notes'),
                        controller: _disturbanceNotesController,
                        maxLength: 200,
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Other disturbance (optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                    if (_durationError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _durationError!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),
                    SizedBox(
                      height: 64,
                      child: FilledButton.icon(
                        key: const Key('sleep-log-save'),
                        onPressed: _isSaving ? null : _saveLog,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _isSaving
                              ? 'Saving'
                              : widget.existingLog == null
                              ? 'Save sleep log'
                              : 'Save changes',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Sleep logs are stored only on this device.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _disturbanceIcon(String type) {
    return switch (type) {
      'night_waking' => Icons.wb_twilight_rounded,
      'noise' => Icons.volume_up_outlined,
      'pain' => Icons.healing_outlined,
      'other' => Icons.more_horiz_rounded,
      _ => Icons.notifications_active_outlined,
    };
  }

  @override
  void dispose() {
    _disturbanceController.dispose();
    _disturbanceNotesController.dispose();
    super.dispose();
  }
}
