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
}
