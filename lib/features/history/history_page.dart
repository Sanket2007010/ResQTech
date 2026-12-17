import 'package:flutter/material.dart';
import 'history.dart';

class StorageNotice extends StatelessWidget {
  const StorageNotice(this.history, {super.key});
  final HistoryController history;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (history.busy)
        const LinearProgressIndicator(semanticsLabel: 'Updating local history'),
      if (history.error != null)
        Card(
          child: ListTile(
            title: Text(history.error!),
            trailing: history.available
                ? null
                : TextButton(
                    onPressed: history.load,
                    child: const Text('Retry'),
                  ),
          ),
        ),
    ],
  );
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.history});
  final HistoryController history;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: history,
    builder: (context, _) => ListView(
      primary: false,
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Simulation history',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const Text('Saved on this device only. No alerts are sent.'),
        const SizedBox(height: 16),
        StorageNotice(history),
        if (history.available && history.records.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text('No simulation records yet.'),
            ),
          ),
        for (final item in history.records)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Simulation — not dispatched'),
                subtitle: Text(
                  '${item.time.toLocal().toString().split(".").first}  •  ${item.id.split("-").first}',
                ),
                trailing: IconButton(
                  tooltip: 'Delete simulation',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: history.busy || !history.available
                      ? null
                      : () => history.remove(item.id),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
