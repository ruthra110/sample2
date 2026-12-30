import 'package:flutter_test/flutter_test.dart';

import 'package:sleep_pilot/app.dart';

void main() {
  testWidgets('Sleep Pilot home screen renders', (tester) async {
    await tester.pumpWidget(const SleepPilotApp());
    expect(find.text('Sleep Pilot'), findsOneWidget);
    expect(find.text('A calmer night starts here'), findsOneWidget);
    expect(find.text('Your sleep journey starts here'), findsOneWidget);
  });
}
