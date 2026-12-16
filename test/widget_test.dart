import 'test_storage.dart';
import 'package:emergency_alert_app/features/history/history.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:emergency_alert_app/main.dart';

void main() {
  testWidgets('records a simulation without sending any alert', (tester) async {
    await tester.pumpWidget(MyApp(repository: LocalHistory(TestStorage())));
    await tester.pumpAndSettle();

    expect(find.text('Demonstration only'), findsOneWidget);

    await tester.tap(find.text('Simulate alert'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('Simulation — not dispatched'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete simulation'));
    await tester.pumpAndSettle();

    expect(find.text('No simulation records yet.'), findsOneWidget);
  });

  testWidgets('quiz scores answers locally', (tester) async {
    await tester.pumpWidget(MyApp(repository: LocalHistory(TestStorage())));
    await tester.pumpAndSettle();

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
  testWidgets('phone and desktop navigation preserve session and theme', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MyApp(repository: LocalHistory(TestStorage())));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.byTooltip('Use dark mode'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Use light mode'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Add'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Alex  ');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Emergency'));
    await tester.pumpAndSettle();
    expect(find.text('Alex'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove contact'));
    await tester.pumpAndSettle();
    expect(find.text('Alex'), findsNothing);
  });
}
