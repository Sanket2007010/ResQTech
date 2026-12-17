import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestStorage extends Fake implements SharedPreferencesAsync {
  final data = <String, String>{};
  final full = ValueNotifier(false);
  @override
  Future<String?> getString(String key) async => data[key];
  @override
  Future<void> setString(String key, String value) async {
    if (full.value) throw StateError('Storage full');
    data[key] = value;
  }
}
