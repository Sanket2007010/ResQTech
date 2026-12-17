import 'dart:math';
import 'package:emergency_alert_app/features/mesh/mesh.dart';
import 'package:emergency_alert_app/features/mesh/mesh_page.dart';
import 'package:emergency_alert_app/features/planner/plan.dart';
import 'package:emergency_alert_app/features/planner/plan_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'test_storage.dart';

void main() {
  test('parallel routes deduplicate and acknowledge in four ticks', () {
    final lab = MeshLab()
      ..send()
      ..step();
    expect(lab.copies, {0, 1, 2});
    lab.links.addAll([(1, 3), (2, 3)]);
    lab.step();
    expect(lab.status, Delivery.received);
    expect(lab.duplicates, 1);
    lab.step();
    expect(lab.status, Delivery.received);
    lab.step();
    expect(lab.status, Delivery.acknowledged);
    expect(lab.duplicates, 2);
    lab.send();
    expect(lab.sequence, 2);
    expect(lab.receipts, isEmpty);
  });
  test('a broken return path never confirms delivery', () {
    final lab = MeshLab()..send();
    lab.links.add((1, 3));
    lab.step();
    lab.step();
    lab.links.clear();
    for (int i = 2; i < MeshLab.ttl; i++) {
      lab.step();
    }
    expect(lab.status, Delivery.expired);
    expect(lab.copies, isEmpty);
  });
  test('largest remainder handles zero demand, ties and surplus', () {
    expect(allocate(0, [0, 0, 0]), [0, 0, 0]);
    expect(allocate(2, [1, 1, 1]), [1, 1, 0]);
    expect(allocate(4, [1, 2, 4]), [1, 1, 2]);
    expect(allocate(200, [2, 3, 1]), [2, 3, 1]);
  });
  test(
    'allocation conserves stock and never exceeds requests in 1000 plans',
    () {
      final r = Random(7);
      for (int i = 0; i < 1000; i++) {
        final requests = List.generate(3, (_) => r.nextInt(1000000));
        final stock = r.nextInt(1000000);
        final result = allocate(stock, requests);
        expect(
          result.reduce((a, b) => a + b),
          min(stock, requests.reduce((a, b) => a + b)),
        );
        for (final (j, count) in result.indexed) {
          expect(count, inInclusiveRange(0, requests[j]));
        }
      }
    },
  );
  test('plan roundtrip and CSV include all camp supply pairs', () {
    final plan = SupplyPlan.decode(SupplyPlan.example().encode());
    expect(plan.csv().split('\r\n'), hasLength(10));
    expect(plan.csv(), contains('Water bottles,120,North,60,48,12'));
    expect(() => SupplyPlan.decode('[[1]]'), throwsFormatException);
  });
  testWidgets('planner saves a sample locally and restores it', (t) async {
    final store = TestStorage();
    await t.pumpWidget(MaterialApp(home: PlanPage(store)));
    await t.pumpAndSettle();
    await t.tap(find.text('Load example'));
    await t.pumpAndSettle();
    expect(find.textContaining('Shortfall 30'), findsOneWidget);
    await t.tap(find.text('Save plan'));
    await t.pumpAndSettle();
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(MaterialApp(home: PlanPage(store)));
    await t.pumpAndSettle();
    expect(find.textContaining('Shortfall 30'), findsOneWidget);
  });
  testWidgets('mesh controls advance exactly one hop', (t) async {
    await t.pumpWidget(const MaterialApp(home: MeshPage()));
    await t.tap(find.text('Start packet'));
    await t.pumpAndSettle();
    await t.tap(find.text('Next step'));
    await t.pumpAndSettle();
    expect(find.textContaining('RELAYING'), findsOneWidget);
  });
}
