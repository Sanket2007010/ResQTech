import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:emergency_alert_app/main.dart';

void main() {
  testWidgets(
    'records a simulation without sending any alert',
    (tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.text('Demonstration only'), findsOneWidget);

      await tester.tap(find.text('Simulate alert'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();

      expect(
        find.text('Simulation — not dispatched'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Delete simulation'));
      await tester.pumpAndSettle();

      expect(
        find.text('No simulation records yet.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('quiz scores answers locally', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Learning'));
    await tester.pumpAndSettle();

    final option = find.text('Drop, Cover, Hold');

    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pumpAndSettle();

    final checkButton = find.text('Check answer');

    await tester.ensureVisible(checkButton);
    await tester.pumpAndSettle();
    await tester.tap(checkButton);
    await tester.pumpAndSettle();

    expect(find.text('Correct — 100%'), findsOneWidget);
  });
}