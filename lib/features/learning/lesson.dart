import 'package:flutter/material.dart';
import '../../data/earthquake_module.dart';

class Lesson extends StatefulWidget {
  const Lesson({super.key});
  @override
  State<Lesson> createState() => _LessonState();
}

class _LessonState extends State<Lesson> {
  int? answer;
  bool graded = false;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    primary: false,
    padding: const EdgeInsets.all(20),
    child: learning(),
  );
  Widget learning() {
    // Reuse original team-authored earthquake module content, excluding unbundled animations.
    final question = earthquakeModuleSteps.firstWhere(
      (step) => step['type'] == 'quiz',
    );
    final options = List<String>.from(question['options'] as List);
    final correct = question['answer'] as int;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Earthquake preparedness',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const Text('Educational sample from the original team project.'),
        const SizedBox(height: 12),
        for (final step
            in earthquakeModuleSteps
                .where((step) => step['type'] == 'instruction')
                .take(2))
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step['title'].toString(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(step['text'].toString()),
                ],
              ),
            ),
          ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.shield_outlined),
            title: Text('Hold on'),
            subtitle: Text('Hold on to your shelter until shaking stops.'),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          question['question'].toString(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              onPressed: graded ? null : () => setState(() => answer = i),
              child: Row(
                children: [
                  Icon(
                    answer == i
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(options[i])),
                ],
              ),
            ),
          ),
        FilledButton(
          onPressed: answer == null || graded
              ? null
              : () => setState(() => graded = true),
          child: const Text('Check answer'),
        ),
        if (graded) ...[
          const SizedBox(height: 12),
          Text(
            answer == correct
                ? 'Correct — 100%'
                : 'Review: ${options[correct]} — 0%',
          ),
          TextButton(
            onPressed: () => setState(() {
              answer = null;
              graded = false;
            }),
            child: const Text('Retry quiz'),
          ),
        ],
      ],
    );
  }
}
