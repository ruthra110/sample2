import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';
import 'package:sleep_pilot/app.dart';

void main() {
  testWidgets('Sleep Pilot home screen renders', (tester) async {
    await tester.pumpWidget(const SleepPilotApp());
    expect(find.text('Sleep Pilot'), findsOneWidget);
    expect(find.text('Rest well,\nfeel your best.'), findsOneWidget);
    expect(find.text('Your sleep journey starts here'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Keep a steady routine'), findsOneWidget);
    expect(find.text('Wind down gently'), findsOneWidget);
  });
}
