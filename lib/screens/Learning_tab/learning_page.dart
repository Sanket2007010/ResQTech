// ignore_for_file: deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emergency_alert_app/screens/Learning_tab/adventure_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LearningPage extends StatefulWidget {
  final User user;

  const LearningPage({super.key, required this.user});

  @override
  _LearningPageState createState() => _LearningPageState();
}

class _LearningPageState extends State<LearningPage> {
  List<DisasterModule> _modules = [];
  bool _isLoadingModules = true;

  // Fetch modules dynamically from Firestore
  @override
  void initState() {
    super.initState();
    _loadModulesFromFirestore();
  }

  Future<void> _loadModulesFromFirestore() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("modules")
        .orderBy("order")
        .get();

    setState(() {
      _modules = snapshot.docs.map((doc) {
        return DisasterModule(
          name: doc["title"], // "Earthquake Adventure"
          icon: Icons.explore, // ICON FIXED (Firestore stores emoji only)
          color: Colors.orange, // color based on moduleId (we assign here)
          description: doc["description"], // "Become an Earthquake Explorer!"
          topics: const [], // we will fill topics later
          heroImage: doc["icon"], // emoji like 🌍
        );
      }).toList();

      // Assign custom colors based on moduleName
      for (var m in _modules) {
        if (m.name.contains("Earthquake")) {
          m.color = Colors.orange;
        } else if (m.name.contains("Flood")) {
          m.color = Colors.blue;
        } else if (m.name.contains("Landslide")) {
          m.color = Colors.green;
        }
      }

      _isLoadingModules = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF0F9FF),
      body: CustomScrollView(
        slivers: [
          // Header with gradient and fun design
          SliverAppBar(
            expandedHeight: 200,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4F46E5), Color(0xFF7E22CE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -30,
                      top: -30,
                      child: Icon(
                        Icons.security,
                        size: 150,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.school, size: 50, color: Colors.white),
                          SizedBox(height: 10),
                          Text(
                            'Safety Adventure Academy',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'ComicNeue',
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Learn. Play. Stay Safe!',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            backgroundColor: Color(0xFF4F46E5),
            pinned: true,
            snap: false,
            floating: false,
          ),

          // Main content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // Welcome Card with fun design
                  _buildWelcomeCard(),

                  SizedBox(height: 30),

                  // Progress Section with fun icons
                  _buildProgressSection(),

                  SizedBox(height: 30),

                  // Adventure Modules Section
                  _buildAdventureModules(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF6B6B), Color(0xFFFFA36B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ready for Adventure, ${widget.user.displayName?.split(' ')[0] ?? 'Explorer'}?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'ComicNeue',
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Complete fun missions to become a Safety Superhero! Each module is a new adventure waiting for you.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 15),
          Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.auto_awesome, size: 30, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🏆 Your Adventure Progress',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
            fontFamily: 'ComicNeue',
          ),
        ),
        SizedBox(height: 15),
        Row(
          children: [
            _buildProgressCircle(
              'Completed',
              '0',
              Colors.green,
              Icons.check,
              'Stars Earned',
            ),
            _buildProgressCircle(
              'In Progress',
              '0',
              Colors.orange,
              Icons.autorenew,
              'Quests Active',
            ),
            _buildProgressCircle(
              'Pending',
              '3',
              Colors.blue,
              Icons.explore,
              'New Adventures',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressCircle(
    String title,
    String value,
    Color color,
    IconData icon,
    String subtitle,
  ) {
    return Expanded(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.1),
                  border: Border.all(color: color.withValues(alpha: 0.3), width: 3),
                ),
              ),
              Column(
                children: [
                  Icon(icon, color: color, size: 24),
                  SizedBox(height: 5),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAdventureModules() {
    if (_isLoadingModules) {
      return Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🎯 Your Safety Adventures',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
            fontFamily: 'ComicNeue',
          ),
        ),
        SizedBox(height: 6),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.purple.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${_modules.length} cool missions',
            style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(height: 15),

        ..._modules.map((module) => _buildAdventureCard(module)),
      ],
    );
  }

  Widget _buildAdventureCard(DisasterModule module) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            _navigateToAdventureDetail(module);
          },
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  module.color.withValues(alpha: 0.1),
                  module.color.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                // Emoji/Icon Container
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: module.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Center(
                    child: Text(
                      module.heroImage,
                      style: TextStyle(fontSize: 30),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                          fontFamily: 'ComicNeue',
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        module.description,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: module.topics
                            .take(2)
                            .map(
                              (topic) => Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: module.color.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  topic,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: module.color,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 16, color: module.color),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToAdventureDetail(DisasterModule module) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AdventureDetailPage(module: module),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          var curve = Curves.easeInOut;
          var tween = Tween(
            begin: 0.0,
            end: 1.0,
          ).chain(CurveTween(curve: curve));
          return FadeTransition(opacity: animation.drive(tween), child: child);
        },
        transitionDuration: Duration(milliseconds: 300),
      ),
    );
  }
}
