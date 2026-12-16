import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emergency_alert_app/screens/admin/StudentDetailScreen.dart';
import 'package:emergency_alert_app/screens/admin/teacher_drawer.dart';
import 'package:flutter/material.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  String searchQuery = "";
  bool _isSearching = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: TeacherDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.indigo,
        elevation: 0,
        title: const Text(
          "Teacher Dashboard",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 22,
            color: Colors.indigo,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.indigo),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) searchQuery = "";
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Welcome Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            color: Colors.white,
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.indigo,
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Welcome, Teacher!",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 4),
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .where('role', isEqualTo: 'student')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Text(
                            "Loading...",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          );
                        }
                        return Text(
                          "${snapshot.data!.docs.length} students enrolled",
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.indigo,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Dashboard Cards - FIXED: Using ConstrainedBox to prevent overflow
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: 140, // Fixed maximum height
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('users').snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.indigo,
                      ),
                    );
                  }

                  final users = snap.data!.docs;
                  final students = users
                      .where((doc) => (doc.data() as Map)['role'] == 'student')
                      .toList();

                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('userProgress')
                        .snapshots(),
                    builder: (context, progressSnap) {
                      if (!progressSnap.hasData) {
                        return Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.indigo,
                          ),
                        );
                      }

                      final progressDocs = progressSnap.data!.docs;

                      int totalVideos = 0;
                      int completedVideos = 0;
                      int totalScore = 0;
                      int quizCount = 0;

                      for (var doc in progressDocs) {
                        final data = doc.data() as Map<String, dynamic>;
                        if (!data.containsKey("modules")) continue;

                        final modules = data["modules"] as Map<String, dynamic>;

                        modules.forEach((key, module) {
                          // Calculate total videos
                          int tv = 0;
                          if (module["totalVideos"] is int) {
                            tv = module["totalVideos"];
                          } else if (module["totalVideos"] is num) {
                            tv = (module["totalVideos"] as num).toInt();
                          }
                          totalVideos += tv;

                          // Calculate completed videos
                          final List watched = (module["completedVideos"] is List)
                              ? module["completedVideos"]
                              : [];
                          completedVideos += watched.length;

                          // Calculate quiz scores
                          int qs = 0;
                          if (module["quizScore"] is int) {
                            qs = module["quizScore"];
                          } else if (module["quizScore"] is num) {
                            qs = (module["quizScore"] as num).toInt();
                          }

                          if (module["quizCompleted"] == true) {
                            totalScore += qs;
                            quizCount++;
                          }
                        });
                      }

                      double avgProgress = totalVideos == 0
                          ? 0
                          : (completedVideos / totalVideos) * 100;

                      double avgScore = quizCount == 0 ? 0 : (totalScore / quizCount);

                      return Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              title: "Students",
                              value: students.length.toString(),
                              subtitle: "Enrolled",
                              icon: Icons.people_alt_rounded,
                              color: Colors.blue.shade50,
                              iconColor: Colors.blue,
                              valueColor: Colors.blue.shade800,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _statCard(
                              title: "Avg Score",
                              value: "${avgScore.toStringAsFixed(1)}%",
                              subtitle: "Performance",
                              icon: Icons.workspace_premium_rounded,
                              color: Colors.orange.shade50,
                              iconColor: Colors.orange,
                              valueColor: Colors.orange.shade800,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _statCard(
                              title: "Progress",
                              value: "${avgProgress.toStringAsFixed(1)}%",
                              subtitle: "Overall",
                              icon: Icons.trending_up_rounded,
                              color: Colors.green.shade50,
                              iconColor: Colors.green,
                              valueColor: Colors.green.shade800,
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // Alternative: Using a SizedBox with fixed height (simpler solution)
          // SizedBox(
          //   height: 140,
          //   child: Padding(
          //     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          //     child: ... // Your stream builder content
          //   ),
          // ),

          // Search Bar (Conditional)
          if (_isSearching)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.1),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search students by name...",
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onChanged: (value) {
                    setState(() => searchQuery = value.toLowerCase());
                  },
                ),
              ),
            ),

          // Student List Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Students",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.indigo,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .where('role', isEqualTo: 'student')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Text(
                          "0",
                          style: TextStyle(
                            color: Colors.indigo,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      }
                      return Text(
                        "${snapshot.data!.docs.length}",
                        style: const TextStyle(
                          color: Colors.indigo,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Student List
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 20,
                    offset: Offset(0, -5),
                  ),
                ],
              ),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.indigo,
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  final students = docs.where((doc) {
                    final d = doc.data() as Map<String, dynamic>;
                    if (!d.containsKey("role") || d['role'] != 'student') {
                      return false;
                    }
                    final name = (d['name'] ?? "").toLowerCase();
                    final email = (d['email'] ?? "").toLowerCase();
                    return name.contains(searchQuery) || 
                           email.contains(searchQuery);
                  }).toList();

                  if (students.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 80,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            searchQuery.isEmpty
                                ? "No students enrolled yet"
                                : "No students found",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          if (searchQuery.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                setState(() => searchQuery = "");
                              },
                              child: const Text(
                                "Clear search",
                                style: TextStyle(color: Colors.indigo),
                              ),
                            ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    itemCount: students.length,
                    itemBuilder: (context, i) {
                      final data = students[i].data() as Map<String, dynamic>;
                      final name = data['name'] ?? "Student";
                      final email = data['email'] ?? "";
                      final createdAt = data['createdAt'] != null
                          ? (data['createdAt'] as Timestamp).toDate()
                          : null;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.1),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.indigo.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.person_outline,
                              size: 24,
                              color: Colors.indigo,
                            ),
                          ),
                          title: Text(
                            name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                email,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              if (createdAt != null)
                                Text(
                                  "Joined: ${createdAt.day}/${createdAt.month}/${createdAt.year}",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                            ],
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.indigo.shade50,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                              color: Colors.indigo,
                            ),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StudentDetailScreen(
                                  studentId: students[i].id,
                                  studentData: data,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Enhanced Dashboard Card - FIXED: Better sizing and text handling
/// Fixed Dashboard Card - Proper sizing with constraints
Widget _statCard({
  required String title,
  required String value,
  required String subtitle,
  required IconData icon,
  required Color color,
  required Color iconColor,
  required Color valueColor,
}) {
  return Container(
    constraints: BoxConstraints(
      minHeight: 110, // Minimum height
      maxHeight: 120, // Maximum height
    ),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: 0.3),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Icon Container - Fixed size
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          
          // Text Content - Fixed with FittedBox for scaling
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Value - Will scale down if too large
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: valueColor,
                    height: 1.1,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              // Title - Fixed size with ellipsis
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              // Subtitle - Fixed size with ellipsis
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.grey.shade600,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}


}