import 'package:flutter/material.dart';
import 'mesh.dart';

class MeshPage extends StatefulWidget {
  const MeshPage({super.key});
  @override
  State<MeshPage> createState() => _MeshState();
}

class _MeshState extends State<MeshPage> {
  MeshLab lab = MeshLab();
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('ResQ Mesh')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(
                  'Store and forward',
                  style: theme.textTheme.headlineMedium,
                ),
                const Text(
                  'Simulation only. No device connections or messages. Start a packet, advance one step, then connect a relay to the camp.',
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          lab.status == null
                              ? 'Ready'
                              : '#${lab.sequence} • ${lab.status!.name.toUpperCase()}',
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          'Step ${lab.tick} / ${MeshLab.ttl}   •   ${lab.duplicates} duplicates blocked',
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(value: lab.tick / MeshLab.ttl),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final (i, node) in MeshLab.nodes.indexed)
                              Chip(
                                avatar: Icon(
                                  lab.receipts.contains(i)
                                      ? Icons.done_all
                                      : lab.copies.contains(i)
                                      ? Icons.mail
                                      : Icons.circle_outlined,
                                  size: 18,
                                ),
                                label: Text(node),
                              ),
                          ],
                        ),
                        const Text('○ Empty    ✉ Packet    ✓✓ Receipt'),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [
                            FilledButton(
                              onPressed: lab.active
                                  ? null
                                  : () => setState(lab.send),
                              child: const Text('Start packet'),
                            ),
                            FilledButton.tonal(
                              onPressed: lab.active
                                  ? () => setState(lab.step)
                                  : null,
                              child: const Text('Next step'),
                            ),
                            TextButton(
                              onPressed: () => setState(() => lab = MeshLab()),
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Available links', style: theme.textTheme.titleMedium),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final edge in MeshLab.edges)
                      FilterChip(
                        label: Text(
                          '${MeshLab.nodes[edge.$1]} ↔ ${MeshLab.nodes[edge.$2]}',
                        ),
                        selected: lab.links.contains(edge),
                        onSelected: (v) => setState(() {
                          if (v) {
                            lab.links.add(edge);
                          } else {
                            lab.links.remove(edge);
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Packet trace', style: theme.textTheme.titleMedium),
                if (lab.log.isEmpty)
                  const Text('Start a packet to inspect each hop.'),
                for (final line in lab.log.reversed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(line),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
