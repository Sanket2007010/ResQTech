import 'features/radar/radar.dart';
import 'features/radar/radar_page.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/history/history.dart';
import 'features/history/history_page.dart';
import 'features/learning/lesson.dart';
import 'features/emergency/dashboard.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp(repository: LocalHistory(SharedPreferencesAsync())));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.repository});
  final HistoryRepository repository;
  @override
  State<MyApp> createState() => _AppState();
}

class _AppState extends State<MyApp> {
  late final history = HistoryController(widget.repository)..load();
  int tab = 0;
  bool radarOpened = false;
  late final radar = RadarRepository(SharedPreferencesAsync());
  ThemeMode mode = ThemeMode.system;
  static const sections = [
    ('Emergency', Icons.shield_outlined),
    ('Learning', Icons.school_outlined),
    ('History', Icons.history_rounded),
    ('Radar', Icons.radar),
  ];
  @override
  void dispose() {
    history.dispose();
    super.dispose();
  }

  ThemeData theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xff163461),
          brightness: brightness,
        ).copyWith(
          primary: Color(dark ? 0xffffaab4 : 0xffbb173b),
          onPrimary: Color(dark ? 0xff450016 : 0xffffffff),
          surface: Color(dark ? 0xff18263b : 0xffffffff),
          onSurface: Color(dark ? 0xffeff5ff : 0xff112544),
        );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: Color(dark ? 0xff0b1627 : 0xfff2f5fa),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ResQTech',
    debugShowCheckedModeBanner: false,
    themeMode: mode,
    theme: theme(Brightness.light),
    darkTheme: theme(Brightness.dark),
    home: Builder(
      builder: (context) {
        final wide = MediaQuery.sizeOf(context).width >= 940;
        final dark = Theme.of(context).brightness == Brightness.dark;
        void select(int value) => setState(() {
          tab = value;
          if (value == 3) radarOpened = true;
        });
        return Scaffold(
          appBar: AppBar(
            title: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.health_and_safety_rounded,
                  color: Color(0xffe53652),
                  size: 32,
                ),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'ResQTech',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              if (wide) const Text('Standalone demo    •    Local storage'),
              IconButton(
                tooltip: dark ? 'Use light mode' : 'Use dark mode',
                onPressed: () => setState(
                  () => mode = dark ? ThemeMode.light : ThemeMode.dark,
                ),
                icon: Icon(
                  dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: SafeArea(
            child: Row(
              children: [
                if (wide)
                  NavigationRail(
                    extended: true,
                    minExtendedWidth: 202,
                    groupAlignment: -0.9,
                    selectedIndex: tab,
                    onDestinationSelected: select,
                    destinations: [
                      for (final s in sections)
                        NavigationRailDestination(
                          icon: Icon(s.$2),
                          label: Text(s.$1),
                        ),
                    ],
                  ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: IndexedStack(
                        index: tab,
                        children: [
                          Dashboard(
                            history: history,
                            openHistory: () => select(2),
                            openRadar: () => select(3),
                          ),
                          const Lesson(),
                          HistoryPage(history: history),
                          if (radarOpened) RadarPage(radar),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: tab,
                  onDestinationSelected: select,
                  destinations: [
                    for (final s in sections)
                      NavigationDestination(icon: Icon(s.$2), label: s.$1),
                  ],
                ),
        );
      },
    ),
  );
}
