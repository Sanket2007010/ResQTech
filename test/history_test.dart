import 'package:emergency_alert_app/features/history/history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'test_storage.dart';

void main() {
  late TestStorage storage;
  HistoryController open() => HistoryController(LocalHistory(storage));
  setUp(() {
    storage = TestStorage();
  });

  test(
    'restores newest first, retains distinct IDs and persists deletion',
    () async {
      final first = open();
      await first.load();
      await first.record();
      await first.record();
      final ids = first.records.map((r) => r.id).toList();
      expect(ids.toSet(), hasLength(2));
      final next = open();
      await next.load();
      expect(next.records.map((r) => r.id), ids);
      expect(next.records.first.time, first.records.first.time);
      await next.remove(ids.first);
      await first.load();
      expect(first.records.single.id, ids.last);
      await first.remove(ids.last);
      await next.load();
      expect(next.records, isEmpty);
    },
  );
  test('corrupt data blocks writes until recovery', () async {
    storage.data[LocalHistory.key] = 'broken';
    final state = open();
    await state.load();
    expect(state.error, isNotNull);
    expect(await state.record(), isFalse);
    expect(storage.data[LocalHistory.key], 'broken');
    storage.data.clear();
    await state.load();
    expect(await state.record(), isTrue);
  });
  test('failed deletion keeps visible data and allows retry', () async {
    final state = open();
    await state.load();
    await state.record();
    final id = state.records.single.id;
    storage.full.value = true;
    expect(await state.remove(id), isFalse);
    expect(state.records.single.id, id);
    expect(state.error, isNotNull);
    storage.full.value = false;
    expect(await state.remove(id), isTrue);
    expect(state.error, isNull);
  });
  test('concurrent taps cannot overwrite a pending save', () async {
    final state = open();
    await state.load();
    final pending = state.record();
    expect(await state.record(), isFalse);
    expect(await pending, isTrue);
    expect(state.records, hasLength(1));
  });
}
