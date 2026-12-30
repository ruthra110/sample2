import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sleep_pilot/app.dart';

void main() {
  Future<void> openWelcomePage(WidgetTester tester) async {
    await tester.pumpWidget(const SleepPilotApp());
    expect(find.text('Sleep Pilot'), findsOneWidget);
    expect(find.text('A GENTLER WAY TO SLEEP'), findsOneWidget);
    expect(find.text('Restful nights. Brighter days.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Sleep Pilot'), findsOneWidget);
  }

  testWidgets('Get started opens the home screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await openWelcomePage(tester);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Rest well,\nfeel your best.'), findsOneWidget);
    expect(find.text('Sleep duration'), findsOneWidget);
    expect(find.text('Not logged'), findsOneWidget);
    expect(find.text('Bedtime'), findsOneWidget);
    expect(find.text('Wake-up'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Weekly progress'), 250);
    expect(find.text('0 of 7 nights logged'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Log sleep'), 250);
    await tester.scrollUntilVisible(find.text('View profile'), 250);
    expect(find.text('View profile'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Wind down gently'), 250);
    expect(find.text('Keep a steady routine'), findsOneWidget);
    expect(find.text('Wind down gently'), findsOneWidget);
  });

  testWidgets('Logging sleep updates dashboard and weekly progress', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await openWelcomePage(tester);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Log sleep'), 250);
    await tester.tap(find.text('Log sleep'));
    await tester.pumpAndSettle();
    expect(find.text('How did you sleep?'), findsOneWidget);
    expect(find.textContaining('Wake-up date:'), findsOneWidget);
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
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Sleep duration'), -250);
    expect(find.text('8h 0m'), findsOneWidget);
    expect(find.text('10:30 PM'), findsOneWidget);
    expect(find.text('6:30 AM'), findsOneWidget);
    expect(find.text('2 night wakings'), findsOneWidget);
    expect(find.text('Noise, Pain, Other'), findsOneWidget);
    expect(find.text('Room was too warm'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('1 of 7 nights logged'), 250);
    expect(find.text('1 of 7 nights logged'), findsOneWidget);
    expect(find.text('Average this week: 8h 0m'), findsOneWidget);
    expect(find.text('2 nighttime awakenings this week'), findsOneWidget);
  });

  testWidgets(
    'Habit tracker saves daily habits locally and updates dashboard',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await openWelcomePage(tester);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Track daily habits'), 250);
      await tester.tap(find.text('Track daily habits'));
      await tester.pumpAndSettle();

      expect(find.text('Daily habits'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('habit-coffee')), '31');
      await tester.ensureVisible(find.byKey(const Key('habit-save')));
      await tester.tap(find.byKey(const Key('habit-save')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a number from 0 to 30.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('habit-coffee')), '2');
      await tester.enterText(find.byKey(const Key('habit-exercise')), '45');
      await tester.enterText(find.byKey(const Key('habit-nap')), '20');
      await tester.enterText(find.byKey(const Key('habit-mobile')), '180');
      await tester.ensureVisible(find.byKey(const Key('habit-save')));
      await tester.tap(find.byKey(const Key('habit-save')));
      await tester.pumpAndSettle();
      expect(find.text('Daily habits saved on this device.'), findsOneWidget);
      expect(find.text('2 cups'), findsOneWidget);
      expect(find.text('45 min exercise'), findsOneWidget);
      expect(find.text('20 min nap'), findsOneWidget);
      expect(find.text('180 min mobile'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Latest habits'), -250);
      expect(find.text('2 cups coffee'), findsOneWidget);
      expect(find.text('45 min exercise'), findsOneWidget);
      expect(find.text('20 min naps'), findsOneWidget);
      expect(find.text('180 min mobile'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Track daily habits'), 250);
      await tester.tap(find.text('Track daily habits'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Recent entries'), 250);
      expect(find.text('2 cups'), findsOneWidget);
      expect(find.text('45 min exercise'), findsOneWidget);
      expect(find.text('20 min nap'), findsOneWidget);
      expect(find.text('180 min mobile'), findsOneWidget);
    },
  );

  testWidgets('Profile details can be edited and saved locally', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await openWelcomePage(tester);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Your profile'), findsOneWidget);
    expect(find.text('Not provided'), findsNWidgets(4));
    await tester.scrollUntilVisible(find.byKey(const Key('profile-edit')), 250);
    await tester.tap(find.byKey(const Key('profile-edit')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('profile-name')),
      'Ruth Example',
    );
    await tester.enterText(find.byKey(const Key('profile-age')), '72');
    await tester.enterText(
      find.byKey(const Key('profile-email')),
      'ruth@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('profile-phone')),
      '+1 (555) 234-5678',
    );
    await tester.ensureVisible(find.byKey(const Key('profile-save')));
    await tester.tap(find.byKey(const Key('profile-save')));
    await tester.pumpAndSettle();

    expect(find.text('Ruth Example'), findsOneWidget);
    expect(find.text('72 years'), findsOneWidget);
    expect(find.text('ruth@example.com'), findsOneWidget);
    expect(find.text('+1 (555) 234-5678'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Ruth Example'), findsOneWidget);
  });

  testWidgets('Log in opens an honest login form preview', (tester) async {
    await openWelcomePage(tester);
    await tester.tap(find.text('Log in'));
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
    await tester.tap(find.text('Log in'));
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
    await tester.tap(find.byKey(const Key('reset-submit')));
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
    await tester.tap(find.text('Log in'));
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
