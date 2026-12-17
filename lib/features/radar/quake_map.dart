import 'dart:math' as math;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'radar.dart';

List<List<LatLng>>? _coastlines;
Future<List<List<LatLng>>> loadCoastlines() async {
  final previous = _coastlines;
  if (previous != null) return previous;
  final data = jsonDecode(await rootBundle.loadString('assets/land.json'));
  return _coastlines = [
    for (final f in data['features'])
      [
        for (final p in f['geometry']['coordinates'][0])
          LatLng(
            (p[1] as num).toDouble().clamp(-85, 85),
            (p[0] as num).toDouble(),
          ),
      ],
  ];
}

class QuakeMap extends StatefulWidget {
  const QuakeMap(this.events, this.select, {super.key});
  final List<Quake> events;
  final ValueChanged<Quake> select;
  @override
  State<QuakeMap> createState() => _MapState();
}

class _MapState extends State<QuakeMap> {
  final controller = MapController();
  late final land = loadCoastlines();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final zoom = math.max(0.0, math.log(c.maxWidth / 256) / math.ln2);
      return SizedBox(
        height: (c.maxWidth * 0.52).clamp(300, 490),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: FutureBuilder(
            future: land,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Map unavailable. Use the event list below.'),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return Stack(
                children: [
                  FlutterMap(
                    mapController: controller,
                    options: MapOptions(
                      initialCenter: const LatLng(18, 0),
                      initialZoom: zoom,
                      minZoom: zoom,
                      maxZoom: 7,
                      backgroundColor: Color(0xff102644),
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                    ),
                    children: [
                      PolygonLayer(
                        polygons: [
                          for (final path in snapshot.data!)
                            Polygon(
                              points: path,
                              color: const Color(0xff386079),
                              borderColor: const Color(0xff64869b),
                              borderStrokeWidth: 0.6,
                            ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          for (final e in widget.events.reversed)
                            Marker(
                              point: LatLng(e.lat, e.lon),
                              width: 24,
                              height: 24,
                              child: Tooltip(
                                message:
                                    'M${e.mag.toStringAsFixed(1)} · ${e.place}',
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => widget.select(e),
                                  child: Center(
                                    child: Container(
                                      width: e.mag * 2.6,
                                      height: e.mag * 2.6,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: e.mag >= 5
                                            ? const Color(0xffff536d)
                                            : const Color(0xffffc561),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 0.8,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      borderRadius: BorderRadius.circular(15),
                      child: Column(
                        children: [
                          for (final dir in [1, -1])
                            IconButton(
                              tooltip: dir == 1 ? 'Zoom in' : 'Zoom out',
                              onPressed: () => controller.move(
                                controller.camera.center,
                                (controller.camera.zoom + dir).clamp(zoom, 7),
                              ),
                              icon: Icon(dir == 1 ? Icons.add : Icons.remove),
                            ),
                          IconButton(
                            tooltip: 'World view',
                            onPressed: () =>
                                controller.move(const LatLng(18, 0), zoom),
                            icon: const Icon(Icons.public),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Positioned(
                    bottom: 6,
                    left: 8,
                    child: ColoredBox(
                      color: Color(0xcc102644),
                      child: Text(
                        ' USGS  /  Natural Earth ',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
    },
  );
}
