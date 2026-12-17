import '../mesh/mesh_page.dart';
import '../planner/plan_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../../screens/Emergency_tab/hospital_screen.dart';
import '../../services/external_link.dart';
import '../history/history.dart';
import '../history/history_page.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({
    super.key,
    required this.history,
    required this.openHistory,
    required this.openRadar,
  });
  final HistoryController history;
  final VoidCallback openHistory, openRadar;
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final contacts = <String>[];
  Future<void> addContact() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _ContactDialog(),
    );
    if (mounted && name != null && name.isNotEmpty && contacts.length < 3) {
      setState(() => contacts.add(name));
    }
  }

  Future<void> simulate() async {
    final saved = await widget.history.record();
    if (mounted && saved) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Simulation saved locally. No alert sent.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final history = widget.history;
    final people = Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Sample contacts',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                TextButton.icon(
                  onPressed: contacts.length < 3 ? addContact : null,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            Text(
              '${contacts.length} of 3  •  Fictional names only, cleared on restart.',
            ),
            if (contacts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Text('No sample contacts yet.'),
              ),
            for (final (i, name) in contacts.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(name),
                trailing: IconButton(
                  tooltip: 'Remove contact',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => setState(() => contacts.removeAt(i)),
                ),
              ),
          ],
        ),
      ),
    );
    final resources = Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.local_hospital_outlined),
            title: const Text('Hospital search'),
            subtitle: const Text('Search in external maps'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NearbyHospitalsScreen()),
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.medical_services_outlined),
            title: const Text('First-aid learning'),
            subtitle: const Text('American Red Cross'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => openExternal(
              context,
              Uri.https('www.redcross.org', '/take-a-class/first-aid'),
            ),
          ),
        ],
      ),
    );
    return ListView(
      primary: false,
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Preparedness center',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: history,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [Color(0xff102441), Color(0xff224878)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Demonstration only',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Emergency alert simulation',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'No alerts are sent. In a real emergency, contact local emergency services.',
                      style: TextStyle(color: Color(0xffe0eaff), height: 1.45),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xffcb2042),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 50),
                      ),
                      onPressed: history.available && !history.busy
                          ? simulate
                          : null,
                      icon: const Icon(Icons.sensors),
                      label: const Text('Simulate alert'),
                    ),
                  ],
                ),
              ),
              StorageNotice(history),
              const SizedBox(height: 16),
              Text(
                'Response tools',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, c) {
                  final tools = [
                    (
                      Icons.radar,
                      'ResQ Radar',
                      'USGS earthquakes',
                      widget.openRadar,
                    ),
                    (
                      Icons.inventory_2_outlined,
                      'Relief planner',
                      'Stock & camp requests',
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlanPage(SharedPreferencesAsync()),
                          ),
                        );
                      },
                    ),
                    (
                      Icons.hub_outlined,
                      'ResQ Mesh',
                      'Network simulator',
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const MeshPage()),
                        );
                      },
                    ),
                  ];
                  return Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      for (final t in tools)
                        SizedBox(
                          width: c.maxWidth >= 780
                              ? (c.maxWidth - 26) / 3
                              : c.maxWidth,
                          child: Card(
                            child: ListTile(
                              leading: Icon(
                                t.$1,
                                color: theme.colorScheme.primary,
                              ),
                              title: Text(
                                t.$2,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(t.$3),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: t.$4,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.history),
                  title: const Text('Local simulations'),
                  subtitle: Text(
                    history.available
                        ? '${history.records.length} saved on this device'
                        : history.busy
                        ? 'Loading history…'
                        : 'History unavailable',
                  ),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: widget.openHistory,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) => c.maxWidth >= 700
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: people),
                    const SizedBox(width: 16),
                    Expanded(child: resources),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [people, const SizedBox(height: 16), resources],
                ),
        ),
      ],
    );
  }
}

class _ContactDialog extends StatefulWidget {
  const _ContactDialog();
  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final controller = TextEditingController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Sample contact'),
    content: TextField(
      controller: controller,
      maxLength: 40,
      decoration: const InputDecoration(labelText: 'Fictional name only'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, controller.text.trim()),
        child: const Text('Add'),
      ),
    ],
  );
}
