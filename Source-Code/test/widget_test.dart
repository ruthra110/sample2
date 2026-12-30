import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';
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
    await openWelcomePage(tester);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Rest well,\nfeel your best.'), findsOneWidget);
    expect(find.text('Your sleep journey starts here'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Keep a steady routine'), findsOneWidget);
    expect(find.text('Wind down gently'), findsOneWidget);
  });

  testWidgets('Log in opens an honest login form preview', (tester) async {
    await openWelcomePage(tester);
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(
      find.text(
        'Account sign-in is not connected yet. Your details will not be sent.',
      ),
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
