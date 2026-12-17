import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/external_link.dart';
import 'radar.dart';
import 'quake_map.dart';

class RadarPage extends StatefulWidget {
  const RadarPage(this.repository, {super.key});
  final RadarRepository repository;
  @override
  State<RadarPage> createState() => _RadarState();
}

class _RadarState extends State<RadarPage> {
  Snapshot? feed;
  String status = 'Reading local cache…', query = '';
  bool busy = true;
  int days = 7;
  double minimum = 0;
  final date = DateFormat("dd MMM yyyy · HH:mm 'UTC'");
  @override
  void initState() {
    super.initState();
    load(false);
  }

  Future<void> load(bool online) async {
    if (online) setState(() => busy = true);
    try {
      if (online) {
        final result = await widget.repository.refresh(
          previous: feed?.generated,
        );
        feed = result.data;
        status = result.saved
            ? 'USGS snapshot • Saved offline'
            : 'USGS snapshot • Could not cache';
      } else {
        feed = await widget.repository.cached();
        status = feed == null
            ? 'Fetch the weekly USGS feed to begin.'
            : 'Cached USGS snapshot';
      }
    } catch (_) {
      status = !online
          ? 'Cache unreadable. Refresh to recover.'
          : feed == null
          ? 'Feed unavailable. Check connection and retry.'
          : 'Refresh failed. Showing previous snapshot.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void details(Quake e) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text('M${e.mag.toStringAsFixed(1)} · ${e.place}'),
        content: Text(
          '${date.format(e.time)}\nDepth  ${e.depth.toStringAsFixed(1)} km\nLatitude  ${e.lat}°\nLongitude  ${e.lon}°\nUSGS ID  ${e.id}',
        ),
        actions: [
          TextButton(
            onPressed: () => openExternal(
              ctx,
              Uri.https(
                'earthquake.usgs.gov',
                '/earthquakes/eventpage/${e.id}',
              ),
            ),
            child: const Text('USGS details'),
          ),
          TextButton(
            onPressed: () => openExternal(
              ctx,
              Uri.https('www.openstreetmap.org', '/', {
                'mlat': '${e.lat}',
                'mlon': '${e.lon}',
              }),
            ),
            child: const Text('OpenStreetMap'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = feed;
    final pool = data?.filter(query: query, days: days) ?? [];
    final events = pool.where((e) => e.mag >= minimum).toList();
    final strongest = events.fold<double>(0, (m, e) => e.mag > m ? e.mag : m);
    return ListView(
      primary: false,
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'ResQ Radar',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text('Weekly earthquake catalog • Not an early warning service'),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 18,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  '$status${data == null ? '' : '\nGenerated ${date.format(data.generated)}'}',
                ),
                FilledButton.icon(
                  onPressed: busy ? null : () => load(true),
                  icon: const Icon(Icons.sync),
                  label: Text(data == null ? 'Fetch USGS data' : 'Refresh'),
                ),
              ],
            ),
          ),
        ),
        if (busy) const LinearProgressIndicator(),
        if (data != null) ...[
          const SizedBox(height: 14),
          TextField(
            onChanged: (value) => setState(() => query = value),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Search event locations',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final d in [1, 3, 7])
                ChoiceChip(
                  label: Text(d == 1 ? '24 hours' : '$d days'),
                  selected: days == d,
                  onSelected: (_) => setState(() => days = d),
                ),
            ],
          ),
          const Text('Time before feed generation • Minimum magnitude'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final m in [0.0, 4.0, 5.0, 6.0])
                ChoiceChip(
                  selected: m == minimum,
                  onSelected: (_) => setState(() => minimum = m),
                  label: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${m == 0 ? "All" : "M${m.toInt()}+"} · ${pool.where((e) => e.mag >= m).length}',
                      ),
                      SizedBox(
                        width: 62,
                        child: LinearProgressIndicator(
                          value: pool.isEmpty
                              ? 0
                              : pool.where((e) => e.mag >= m).length /
                                    pool.length,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            events.isEmpty
                ? 'No matching events'
                : '${events.length} events  •  Peak M${strongest.toStringAsFixed(1)}',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          QuakeMap(events, details),
          const Text('Gold below M5  •  Red M5+  •  Tap a marker or event'),
          const SizedBox(height: 12),
          for (final event in events)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(event.mag.toStringAsFixed(1)),
                ),
                title: Text(event.place),
                subtitle: Text(date.format(event.time)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => details(event),
              ),
            ),
        ] else if (!busy) ...[
          const SizedBox(height: 18),
          QuakeMap(const [], details),
          const Text(
            'No event data loaded. The base map works offline. Refresh sends a request to USGS without your GPS location.',
          ),
        ],
      ],
    );
  }
}
