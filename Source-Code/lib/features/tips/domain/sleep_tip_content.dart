class SleepTip {
  const SleepTip({required this.title, required this.description});

  final String title;
  final String description;
}

class BedtimeRoutineStep {
  const BedtimeRoutineStep({required this.title, required this.description});

  final String title;
  final String description;
}

class SleepTipContent {
  static const tips = [
    SleepTip(
      title: 'Keep a steady wake-up time',
      description:
          'Try getting up at about the same time each day, including weekends.',
    ),
    SleepTip(
      title: 'Get some morning daylight',
      description: 'Open the curtains or spend a little time outdoors when it is comfortable and safe.',
    ),
    SleepTip(
      title: 'Move during the day',
      description: 'Choose gentle activity that suits your abilities; earlier movement can leave more time to unwind.',
    ),
    SleepTip(
      title: 'Give yourself wind-down time',
      description: 'Set aside a quiet period before bed for reading, music, or another relaxing activity.',
    ),
    SleepTip(
      title: 'Dim the evening lights',
      description: 'Lower bright lights as bedtime approaches to make your evening feel calmer.',
    ),
    SleepTip(
      title: 'Make your bedroom comfortable',
      description: 'Aim for a space that feels quiet, dark, and comfortably cool for you.',
    ),
    SleepTip(
      title: 'Notice how naps affect you',
      description: 'If naps make it harder to sleep at night, try keeping them shorter and earlier in the day.',
    ),
    SleepTip(
      title: 'Be mindful of caffeine',
      description: 'If caffeine affects your sleep, consider avoiding it later in the day.',
    ),
  ];

  static const bedtimeRoutine = [
    BedtimeRoutineStep(
      title: 'Start slowing down',
      description: 'Finish busy tasks and lower bright lights as your bedtime gets closer.',
    ),
    BedtimeRoutineStep(
      title: 'Prepare for tomorrow',
      description: 'Set out anything you need in the morning so it is easier to let the day go.',
    ),
    BedtimeRoutineStep(
      title: 'Choose a quiet activity',
      description: 'Read, listen to gentle music, or try a comfortable stretch in a calm space.',
    ),
    BedtimeRoutineStep(
      title: 'Settle into bed',
      description: 'Keep a bedtime that feels realistic and make your room comfortable for rest.',
    ),
  ];

  static SleepTip tipForDate(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final firstDayOfYear = DateTime(date.year);
    final dayOfYear = day.difference(firstDayOfYear).inDays;
    return tips[dayOfYear % tips.length];
  }
}
