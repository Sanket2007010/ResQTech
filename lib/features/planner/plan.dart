import 'dart:convert';

/// Largest remainder apportionment. Equal fractions favor lower camp indices.
List<int> allocate(int stock, List<int> needs) {
  if (stock < 0 || needs.any((n) => n < 0)) {
    throw ArgumentError('Negative input');
  }
  final total = needs.fold<int>(0, (a, b) => a + b);
  if (stock >= total) return [...needs];
  final result = [for (final n in needs) n * stock ~/ total];
  final order = List.generate(needs.length, (i) => i)
    ..sort((a, b) {
      final diff = (needs[b] * stock % total) - (needs[a] * stock % total);
      return diff == 0 ? a.compareTo(b) : diff;
    });
  final extra = stock - result.fold<int>(0, (a, b) => a + b);
  for (final i in order.take(extra)) {
    result[i]++;
  }
  return result;
}

class SupplyPlan {
  static const supplies = ['Water bottles', 'Meal packs', 'Medical kits'];
  static const camps = ['North', 'Central', 'South'];
  static const key = 'resqtech.supply.v1';
  final List<List<int>> rows;
  SupplyPlan() : rows = List.generate(3, (_) => List.filled(4, 0));
  SupplyPlan.example()
    : rows = [
        [120, 60, 50, 40],
        [90, 30, 40, 50],
        [25, 10, 8, 5],
      ];
  SupplyPlan.decode(String raw)
    : rows = [
        for (final row in jsonDecode(raw) as List) List<int>.from(row as List),
      ] {
    if (rows.length != 3 ||
        rows.any((r) => r.length != 4 || r.any((n) => n < 0 || n > 999999))) {
      throw const FormatException();
    }
  }
  String encode() => jsonEncode(rows);
  List<int> shares(int i) => allocate(rows[i].first, rows[i].sublist(1));
  String csv() {
    final lines = ['Supply,Stock,Camp,Requested,Allocated,Shortfall'];
    for (final (i, row) in rows.indexed) {
      final allocated = shares(i);
      for (final (j, camp) in camps.indexed) {
        lines.add(
          '${supplies[i]},${row.first},$camp,${row[j + 1]},${allocated[j]},${row[j + 1] - allocated[j]}',
        );
      }
    }
    return lines.join('\r\n');
  }
}
