import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'data/earthquake_module.dart';
import 'screens/Emergency_tab/hospital_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ResQTech', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffb91c35)), useMaterial3: true),
    home: const DemoHome(),
  );
}

class DemoHome extends StatefulWidget {
  const DemoHome({super.key});
  @override
  State<DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<DemoHome> {
  int tab = 0;
  final List<DateTime> alerts = [];
  final List<String> contacts = [];
  int? answer;
  bool graded = false;

  Future<void> addContact() async {
    final result = await showDialog<String>(context: context, builder: (_) => const _ContactDialog());
    if (mounted && result != null && result.isNotEmpty && contacts.length < 3) {
      setState(() => contacts.add(result));
    }
  }

  void recordAlert() {
    setState(() => alerts.insert(0, DateTime.now()));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Simulation recorded. No messages or emergency dispatch.')));
  }

  Widget card(String title, String description, IconData icon, VoidCallback action) => Card(
    child: ListTile(leading: Icon(icon), title: Text(title), subtitle: Text(description),
      trailing: const Icon(Icons.chevron_right), onTap: action),
  );

  Widget emergency() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: const Color(0xffa91b32), borderRadius: BorderRadius.circular(24)),
      child: Column(children: [
        const Icon(Icons.emergency, color: Colors.white, size: 52),
        const SizedBox(height: 12),
        const Text('Emergency alert simulation', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Create a sample incident record. No real alerts are sent.', style: TextStyle(color: Colors.white), textAlign: TextAlign.center)),
        FilledButton.tonal(onPressed: recordAlert, child: const Text('Simulate alert')),
      ])),
    const SizedBox(height: 20),
    Row(children: [const Expanded(child: Text('Sample contacts', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
      TextButton.icon(onPressed: contacts.length >= 3 ? null : addContact, icon: const Icon(Icons.add), label: const Text('Add'))]),
    if (contacts.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('Add up to three fictional names. No phone numbers are collected.')),
    for (var i = 0; i < contacts.length; i++) Card(child: ListTile(leading: const Icon(Icons.person_outline), title: Text(contacts[i]), trailing: IconButton(tooltip: 'Remove contact', icon: const Icon(Icons.delete_outline), onPressed: () => setState(() => contacts.removeAt(i))))),
    const SizedBox(height: 12),
    card('Hospital search', 'Open an external map; no live integration.', Icons.local_hospital_outlined, () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NearbyHospitalsScreen()))),
    card('First-aid learning', 'Visit an external first-aid information resource.', Icons.medical_services_outlined, () async {
      final ok = await launchUrl(Uri.parse('https://www.redcross.org/take-a-class/first-aid'), mode: LaunchMode.externalApplication);
      if (!ok && mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open resource.')));
    }),
  ]);

  Widget learning() {
    // Reuse original team-authored earthquake module content, excluding unbundled animations.
    final question = earthquakeModuleSteps[4];
    final options = List<String>.from(question['options'] as List);
    final correct = question['answer'] as int;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Earthquake preparedness', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const Text('Educational sample from the original team project.'),
      const SizedBox(height: 12),
      for (final step in earthquakeModuleSteps.skip(1).take(2)) Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(step['title'].toString(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)), const SizedBox(height: 8), Text(step['text'].toString())]))),
      const Card(child: ListTile(leading: Icon(Icons.shield_outlined), title: Text('Hold on'), subtitle: Text('Hold on to your shelter until shaking stops.'))),
      const SizedBox(height: 20),
      Text(question['question'].toString(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      for (var i = 0; i < options.length; i++) Padding(padding: const EdgeInsets.only(bottom: 8), child: OutlinedButton(onPressed: graded ? null : () => setState(() => answer = i), child: Row(children: [Icon(answer == i ? Icons.radio_button_checked : Icons.radio_button_off), const SizedBox(width: 10), Expanded(child: Text(options[i]))]))),
      FilledButton(onPressed: answer == null || graded ? null : () => setState(() => graded = true), child: const Text('Check answer')),
      if (graded) ...[
        const SizedBox(height: 12), Text(answer == correct ? 'Correct — 100%' : 'Review: ${options[correct]} — 0%'),
        TextButton(onPressed: () => setState(() { answer = null; graded = false; }), child: const Text('Retry quiz')),
      ],
    ]);
  }

  Widget history() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const Text('Simulated alert history', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    const Text('Records are stored in memory and cleared when the app restarts.'),
    if (alerts.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No simulation records yet.')),
    for (var i = 0; i < alerts.length; i++) Card(child: ListTile(leading: const Icon(Icons.history), title: const Text('Simulation — not dispatched'), subtitle: Text(alerts[i].toLocal().toString().split('.').first), trailing: IconButton(tooltip: 'Delete simulation', icon: const Icon(Icons.delete_outline), onPressed: () => setState(() => alerts.removeAt(i))))),
  ]);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ResQTech'), actions: const [Padding(padding: EdgeInsets.all(12), child: Chip(label: Text('Portfolio demo')))]),
    body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: ListView(padding: const EdgeInsets.all(16), children: [
      const Card(child: ListTile(leading: Icon(Icons.info_outline), title: Text('Demonstration only'), subtitle: Text('Not an emergency service. No sign-in, personal data upload, or message delivery. In a real emergency, contact local emergency services.'))),
      const SizedBox(height: 12),
      if (tab == 0) emergency() else if (tab == 1) learning() else history(),
    ])))),
    bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (value) => setState(() => tab = value), destinations: const [
      NavigationDestination(icon: Icon(Icons.emergency_outlined), label: 'Emergency'),
      NavigationDestination(icon: Icon(Icons.school_outlined), label: 'Learning'),
      NavigationDestination(icon: Icon(Icons.history), label: 'History'),
    ]),
  );
}

class _ContactDialog extends StatefulWidget {
  const _ContactDialog();
  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}
class _ContactDialogState extends State<_ContactDialog> {
  final controller = TextEditingController();
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(title: const Text('Sample contact'),
    content: TextField(controller: controller, maxLength: 40, decoration: const InputDecoration(labelText: 'Fictional name only')),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Add'))]);
}
