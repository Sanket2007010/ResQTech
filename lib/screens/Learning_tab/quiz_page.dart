// ignore_for_file: use_key_in_widget_constructors

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class QuizPage extends StatefulWidget {
  final String moduleId;
  final String moduleName;

  const QuizPage({required this.moduleId, required this.moduleName});

  @override
  _QuizPageState createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  List<Map<String, dynamic>> questions = [];
  Map<int, int> selectedAnswers = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("modules")
        .doc(widget.moduleId)
        .collection("quizzes")
        .orderBy("order")
        .get();

    questions = snapshot.docs.map((doc) {
      final data = doc.data();

      return {
        "question": data["question"] ?? "",
        "options": List<String>.from(data["options"] ?? []),
        "correctIndex": data["correctIndex"] ?? 0,
        "scenario": data["scenario"] ?? "",
        "type": data["type"] ?? "mcq",
      };
    }).toList();

    setState(() => loading = false);
  }

  // ---------------------------------------
  // SUBMIT QUIZ
  // ---------------------------------------
  void _submitQuiz() async {
    int correct = 0;

    for (int i = 0; i < questions.length; i++) {
      if (selectedAnswers[i] == questions[i]["correctIndex"]) {
        correct++;
      }
    }

    if (questions.isEmpty) return;
    final score = ((correct / questions.length) * 100).toInt();

    final aiReview = _generateLocalReview(score);
    // Store deterministic feedback using the existing schema for compatibility.
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection("userProgress")
          .doc(user.uid)
          .set({
            "modules": {
              widget.moduleId: {
                "quizScore": score,
                "quizCompleted": true,
                "quizTakenAt": FieldValue.serverTimestamp(),
                "answers": selectedAnswers.map(
                  (key, value) => MapEntry(key.toString(), value),
                ),
                "aiReview": aiReview,
              },
            },
          }, SetOptions(merge: true));
    }

    _showResult(score);
  }

  // ---------------------------------------
  // Local, rule-based review (not AI).
  String _generateLocalReview(int score) {
    final mistakes = <String>[];
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      if (selectedAnswers[i] != q['correctIndex']) {
        mistakes.add('Q${i + 1}: ${q['options'][q['correctIndex']]}');
      }
    }
    return 'Strengths: Score $score%.\nMistakes Explained: ${mistakes.isEmpty ? 'None' : mistakes.join('; ')}\nPersonalized Improvement Suggestions: Review missed questions and retry.';
  }

  // ---------------------------------------
  // RESULT POPUP
  // ---------------------------------------
  void _showResult(int score) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Quiz Completed!"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Text("Your Score: $score%")],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------
  // UI
  // ---------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("${widget.moduleName} Quiz")),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final q = questions[index];

                return Card(
                  margin: EdgeInsets.only(bottom: 20),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (q["scenario"].toString().trim().isNotEmpty)
                          Text(
                            "Scenario: ${q["scenario"]}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),

                        SizedBox(height: 10),
                        Text(
                          q["question"],
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 10),

                        RadioGroup<int>(
                          groupValue: selectedAnswers[index],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => selectedAnswers[index] = value);
                            }
                          },
                          child: Column(
                            children: List.generate(
                              q["options"].length,
                              (i) => RadioListTile<int>(
                                title: Text(q["options"][i]),
                                value: i,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _submitQuiz,
          child: Text("Submit Quiz"),
        ),
      ),
    );
  }
}
