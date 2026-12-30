import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sleep_pilot/app.dart';
import 'package:sleep_pilot/core/accessibility/accessibility_preferences.dart';
import 'package:sleep_pilot/core/data/app_database.dart';
import 'package:sleep_pilot/core/theme/app_theme.dart';
import 'package:sleep_pilot/features/habits/data/habit_entry_storage.dart';
import 'package:sleep_pilot/features/notifications/data/reminder_settings_storage.dart';
import 'package:sleep_pilot/features/notifications/data/sleep_notification_service.dart';
import 'package:sleep_pilot/features/notifications/presentation/notification_settings_screen.dart';
import 'package:sleep_pilot/features/sleep/data/sleep_log_storage.dart';
import 'package:sleep_pilot/features/tips/domain/sleep_tip_content.dart';

class _FakeSleepReminderScheduler implements SleepReminderScheduler {
  _FakeSleepReminderScheduler({this.permissionGranted = true});

  final bool permissionGranted;
  SleepReminderSettings? appliedSettings;
  int permissionRequests = 0;

  @override
  bool get isSupported => true;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<void> applySettings(SleepReminderSettings settings) async {
    appliedSettings = settings;
  }
}

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  final databasePath = path.join(
    Directory.systemTemp.path,
    'sleep_pilot_widget_${DateTime.now().microsecondsSinceEpoch}.db',
  );

  var databaseConfigured = false;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    if (!databaseConfigured) {
      await AppDatabase.useFactoryForTesting(
        factory: databaseFactoryFfi,
        path: databasePath,
      );
      databaseConfigured = true;
    }
    final database = await AppDatabase.instance.database;
    await database.delete('user_profile');
    await database.delete('sleep_logs');
    await database.delete('habit_entries');
  });

  tearDownAll(() async {
    await AppDatabase.instance.close();
    await databaseFactoryFfi.deleteDatabase(databasePath);
  });

  Future<void> openWelcomePage(WidgetTester tester) async {
    await tester.pumpWidget(const SleepPilotApp());
    expect(find.text('Sleep Pilot'), findsOneWidget);
    expect(find.text('A GENTLER WAY TO SLEEP'), findsOneWidget);
    expect(find.text('Restful nights. Brighter days.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Sleep Pilot'), findsOneWidget);
  }

  Future<void> openHomePage(WidgetTester tester) async {
    await tester.tap(find.text('Get started'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future.wait([SleepLogStorage().load(), HabitEntryStorage().load()]);
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> waitForWidget(WidgetTester tester, Finder finder) async {
    for (var attempt = 0; attempt < 30; attempt++) {
      if (finder.evaluate().isNotEmpty) return;
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump(const Duration(milliseconds: 50));
    }
    throw StateError('Expected screen content did not appear.');
  }

  Future<void> pumpAfterDatabaseSave(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
  }

  Future<void> reveal(WidgetTester tester, Finder target) async {
    final scrollable = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(target, 250, scrollable: scrollable);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();

    final rect = tester.getRect(target);
    final viewportHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio - 80;
    final adjustment = rect.bottom > viewportHeight
        ? rect.bottom - viewportHeight + 16
        : rect.top < 80
        ? rect.top - 80
        : 0.0;
    if (adjustment != 0) {
      await tester.drag(scrollable, Offset(0, -adjustment));
      await tester.pumpAndSettle();
    }
  }

  Future<void> centerForTap(WidgetTester tester, Finder target) async {
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(target, 250, scrollable: scrollable);
    await tester.pumpAndSettle();

    final state = tester.state<ScrollableState>(scrollable);
    final rect = tester.getRect(target);
    final desiredY =
        tester.view.physicalSize.height / tester.view.devicePixelRatio / 2;
    final position = state.position;
    position.jumpTo(
      (position.pixels + rect.center.dy - desiredY)
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble(),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Get started opens the home screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await openWelcomePage(tester);
    await openHomePage(tester);
    expect(find.text('Rest well,\nfeel your best.'), findsOneWidget);
    expect(find.text('Sleep duration'), findsOneWidget);
    expect(find.text('Not logged'), findsOneWidget);
    expect(find.text('Bedtime'), findsOneWidget);
    expect(find.text('Wake-up'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Weekly progress'), 250);
    expect(find.text('0 of 7 nights logged'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Today’s habits'), 250);
    await tester.scrollUntilVisible(find.text('Log sleep'), 250);
    await tester.scrollUntilVisible(find.text('Track daily habits'), 250);
    await tester.scrollUntilVisible(find.text('View profile'), 250);
    expect(find.text('View profile'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Notifications'), 250);
    expect(find.text('Notifications'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Wind down gently'), 250);
    expect(find.text('Keep a steady routine'), findsOneWidget);
    expect(find.text('Wind down gently'), findsOneWidget);
  });

  testWidgets('Daily habits can be saved and shown on the dashboard', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await openWelcomePage(tester);
    await openHomePage(tester);

    final habitsAction = find.text('Track daily habits');
    await centerForTap(tester, habitsAction);
    await tester.tap(habitsAction);
    await waitForWidget(tester, find.text('Daily habits'));
    expect(find.text('Daily habits'), findsOneWidget);

    final habitDate = find.byKey(const Key('habit-entry-date'));
    await tester.ensureVisible(habitDate);
    await tester.tap(habitDate);
    await tester.pumpAndSettle();
    expect(find.text('Choose habit date'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    for (final entry in {
      'habit-coffee': '2',
      'habit-exercise': '30',
      'habit-nap': '45',
      'habit-mobile': '180',
    }.entries) {
      final field = find.byKey(Key(entry.key));
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.enterText(field, entry.value);
      await tester.pumpAndSettle();
    }
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('habit-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('habit-save')));
    await pumpAfterDatabaseSave(tester);

    final homeScrollable = find.byType(Scrollable).first;
    final homePosition = tester.state<ScrollableState>(homeScrollable).position;
    homePosition.jumpTo(0);
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Today’s habits'),
      250,
      scrollable: homeScrollable,
    );
    await waitForWidget(tester, find.text('2 cups'));

    final coffeeSummary = find.text('2 cups').first;
    await tester.ensureVisible(coffeeSummary);
    await tester.pump();
    expect(find.text('2 cups'), findsAtLeastNWidgets(1));
    expect(find.text('30 min'), findsOneWidget);
    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('3h'), findsOneWidget);

    await centerForTap(tester, habitsAction);
    await tester.tap(habitsAction);
    await waitForWidget(tester, find.text('Daily habits'));
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('habit-coffee')))
          .controller
          ?.text,
      '2',
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('habit-mobile')))
          .controller
          ?.text,
      '180',
    );
  });

  testWidgets('Logging sleep updates dashboard and weekly progress', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await openWelcomePage(tester);
    await openHomePage(tester);

    final logSleepAction = find.text('Log sleep');
    await tester.scrollUntilVisible(logSleepAction, 250);
    await tester.ensureVisible(logSleepAction);
    await tester.tap(logSleepAction);
    await tester.pumpAndSettle();
    expect(find.text('How did you sleep?'), findsOneWidget);
    expect(find.textContaining('Wake-up date:'), findsOneWidget);
    final wakeUpDate = find.byKey(const Key('sleep-log-date'));
    await tester.ensureVisible(wakeUpDate);
    await tester.tap(wakeUpDate);
    await tester.pumpAndSettle();
    expect(find.text('Choose wake-up date'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    for (final (label, title) in [
      ('Bedtime', 'Choose bedtime'),
      ('Wake-up', 'Choose wake-up time'),
    ]) {
      final timeButton = find.text(label);
      await tester.ensureVisible(timeButton);
      await tester.tap(timeButton);
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.byKey(const Key('sleep-log-disturbances')));
    expect(find.text('Times you woke during the night'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('sleep-log-disturbances')),
      '2',
    );
    for (final type in ['noise', 'pain', 'other']) {
      final chip = find.byKey(Key('disturbance-$type'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(
      find.byKey(const Key('sleep-log-disturbance-notes')),
    );
    await tester.enterText(
      find.byKey(const Key('sleep-log-disturbance-notes')),
      'Room was too warm',
    );

    await tester.ensureVisible(find.byKey(const Key('sleep-log-save')));
    await tester.tap(find.byKey(const Key('sleep-log-save')));
    await pumpAfterDatabaseSave(tester);
    final homeScrollable = find.byType(Scrollable).first;
    tester.state<ScrollableState>(homeScrollable).position.jumpTo(0);
    await tester.pump();
    await waitForWidget(tester, find.text('8h 0m'));
    for (var attempt = 0; attempt < 10; attempt++) {
      if (find.text('2 night wakings').evaluate().isNotEmpty) break;
      await tester.drag(homeScrollable, const Offset(0, -250));
      await tester.pump();
    }
    expect(find.text('8h 0m'), findsOneWidget);
    expect(find.text('10:30 PM').first, findsOneWidget);
    expect(find.text('6:30 AM').first, findsOneWidget);
    expect(find.text('2 night wakings'), findsOneWidget);
    expect(find.text('Noise, Pain, Other'), findsOneWidget);
    expect(find.text('Room was too warm').first, findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('1 of 7 nights logged'),
      250,
      scrollable: homeScrollable,
    );
    expect(find.text('1 of 7 nights logged'), findsOneWidget);
    expect(find.text('Average this week: 8h 0m'), findsOneWidget);
    expect(find.text('2 nighttime awakenings this week'), findsOneWidget);
  });

  testWidgets('Sleep history entries can be edited and deleted', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = SleepLogStorage();
    final wakeUpDate = DateTime.now().subtract(const Duration(days: 2));
    final wakeUp = DateTime(
      wakeUpDate.year,
      wakeUpDate.month,
      wakeUpDate.day,
      6,
    );
    await tester.runAsync(() async {
      await storage.save(
        SleepLog(
          bedtime: wakeUp.subtract(const Duration(hours: 7)),
          wakeUp: wakeUp,
          disturbanceCount: 1,
          disturbanceTypes: const ['noise'],
        ),
      );
    });

    await openWelcomePage(tester);
    await openHomePage(tester);
    final sleepHistoryAction = find.text('Sleep history');
    await tester.scrollUntilVisible(sleepHistoryAction, 250);
    await tester.ensureVisible(sleepHistoryAction);
    await tester.tap(sleepHistoryAction);
    await waitForWidget(tester, find.text('7h 0m of sleep'));

    expect(find.text('7h 0m of sleep'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sleep-history-edit-0')));
    await tester.pumpAndSettle();
    expect(find.text('Update your sleep record'), findsOneWidget);
    final awakenings = find.byKey(const Key('sleep-log-disturbances'));
    await tester.ensureVisible(awakenings);
    await tester.enterText(awakenings, '3');
    final saveChanges = find.byKey(const Key('sleep-log-save'));
    await tester.ensureVisible(saveChanges);
    await tester.tap(saveChanges);
    await pumpAfterDatabaseSave(tester);
    expect(find.text('3 night wakings'), findsOneWidget);
    final updatedDisturbanceCount = await tester.runAsync(
      () async => (await storage.load()).single.disturbanceCount,
    );
    expect(updatedDisturbanceCount, 3);

    await tester.tap(find.byKey(const Key('sleep-history-delete-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('3 night wakings'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sleep-history-delete-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sleep-history-confirm-delete')));
    await pumpAfterDatabaseSave(tester);
    expect(find.text('No sleep records yet'), findsOneWidget);
    final deletedLogs = await tester.runAsync(storage.load);
    expect(deletedLogs, isEmpty);
  });

  testWidgets(
    'Weekly report charts sleep duration and schedule for seven days',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = SleepLogStorage();
      final now = DateTime.now();
      final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
      await tester.runAsync(() async {
        for (final (dayOffset, hours) in [(0, 8), (1, 7)]) {
          final wakeUp = DateTime(
            monday.year,
            monday.month,
            monday.day + dayOffset,
            6,
            30,
          );
          await storage.save(
            SleepLog(
              bedtime: wakeUp.subtract(Duration(hours: hours)),
              wakeUp: wakeUp,
            ),
          );
        }
      });

      await openWelcomePage(tester);
      await openHomePage(tester);
      final weeklyReport = find.byKey(const Key('home-weekly-report'));
      await tester.scrollUntilVisible(weeklyReport, 250);
      await tester.ensureVisible(weeklyReport);
      await tester.pumpAndSettle();
      await tester.tap(weeklyReport);
      await tester.pumpAndSettle();

      expect(find.text('Your sleep this week'), findsOneWidget);
      expect(find.text('2 of 7'), findsOneWidget);
      expect(find.text('7h 30m'), findsOneWidget);
      expect(find.text('Sleep duration'), findsOneWidget);
      for (var index = 0; index < 7; index++) {
        expect(find.byKey(Key('weekly-report-bar-$index')), findsOneWidget);
      }
      await tester.scrollUntilVisible(find.text('Sleep schedule'), 250);
      expect(find.text('Sleep schedule'), findsOneWidget);
      for (var index = 0; index < 7; index++) {
        expect(
          find.byKey(Key('weekly-report-schedule-$index')),
          findsOneWidget,
        );
      }
    },
  );

  testWidgets('Sleep insights identify recorded sleep and habit patterns', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final sleepStorage = SleepLogStorage();
    final habitStorage = HabitEntryStorage();
    final today = DateTime.now();
    await tester.runAsync(() async {
      for (var index = 0; index < 3; index++) {
        final wakeUpDate = DateTime(today.year, today.month, today.day - index);
        final bedtime = DateTime(
          wakeUpDate.year,
          wakeUpDate.month,
          wakeUpDate.day - 1,
          21 + index * 2,
        );
        final wakeUp = bedtime.add(const Duration(hours: 6));
        await sleepStorage.save(SleepLog(bedtime: bedtime, wakeUp: wakeUp));
        await habitStorage.save(
          HabitEntry(
            date: wakeUpDate,
            coffeeCups: 3,
            exerciseMinutes: 10,
            napMinutes: 45,
            mobileMinutes: 250,
          ),
        );
      }
    });

    await openWelcomePage(tester);
    await openHomePage(tester);
    final sleepInsights = find.byKey(const Key('home-sleep-insights'));
    await tester.scrollUntilVisible(sleepInsights, 250);
    await tester.ensureVisible(sleepInsights);
    await tester.pumpAndSettle();
    await tester.tap(sleepInsights);
    await waitForWidget(tester, find.text('Patterns to review'));

    final insightsScrollable = find.byType(Scrollable).last;
    expect(find.text('Patterns to review'), findsOneWidget);
    expect(find.text('Sleep duration'), findsOneWidget);
    expect(find.text('Bedtime regularity'), findsOneWidget);
    final wakeUpRegularity = find.text('Wake-up regularity');
    await tester.scrollUntilVisible(
      wakeUpRegularity,
      250,
      scrollable: insightsScrollable,
    );
    await tester.ensureVisible(wakeUpRegularity);
    expect(find.text('Wake-up regularity'), findsOneWidget);
    for (final title in ['Coffee', 'Exercise', 'Daytime naps', 'Mobile use']) {
      await tester.scrollUntilVisible(
        find.text(title),
        250,
        scrollable: insightsScrollable,
      );
      expect(find.text(title), findsOneWidget);
      expect(
        find.textContaining('3 of 3 tracked days'),
        findsAtLeastNWidgets(1),
      );
    }
    await tester.scrollUntilVisible(
      find.textContaining('not clinical cutoffs'),
      250,
      scrollable: insightsScrollable,
    );
    expect(
      find.textContaining('Coffee and mobile-use timing are not recorded.'),
      findsOneWidget,
    );
  });

  testWidgets('Sleep tips show a daily tip and bedtime routine', (
    tester,
  ) async {
    final today = DateTime.now();
    final firstDayTip = SleepTipContent.tipForDate(DateTime(2026));
    final secondDayTip = SleepTipContent.tipForDate(DateTime(2026, 1, 2));
    expect(firstDayTip.title, isNot(secondDayTip.title));

    await openWelcomePage(tester);
    await openHomePage(tester);
    final sleepTips = find.byKey(const Key('home-sleep-tips'));
    await tester.scrollUntilVisible(sleepTips, 250);
    await tester.ensureVisible(sleepTips);
    await tester.tap(sleepTips);
    await tester.pumpAndSettle();

    expect(find.text('Tip of the day'), findsOneWidget);
    expect(find.text(SleepTipContent.tipForDate(today).title), findsOneWidget);
    final routineTitle = find.text('A gentle bedtime routine');
    await tester.scrollUntilVisible(routineTitle, 250);
    await tester.ensureVisible(routineTitle);
    expect(find.text('A gentle bedtime routine'), findsOneWidget);
    for (final step in SleepTipContent.bedtimeRoutine) {
      await tester.scrollUntilVisible(find.text(step.title), 250);
      expect(find.text(step.title), findsOneWidget);
    }
    await tester.scrollUntilVisible(
      find.textContaining('not medical advice'),
      250,
    );
    expect(find.textContaining('not medical advice'), findsOneWidget);
  });

  testWidgets(
    'Notification reminders are off and use the selected default times',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final settings = await ReminderSettingsStorage().load();
      expect(settings.bedtimeEnabled, isFalse);
      expect(settings.wakeUpEnabled, isFalse);
      expect(settings.dailyTipEnabled, isFalse);

      final scheduler = _FakeSleepReminderScheduler();
      final accessibility = AccessibilityPreferencesController();
      await accessibility.load();
      await tester.pumpWidget(
        AccessibilityPreferencesScope(
          controller: accessibility,
          child: MaterialApp(
            home: NotificationSettingsScreen(scheduler: scheduler),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('9:30 PM'), findsOneWidget);
      expect(find.text('6:30 AM'), findsOneWidget);
      expect(find.text('9:00 AM'), findsOneWidget);
      for (final (name, initialTime) in [
        ('bedtime', '9:30 PM'),
        ('wake-up', '6:30 AM'),
        ('daily-tip', '9:00 AM'),
      ]) {
        final timeButton = find.byKey(Key('notification-$name-time'));
        await tester.ensureVisible(timeButton);
        await tester.tap(timeButton);
        await tester.pumpAndSettle();
        expect(find.text('Choose reminder time'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(find.text(initialTime), findsOneWidget);
      }
      for (final name in ['bedtime', 'wake-up', 'daily-tip']) {
        expect(
          tester
              .widget<SwitchListTile>(
                find.byKey(Key('notification-$name-toggle')),
              )
              .value,
          isFalse,
        );
      }

      await tester.tap(find.byKey(const Key('notification-bedtime-toggle')));
      await tester.pumpAndSettle();
      expect(scheduler.permissionRequests, 1);
      expect(scheduler.appliedSettings?.bedtimeEnabled, isTrue);
      expect((await ReminderSettingsStorage().load()).bedtimeEnabled, isTrue);

      for (final name in ['wake-up', 'daily-tip']) {
        await tester.tap(find.byKey(Key('notification-$name-toggle')));
        await tester.pumpAndSettle();
      }
      expect(scheduler.permissionRequests, 3);
      final enabledSettings = await ReminderSettingsStorage().load();
      expect(enabledSettings.wakeUpEnabled, isTrue);
      expect(enabledSettings.dailyTipEnabled, isTrue);

      for (final name in ['bedtime', 'wake-up', 'daily-tip']) {
        await tester.tap(find.byKey(Key('notification-$name-toggle')));
        await tester.pumpAndSettle();
      }
      final disabledSettings = await ReminderSettingsStorage().load();
      expect(disabledSettings.bedtimeEnabled, isFalse);
      expect(disabledSettings.wakeUpEnabled, isFalse);
      expect(disabledSettings.dailyTipEnabled, isFalse);
    },
  );

  testWidgets('Denied notification permission leaves reminder disabled', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final scheduler = _FakeSleepReminderScheduler(permissionGranted: false);
    final accessibility = AccessibilityPreferencesController();
    await accessibility.load();
    await tester.pumpWidget(
      AccessibilityPreferencesScope(
        controller: accessibility,
        child: MaterialApp(
          home: NotificationSettingsScreen(scheduler: scheduler),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('notification-bedtime-toggle')));
    await tester.pumpAndSettle();

    expect(scheduler.appliedSettings, isNull);
    expect((await ReminderSettingsStorage().load()).bedtimeEnabled, isFalse);
    expect(
      find.textContaining('Notifications are not allowed'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Accessibility settings update global display and voice options',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await openWelcomePage(tester);
      await openHomePage(tester);

      await tester.tap(find.byKey(const Key('home-accessibility-appbar')));
      await tester.pumpAndSettle();
      expect(find.text('Make Sleep Pilot easier to use'), findsOneWidget);

      final settingsStorage = AccessibilityPreferencesStorage();
      expect((await settingsStorage.load()).textScaleFactor, 1.25);
      final settingsList = find.byType(ListView).last;
      final textSizeChoice = find.byKey(
        const Key('accessibility-text-scale-1.0'),
      );
      await tester.drag(settingsList, const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.ensureVisible(textSizeChoice);
      await tester.tap(textSizeChoice);
      await tester.pumpAndSettle();
      expect((await settingsStorage.load()).textScaleFactor, 1.0);
      expect(
        MediaQuery.textScalerOf(tester.element(find.text('Accessibility')))
            .scale(14),
        closeTo(14, 0.1),
      );

      final contrastSwitch = find.byKey(
        const Key('accessibility-high-contrast'),
      );
      await tester.drag(settingsList, const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.ensureVisible(contrastSwitch);
      expect(tester.widget<SwitchListTile>(contrastSwitch).value, isFalse);
      final voiceSwitch = find.byKey(
        const Key('accessibility-voice-assistance'),
      );
      await tester.drag(settingsList, const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.ensureVisible(voiceSwitch);
      expect(tester.widget<SwitchListTile>(voiceSwitch).value, isTrue);

      await tester.ensureVisible(contrastSwitch);
      await tester.tap(contrastSwitch);
      await tester.pumpAndSettle();
      expect((await settingsStorage.load()).highContrast, isTrue);
      expect(
        tester
            .widget<MaterialApp>(find.byType(MaterialApp))
            .theme!
            .colorScheme
            .primary,
        AppTheme.highContrastLight.colorScheme.primary,
      );
      expect(find.byTooltip('Read this screen aloud'), findsOneWidget);

      await tester.ensureVisible(voiceSwitch);
      await tester.tap(voiceSwitch);
      await tester.pumpAndSettle();
      expect((await settingsStorage.load()).voiceAssistanceEnabled, isFalse);
      expect(find.byTooltip('Read this screen aloud'), findsNothing);
    },
  );

  testWidgets('Profile details can be edited and saved locally', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await openWelcomePage(tester);
    await openHomePage(tester);
    await tester.tap(find.byTooltip('Profile'));
    await waitForWidget(tester, find.text('Your profile'));

    expect(find.text('Your profile'), findsOneWidget);
    expect(find.text('Not provided'), findsNWidgets(4));

    const imagePickerChannel = MethodChannel('plugins.flutter.io/image_picker');
    final selectedSources = <int>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      imagePickerChannel,
      (call) async {
        expect(call.method, 'pickImage');
        selectedSources.add(
          (call.arguments as Map<Object?, Object?>)['source']! as int,
        );
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        imagePickerChannel,
        null,
      );
    });
    for (final source in ['Choose from gallery', 'Take a photo']) {
      await tester.tap(find.byTooltip('Change profile photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(source));
      await tester.pumpAndSettle();
    }
    expect(selectedSources, hasLength(2));
    expect(selectedSources.first, isNot(selectedSources.last));

    final editProfile = find.byKey(const Key('profile-edit'));
    await reveal(tester, editProfile);
    await tester.tap(editProfile);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Not provided'), findsNWidgets(4));

    await reveal(tester, editProfile);
    await tester.tap(editProfile);
    await tester.pumpAndSettle();

    final nameField = find.byKey(const Key('profile-name'));
    await reveal(tester, nameField);
    await tester.enterText(nameField, 'Ruth Example');
    final ageField = find.byKey(const Key('profile-age'));
    await reveal(tester, ageField);
    await tester.enterText(ageField, '72');
    final emailField = find.byKey(const Key('profile-email'));
    await reveal(tester, emailField);
    await tester.enterText(emailField, 'ruth@example.com');
    final phoneField = find.byKey(const Key('profile-phone'));
    await reveal(tester, phoneField);
    await tester.enterText(phoneField, '+1 (555) 234-5678');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('profile-save')));
    await tester.tap(find.byKey(const Key('profile-save')));
    await pumpAfterDatabaseSave(tester);

    expect(find.text('Ruth Example'), findsOneWidget);
    expect(find.text('72 years'), findsOneWidget);
    expect(find.text('ruth@example.com'), findsOneWidget);
    expect(find.text('+1 (555) 234-5678'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile'));
    await waitForWidget(tester, find.text('Ruth Example'));
    expect(find.text('Ruth Example'), findsOneWidget);
  });

  testWidgets('Log in opens an honest login form preview', (tester) async {
    await openWelcomePage(tester);
    final loginButton = find.text('Log in');
    await tester.scrollUntilVisible(loginButton, 250);
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    final passwordTextField = find.descendant(
      of: find.byKey(const Key('login-password')),
      matching: find.byType(TextField),
    );
    expect(tester.widget<TextField>(passwordTextField).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(tester.widget<TextField>(passwordTextField).obscureText, isFalse);
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(
      find.text(
        'Authentication is not connected. Your credentials will not be sent or saved.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Forgot password validates email and reports unavailable reset', (
    tester,
  ) async {
    await openWelcomePage(tester);
    final loginButton = find.text('Log in');
    await tester.scrollUntilVisible(loginButton, 250);
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Reset password'), findsOneWidget);
    await tester.tap(find.byKey(const Key('reset-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('reset-email')),
      'ruth@example.com',
    );
    final resetButton = find.byKey(const Key('reset-submit'));
    await reveal(tester, resetButton);
    await tester.tap(resetButton);
    await tester.pumpAndSettle();
    expect(
      find.text('Password reset is not connected. No reset email was sent.'),
      findsOneWidget,
    );
  });

  testWidgets('Registration validates required fields without sending data', (
    tester,
  ) async {
    await openWelcomePage(tester);
    final loginButton = find.text('Log in');
    await tester.scrollUntilVisible(loginButton, 250);
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create an account'));
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Age'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('registration-submit')));
    await tester.tap(find.byKey(const Key('registration-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(find.text('Enter a valid age.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter a valid phone number.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('registration-name')),
      'Ruth Example',
    );
    await tester.enterText(find.byKey(const Key('registration-age')), '72');
    await tester.enterText(
      find.byKey(const Key('registration-email')),
      'ruth@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('registration-phone')),
      '+1 (555) 234-5678',
    );
    await tester.enterText(
      find.byKey(const Key('registration-password')),
      'SafeExample123',
    );
    await tester.ensureVisible(find.byKey(const Key('registration-submit')));
    await tester.tap(find.byKey(const Key('registration-submit')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Account creation is not connected. Your details were not saved or sent.',
      ),
      findsOneWidget,
    );
  });
}
