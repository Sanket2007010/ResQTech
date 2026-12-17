import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'plan.dart';

class PlanPage extends StatefulWidget {
  const PlanPage(this.storage, {super.key});
  final SharedPreferencesAsync storage;
  @override
  State<PlanPage> createState() => _PlanState();
}

class _PlanState extends State<PlanPage> {
  SupplyPlan plan = SupplyPlan();
  bool busy = true;
  int selection = 0;
  String status = 'Loading…';
  @override
  void initState() {
    super.initState();
    restore();
  }

  Future<void> restore() async {
    try {
      final raw = await widget.storage.getString(SupplyPlan.key);
      if (raw != null) plan = SupplyPlan.decode(raw);
      status = raw == null ? 'No saved plan' : 'Loaded local plan';
    } catch (_) {
      status = 'Saved plan unavailable. Saving replaces previous data.';
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> save() async {
    setState(() => busy = true);
    try {
      await widget.storage.setString(SupplyPlan.key, plan.encode());
      status = 'Saved on this device';
    } catch (_) {
      status = 'Save failed. Your edits are still here.';
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> export() async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(utf8.encode(plan.csv()), mimeType: 'text/csv'),
          ],
          fileNameOverrides: ['resq-supplies.csv'],
        ),
      );
      if (result.status != ShareResultStatus.unavailable) return;
    } catch (_) {
      /* Provide a selectable fallback below. */
    }
    if (mounted) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: const Text('Copy CSV'),
          content: SelectableText(plan.csv()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final row = plan.rows[selection];
    final shares = plan.shares(selection);
    final total = row.skip(1).fold(0, (a, b) => a + b);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Relief planner')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(
                  'Supply allocation',
                  style: theme.textTheme.headlineMedium,
                ),
                const Text(
                  'Planning exercise only. Enter available units and requests per camp. No resources are dispatched.',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: busy ? null : save,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save plan'),
                    ),
                    OutlinedButton(
                      onPressed: busy ? null : export,
                      child: const Text('Export CSV'),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              plan = SupplyPlan.example();
                              status = 'Example data • Unsaved';
                            }),
                      child: const Text('Load example'),
                    ),
                  ],
                ),
                Text(status),
                if (busy) const LinearProgressIndicator(),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (i, name) in SupplyPlan.supplies.indexed)
                      ChoiceChip(
                        label: Text(name),
                        selected: selection == i,
                        onSelected: (_) => setState(() => selection = i),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          children: [
                            for (final (j, label) in [
                              'Stock',
                              ...SupplyPlan.camps,
                            ].indexed)
                              SizedBox(
                                width: 145,
                                child: TextFormField(
                                  key: ValueKey((plan, selection, j)),
                                  enabled: !busy,
                                  initialValue: row[j] == 0
                                      ? ''
                                      : row[j].toString(),
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(6),
                                  ],
                                  decoration: InputDecoration(
                                    border: const OutlineInputBorder(),
                                    labelText: label,
                                    hintText: '0',
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                  ),
                                  onChanged: (v) => setState(() {
                                    row[j] = int.tryParse(v) ?? 0;
                                    status = 'Unsaved changes';
                                  }),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Requested $total  •  ${total > row.first ? "Shortfall ${total - row.first}" : "Surplus ${row.first - total}"}',
                          style: theme.textTheme.titleMedium,
                        ),
                        for (final (i, n) in shares.indexed) ...[
                          const SizedBox(height: 14),
                          Text(
                            '${SupplyPlan.camps[i]}    $n / ${row[i + 1]} allocated',
                          ),
                          const SizedBox(height: 5),
                          LinearProgressIndicator(
                            value: row[i + 1] == 0 ? 0 : n / row[i + 1],
                            minHeight: 9,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Each camp receives a proportional share rounded down. Remaining units go to the largest fractional remainders. Ties follow camp order. The calculation ignores urgency and travel time.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
