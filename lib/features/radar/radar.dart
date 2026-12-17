import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Quake {
  const Quake(
    this.id,
    this.place,
    this.mag,
    this.time,
    this.lat,
    this.lon,
    this.depth,
  );
  final String id, place;
  final double mag, lat, lon, depth;
  final DateTime time;
  factory Quake.parse(Map<String, dynamic> feature) {
    final p = feature['properties'] as Map;
    final c = feature['geometry']['coordinates'] as List;
    final id = feature['id'] as String;
    final lat = (c[1] as num).toDouble(), lon = (c[0] as num).toDouble();
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(id) ||
        lat.abs() > 90 ||
        lon.abs() > 180) {
      throw const FormatException();
    }
    return Quake(
      id,
      p['place'] as String? ?? 'Unnamed location',
      (p['mag'] as num).toDouble(),
      DateTime.fromMillisecondsSinceEpoch(p['time'] as int, isUtc: true),
      lat,
      lon,
      (c[2] as num).toDouble(),
    );
  }
}

class Snapshot {
  const Snapshot(this.generated, this.events);
  final DateTime generated;
  final List<Quake> events;
  factory Snapshot.decode(String raw) {
    final json = jsonDecode(raw);
    final meta = json['metadata'];
    final features = json['features'] as List;
    if (json['type'] != 'FeatureCollection' ||
        meta['status'] != 200 ||
        features.length != meta['count']) {
      throw const FormatException();
    }
    final unique = <String, Quake>{};
    for (final feature in features) {
      if (feature['properties']['type'] != 'earthquake') continue;
      final event = Quake.parse(feature);
      unique[event.id] = event;
    }
    final events = unique.values.toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    return Snapshot(
      DateTime.fromMillisecondsSinceEpoch(
        meta['generated'] as int,
        isUtc: true,
      ),
      events,
    );
  }
  List<Quake> filter({String query = '', double minimum = 0, int days = 7}) {
    final since = generated.subtract(Duration(days: days));
    final target = query.trim().toLowerCase();
    return events
        .where(
          (e) =>
              e.mag >= minimum &&
              !e.time.isBefore(since) &&
              e.place.toLowerCase().contains(target),
        )
        .toList();
  }
}

class RadarRepository {
  RadarRepository(this.storage, {this.fetch = http.get});
  final SharedPreferencesAsync storage;
  final Future<http.Response> Function(Uri) fetch;
  static final endpoint = Uri.https(
    'earthquake.usgs.gov',
    '/earthquakes/feed/v1.0/summary/2.5_week.geojson',
  );
  static const key = 'resqtech.usgs.week.v1';
  Future<Snapshot?> cached() async {
    final raw = await storage.getString(key);
    return raw == null ? null : Snapshot.decode(raw);
  }

  Future<({Snapshot data, bool saved})> refresh({DateTime? previous}) async {
    final response = await fetch(endpoint).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw const FormatException('Feed unavailable');
    }
    final raw = utf8.decode(response.bodyBytes);
    final data = Snapshot.decode(raw);
    if (previous != null && data.generated.isBefore(previous)) {
      throw const FormatException('Older snapshot');
    }
    try {
      await storage.setString(key, raw);
      return (data: data, saved: true);
    } catch (_) {
      return (data: data, saved: false);
    }
  }
}
