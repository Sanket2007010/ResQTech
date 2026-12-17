import 'package:emergency_alert_app/features/radar/quake_map.dart';

import 'dart:convert';
import 'package:emergency_alert_app/features/radar/radar.dart';
import 'package:emergency_alert_app/features/radar/radar_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'test_storage.dart';

String feed() => jsonEncode({
  'type': 'FeatureCollection',
  'metadata': {'generated': 1000000000, 'status': 200, 'count': 3},
  'features': [
    for (final (id, place, time, mag) in [
      ('a', 'North', 900000000, 5.1),
      ('b', 'South', 990000000, 3),
      ('b', 'South', 990000000, 3),
    ])
      {
        'id': id,
        'geometry': {
          'coordinates': [12, 15, 7.4],
        },
        'properties': {
          'place': place,
          'type': 'earthquake',
          'time': time,
          'mag': mag,
        },
      },
  ],
});

void main() {
  test('USGS parsing, coordinates, filtering, sorting and duplicate IDs', () {
    final data = Snapshot.decode(feed());
    expect(data.events, hasLength(2));
    expect(data.events.first.lat, 15);
    expect(data.events.first.lon, 12);
    expect(data.filter(query: ' NORTH ', minimum: 5).single.id, 'a');
    expect(data.filter(days: 1).single.id, 'b');
  });
  test(
    'failed or malformed refresh preserves last successful response',
    () async {
      final store = TestStorage();
      var response = http.Response(feed(), 200);
      final repo = RadarRepository(store, fetch: (_) async => response);
      expect((await repo.refresh()).saved, isTrue);
      for (final failure in [
        http.Response('offline', 503),
        http.Response('{}', 200),
      ]) {
        response = failure;
        await expectLater(repo.refresh(), throwsA(anything));
        expect((await repo.cached())!.events, hasLength(2));
      }
    },
  );
  test('valid remote data remains available with storage disabled', () async {
    final store = TestStorage();
    store.full.value = true;
    final result = await RadarRepository(
      store,
      fetch: (_) async => http.Response(feed(), 200),
    ).refresh();
    expect(result.saved, isFalse);
    expect(result.data.events, hasLength(2));
  });
  testWidgets('radar uses cache without network and opens details', (t) async {
    final store = TestStorage();
    store.data[RadarRepository.key] = feed();
    await t.runAsync(() async {
      await loadCoastlines();
    });
    var calls = 0;
    final repo = RadarRepository(
      store,
      fetch: (_) async {
        calls++;
        return http.Response('offline', 500);
      },
    );
    await t.pumpWidget(MaterialApp(home: Scaffold(body: RadarPage(repo))));
    await t.pumpAndSettle();
    expect(find.byTooltip('Zoom in'), findsOneWidget);
    expect(calls, 0);
    expect(find.textContaining('Cached USGS'), findsOneWidget);
    await t.tap(find.text('Refresh'));
    await t.pumpAndSettle();
    expect(find.textContaining('Refresh failed'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'North');
    await t.pumpAndSettle();
    await t.dragFrom(const Offset(8, 500), const Offset(0, -420));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.widgetWithText(ListTile, 'North'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ListTile, 'North'));
    await t.pumpAndSettle();
    expect(find.textContaining('USGS ID  a'), findsOneWidget);
  });
}
