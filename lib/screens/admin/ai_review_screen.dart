import 'package:flutter/material.dart';

class AIReviewScreen extends StatelessWidget {
  final String moduleName;
  final String reviewText;

  const AIReviewScreen({super.key,
    required this.moduleName,
    required this.reviewText,
  });

  /// ------------------------------------------------------------
  /// CLEAN RAW REVIEW TEXT → Remove markdown symbols
  /// ------------------------------------------------------------
  String cleanText(String t) {
    return t
        .replaceAll("**", "")
        .replaceAll("*", "")
        .replaceAll("#", "")
        .replaceAll("_", "")
        .replaceAll("```", "")
        .replaceAll("`", "")
        .trim();
  }

  /// ------------------------------------------------------------
  /// Extract sections from the quiz review
  /// ------------------------------------------------------------
  Map<String, String> extractParts(String text) {
    text = cleanText(text);

    String strengths = "";
    String mistakes = "";
    String suggestions = "";

    if (text.contains("Strengths:")) {
      strengths =
          text.split("Strengths:")[1].split("Mistakes Explained:")[0].trim();
    }

    if (text.contains("Mistakes Explained:")) {
      mistakes = text
          .split("Mistakes Explained:")[1]
          .split("Personalized Improvement Suggestions:")[0]
          .trim();
    }

    if (text.contains("Personalized Improvement Suggestions:")) {
      suggestions = text.split("Personalized Improvement Suggestions:")[1].trim();
    }

    return {
      "strengths": strengths.isEmpty ? "No strengths detected." : strengths,
      "mistakes": mistakes.isEmpty ? "No major mistakes found." : mistakes,
      "suggestions": suggestions.isEmpty
          ? "Keep studying and practicing the module."
          : suggestions,
    };
  }

  /// ------------------------------------------------------------
  /// Format module name for display
  /// ------------------------------------------------------------
  String _formatModuleName(String name) {
    return name
        .replaceAll("_", " ")
        .split(" ")
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(" ");
  }

  @override
  Widget build(BuildContext context) {
    final parts = extractParts(reviewText);
    final formattedModuleName = _formatModuleName(moduleName);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.indigo,
        elevation: 0,
        title: Text(
          "Quiz Feedback",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Colors.indigo,
          ),
        ),
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.indigo),
      ),
      body: Column(
        children: [
          // Header Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.indigo,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formattedModuleName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "AI-Powered Performance Analysis",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Review Sections
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Strengths Card
                    _sectionCard(
                      icon: Icons.thumb_up_alt_rounded,
                      title: "Strengths",
                      subtitle: "What you did well",
                      color: Colors.green,
                      backgroundColor: Colors.green.shade50,
                      text: parts["strengths"]!,
                    ),
                    const SizedBox(height: 12),

                    // Mistakes Card
                    _sectionCard(
                      icon: Icons.error_outline_rounded,
                      title: "Areas to Improve",
                      subtitle: "Common mistakes & errors",
                      color: Colors.orange,
                      backgroundColor: Colors.orange.shade50,
                      text: parts["mistakes"]!,
                    ),
                    const SizedBox(height: 12),

                    // Suggestions Card
                    _sectionCard(
                      icon: Icons.lightbulb_outline_rounded,
                      title: "Suggestions",
                      subtitle: "Personalized recommendations",
                      color: Colors.indigo,
                      backgroundColor: Colors.indigo.shade50,
                      text: parts["suggestions"]!,
                    ),
        
                  ],
                ),
              ),
            ),
          ),

          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.black12, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.indigo,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: Colors.indigo.shade300),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text(
                      "Share",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onPressed: () {
                      // Share functionality
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text(
                      "Back to Student",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ------------------------------------------------------------
  /// ENHANCED SECTION CARD - Fixed overflow issues
  /// ------------------------------------------------------------
  Widget _sectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color backgroundColor,
    required String text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Icon
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 22, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: color.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Divider
            Divider(
              color: color.withValues(alpha: 0.2),
              height: 1,
            ),
            const SizedBox(height: 12),

            // Content
            Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}