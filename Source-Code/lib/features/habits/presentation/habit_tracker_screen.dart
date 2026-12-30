import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sleep_pilot/core/accessibility/voice_assistance_button.dart';

import '../data/habit_entry_storage.dart';

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({super.key, this.onSaved});

  final VoidCallback? onSaved;

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storage = HabitEntryStorage();
  final _coffeeController = TextEditingController();
  final _exerciseController = TextEditingController();
  final _napController = TextEditingController();
  final _mobileController = TextEditingController();

  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  List<HabitEntry> _entries = [];
  late Future<List<HabitEntry>> _entriesFuture;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _entriesFuture = _loadEntries();
  }

  Future<List<HabitEntry>> _loadEntries() async {
    final entries = await _storage.load();
    if (mounted) {
      _entries = entries;
      _populateFields(_entryForDate(_selectedDate));
    }
    return entries;
  }

  HabitEntry? _entryForDate(DateTime date) {
    for (final entry in _entries) {
      if (entry.date.year == date.year &&
          entry.date.month == date.month &&
          entry.date.day == date.day) {
        return entry;
      }
    }
    return null;
  }

  void _populateFields(HabitEntry? entry) {
    _coffeeController.text = entry?.coffeeCups.toString() ?? '0';
    _exerciseController.text = entry?.exerciseMinutes.toString() ?? '0';
    _napController.text = entry?.napMinutes.toString() ?? '0';
    _mobileController.text = entry?.mobileMinutes.toString() ?? '0';
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateUtils.dateOnly(DateTime.now()),
      helpText: 'Choose habit date',
    );
    if (date == null) return;

    setState(() {
      _selectedDate = DateUtils.dateOnly(date);
      _populateFields(_entryForDate(_selectedDate));
    });
  }

  String? _validateNumber(String? value, {required int maximum}) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number < 0 || number > maximum) {
      return 'Enter a number from 0 to $maximum.';
    }
    return null;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveEntry() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final entry = HabitEntry(
      date: _selectedDate,
      coffeeCups: int.parse(_coffeeController.text),
      exerciseMinutes: int.parse(_exerciseController.text),
      napMinutes: int.parse(_napController.text),
      mobileMinutes: int.parse(_mobileController.text),
    );

    setState(() => _isSaving = true);
    try {
      await _storage.save(entry);
      print('habit screen insert returned');
      if (!mounted) return;
      final entries = await _storage.load();
      print('habit screen reload returned');
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _entriesFuture = Future.value(entries);
      });
      widget.onSaved?.call();
      print('habit screen pop');
      Navigator.of(context).pop(true);
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(
          'Could not save your habits: ${error.message ?? error.code}',
        );
      }
    } on StateError catch (error) {
      if (mounted) _showError(error.message.toString());
    } on FormatException catch (error) {
      if (mounted) _showError('Could not read saved habits: ${error.message}');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _habitField({
    required String keyName,
    required String label,
    required String helper,
    required IconData icon,
    required TextEditingController controller,
    required int maximum,
    String suffix = '',
  }) {
    return TextFormField(
      key: Key(keyName),
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        suffixText: suffix,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (value) => _validateNumber(value, maximum: maximum),
    );
  }

  String _formatDate(DateTime date) {
    return MaterialLocalizations.of(context).formatMediumDate(date);
  }

  Widget _recentEntries() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final recent = _entries.take(7).toList();

    if (recent.isEmpty) {
      return Text(
        'Your saved daily entries will appear here.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      );
    }

    return Column(
      children: recent.map((entry) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatDate(entry.date),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 10,
                  children: [
                    _RecentHabitValue(
                      icon: Icons.coffee_outlined,
                      value: '${entry.coffeeCups} cups',
                    ),
                    _RecentHabitValue(
                      icon: Icons.directions_walk_rounded,
                      value: '${entry.exerciseMinutes} min exercise',
                    ),
                    _RecentHabitValue(
                      icon: Icons.bedtime_outlined,
                      value: '${entry.napMinutes} min nap',
                    ),
                    _RecentHabitValue(
                      icon: Icons.phone_android_rounded,
                      value: '${entry.mobileMinutes} min mobile',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  void dispose() {
    _coffeeController.dispose();
    _exerciseController.dispose();
    _napController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit tracker'),
        actions: [
          const VoiceAssistanceButton(
            text: 'Daily habit tracker. Record coffee, exercise, daytime naps, and mobile use for the selected date.',
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<HabitEntry>>(
          future: _entriesFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Habit entries could not be loaded.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {
                          setState(() => _entriesFuture = _loadEntries());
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

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Daily habits',
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'A simple log can help you notice patterns in your rest.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        OutlinedButton.icon(
                          key: const Key('habit-entry-date'),
                          onPressed: _selectDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            'Entry date: ${_formatDate(_selectedDate)}',
                          ),
                        ),
                        const SizedBox(height: 20),
                        _habitField(
                          keyName: 'habit-coffee',
                          label: 'Coffee intake',
                          helper: 'Number of cups (0–30)',
                          icon: Icons.coffee_outlined,
                          controller: _coffeeController,
                          maximum: 30,
                          suffix: 'cups',
                        ),
                        const SizedBox(height: 18),
                        _habitField(
                          keyName: 'habit-exercise',
                          label: 'Exercise',
                          helper: 'Total activity for the day',
                          icon: Icons.directions_walk_rounded,
                          controller: _exerciseController,
                          maximum: 1440,
                          suffix: 'min',
                        ),
                        const SizedBox(height: 18),
                        _habitField(
                          keyName: 'habit-nap',
                          label: 'Daytime naps',
                          helper: 'Total nap time for the day',
                          icon: Icons.bedtime_outlined,
                          controller: _napController,
                          maximum: 1440,
                          suffix: 'min',
                        ),
                        const SizedBox(height: 18),
                        _habitField(
                          keyName: 'habit-mobile',
                          label: 'Mobile usage',
                          helper: 'Total usage for the day',
                          icon: Icons.phone_android_rounded,
                          controller: _mobileController,
                          maximum: 1440,
                          suffix: 'min',
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 64,
                          child: FilledButton.icon(
                            key: const Key('habit-save'),
                            onPressed: _isSaving ? null : _saveEntry,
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
                              _isSaving ? 'Saving' : 'Save daily habits',
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'Recent entries',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 14),
                        _recentEntries(),
                        const SizedBox(height: 20),
                        Text(
                          'Habit entries are stored only on this device.',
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
            );
          },
        ),
      ),
    );
  }
}

class _RecentHabitValue extends StatelessWidget {
  const _RecentHabitValue({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: 6),
        Text(value, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
