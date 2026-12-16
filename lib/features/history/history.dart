import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class Simulation {
  const Simulation(this.id, this.time);
  final String id;
  final DateTime time;

  factory Simulation.fromJson(Map<String, dynamic> data) {
    final id = data['id'];
    final time = data['time'];
    if (id is! String || id.isEmpty || time is! String) {
      throw const FormatException('Invalid simulation');
    }
    return Simulation(id, DateTime.parse(time).toUtc());
  }
  Map<String, String> toJson() => {
    'id': id,
    'time': time.toUtc().toIso8601String(),
  };
}

abstract interface class HistoryRepository {
  Future<List<Simulation>> read();
  Future<void> save(List<Simulation> records);
}

class LocalHistory implements HistoryRepository {
  LocalHistory(this.preferences);
  final SharedPreferencesAsync preferences;
  static const key = 'resqtech.simulations.v1';

  @override
  Future<List<Simulation>> read() async {
    final raw = await preferences.getString(key);
    if (raw == null) return [];
    final entries = jsonDecode(raw) as List;
    final records = entries
        .map((entry) => Simulation.fromJson(entry as Map<String, dynamic>))
        .toList();
    if (records.map((r) => r.id).toSet().length != records.length) {
      throw const FormatException('Duplicate simulation');
    }
    return records;
  }

  @override
  Future<void> save(List<Simulation> records) =>
      preferences.setString(key, jsonEncode(records));
}

class HistoryController extends ChangeNotifier {
  HistoryController(this.repository);
  final HistoryRepository repository;
  List<Simulation> _records = const [];
  List<Simulation> get records => _records;
  bool _disposed = false;
  bool busy = false;
  bool available = false;
  String? error;

  Future<void> load() async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      _records = List.unmodifiable(await repository.read());
      available = true;
    } catch (_) {
      available = false;
      error =
          'Cannot read local history. Existing data has been left untouched.';
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> record() => _save([
    Simulation(const Uuid().v4(), DateTime.now().toUtc()),
    ...records,
  ]);
  Future<bool> remove(String id) =>
      _save(records.where((r) => r.id != id).toList());

  Future<bool> _save(List<Simulation> next) async {
    if (!available || busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await repository.save(next);
      _records = List.unmodifiable(next);
      return true;
    } catch (_) {
      error = 'Change could not be saved. Check device storage and try again.';
      return false;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
