// ignore_for_file: deprecated_member_use, unnecessary_brace_in_string_interps, file_names

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emergency_alert_app/screens/Learning_tab/quiz_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class AdventureDetailPage extends StatefulWidget {
  final DisasterModule module;

  const AdventureDetailPage({super.key, required this.module});

  @override
  _AdventureDetailPageState createState() => _AdventureDetailPageState();
}

class _AdventureDetailPageState extends State<AdventureDetailPage> {
  final Map<int, bool> _completedChapters = {};
  List<ChapterVideo> _videos = [];
  bool _isVideosLoading = true;
  bool _isProgressLoading = true;

  Future<String> getVideoUrl(String path) async {
    Reference ref = FirebaseStorage.instance.ref().child(path);
    return await ref.getDownloadURL();
  }

  // moduleId (used in Firestore path) derived from module name
  String get moduleId => widget.module.name.toLowerCase().split(" ")[0];

  @override
  void initState() {
    super.initState();
    _loadVideosAndProgress();
  }

  Future<void> _loadVideosAndProgress() async {
    await _loadVideos();
    await _loadUserProgress();
  }

  Future<void> _loadVideos() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection("modules")
          .doc(moduleId)
          .collection("moduleContent")
          .orderBy("order")
          .get();

      List<ChapterVideo> loaded = snapshot.docs.map((doc) {
        return ChapterVideo(
          chapterTitle: doc["chapterTitle"] ?? "Untitled",
          videoUrl: doc["videoUrl"] ?? "",
          duration: doc["duration"] ?? "",
          description: doc["description"] ?? "",
          emoji: doc["emoji"] ?? "🎬",
        );
      }).toList();

      setState(() {
        _videos = loaded;
        _isVideosLoading = false;
      });
    } catch (e) {
      // If you get permission-denied here, check Firestore rules and that user is authenticated.
      setState(() {
        _videos = [];
        _isVideosLoading = false;
      });
      debugPrint("Error loading videos: $e");
    }
  }

  Future<void> _loadUserProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Not logged in — no progress to load
      setState(() {
        _isProgressLoading = false;
      });
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection("userProgress")
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        // no progress yet
        setState(() {
          _isProgressLoading = false;
        });
        return;
      }

      final data = doc.data();
      if (data == null) {
        setState(() {
          _isProgressLoading = false;
        });
        return;
      }

      // expecting structure: userProgress/{uid}.modules.{moduleId}.completedVideos -> list
      Map<String, dynamic>? modulesMap;
      if (data.containsKey("modules") && data["modules"] is Map) {
        modulesMap = Map<String, dynamic>.from(data["modules"]);
      } else {
        modulesMap = null;
      }

      if (modulesMap != null && modulesMap.containsKey(moduleId)) {
        final moduleInfo = modulesMap[moduleId];
        if (moduleInfo is Map && moduleInfo.containsKey("completedVideos")) {
          final completed = moduleInfo["completedVideos"];
          if (completed is List) {
            // mark indices true
            setState(() {
              for (var idx in completed) {
                if (idx is int) _completedChapters[idx] = true;
              }
            });
          }
        }
      } else if (data.containsKey(moduleId) && data[moduleId] is Map) {
        // backwards-compatibility with structure where module stored at root (older style)
        final moduleInfo = Map<String, dynamic>.from(data[moduleId]);
        final completed = moduleInfo["completedVideos"];
        if (completed is List) {
          setState(() {
            for (var idx in completed) {
              if (idx is int) _completedChapters[idx] = true;
            }
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading user progress: $e");
    } finally {
      setState(() {
        _isProgressLoading = false;
      });
    }
  }

  void _markChapterCompleted(int index) async {
    // Guard
    if (index < 0) return;

    setState(() {
      _completedChapters[index] = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final completedList = _completedChapters.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    final moduleInfo = {
      "completedVideos": completedList,
      "totalVideos": _videos.length,
      "updatedAt": FieldValue.serverTimestamp(),
      "badge": (completedList.length == _videos.length)
          ? "Completed"
          : "In Progress",
    };

    try {
      await FirebaseFirestore.instance
          .collection("userProgress")
          .doc(user.uid)
          .set({
            "modules": {moduleId: moduleInfo},
          }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error saving progress: $e");
    }
  }

  int get _completedCount {
    return _completedChapters.values.where((completed) => completed).length;
  }

  double get _progressPercentage {
    if (_videos.isEmpty) return 0.0;
    return _completedCount / _videos.length;
  }

  void _playVideo(ChapterVideo video, int chapterIndex) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            VideoPlayerPage(
              video: video,
              moduleColor: widget.module.color,
              onVideoCompleted: () => _markChapterCompleted(chapterIndex),
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          var curve = Curves.easeInOutBack;
          var tween = Tween(
            begin: 0.0,
            end: 1.0,
          ).chain(CurveTween(curve: curve));
          return ScaleTransition(scale: animation.drive(tween), child: child);
        },
        transitionDuration: Duration(milliseconds: 600),
      ),
    );
  }

  Widget _buildQuizButton() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                QuizPage(moduleId: moduleId, moduleName: widget.module.name),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [widget.module.color, Colors.purpleAccent],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: widget.module.color.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.quiz, color: Colors.white, size: 24),
            SizedBox(width: 12),
            Text(
              "Start Final Quiz",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: "ComicNeue",
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // show combined loading if videos or progress still loading
    final loading = _isVideosLoading || _isProgressLoading;

    final videos = _videos;
    return Scaffold(
      backgroundColor: Color(0xFFF0F9FF),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 280,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            widget.module.color,
                            Color.lerp(
                              widget.module.color,
                              Colors.purple,
                              0.3,
                            )!,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -40,
                            top: -40,
                            child: Icon(
                              Icons.auto_awesome,
                              size: 180,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          Positioned(
                            left: -30,
                            bottom: -30,
                            child: Icon(
                              Icons.star,
                              size: 120,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(25),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white.withValues(alpha: 0.3),
                                        Colors.white.withValues(alpha: 0.1),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.5),
                                      width: 3,
                                    ),
                                  ),
                                  child: Text(
                                    widget.module.heroImage,
                                    style: TextStyle(fontSize: 60),
                                  ),
                                ),
                                SizedBox(height: 20),
                                Text(
                                  widget.module.name,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'ComicNeue',
                                    shadows: [
                                      Shadow(
                                        blurRadius: 10,
                                        color: Colors.black.withValues(alpha: 0.3),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('🎬 ', style: TextStyle(fontSize: 20)),
                                    Text(
                                      'Video Learning Adventure',
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.9),
                                        fontSize: 18,
                                        fontFamily: 'ComicNeue',
                                      ),
                                    ),
                                    Text(' 🎬', style: TextStyle(fontSize: 20)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  backgroundColor: widget.module.color,
                  pinned: true,
                  snap: false,
                  floating: false,
                  actions: [
                    IconButton(
                      icon: Icon(Icons.share, color: Colors.white, size: 28),
                      onPressed: () {},
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        _buildWelcomeCard(),
                        SizedBox(height: 25),
                        _buildProgressIndicator(videos.length),
                        SizedBox(height: 30),
                        if (_completedCount >= 2) _buildQuizButton(),

                        SizedBox(height: 20),

                        _buildChaptersHeader(videos.length),
                      ],
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    return _buildVideoChapterCard(videos[index], index);
                  }, childCount: videos.length),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 30)),
              ],
            ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFD166), Color(0xFFFF9E6D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.4),
            blurRadius: 15,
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
                Row(
                  children: [
                    Text('🚀 ', style: TextStyle(fontSize: 18)),
                    Text(
                      'Ready to Explore?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'ComicNeue',
                        shadows: [
                          Shadow(
                            blurRadius: 5,
                            color: Colors.black.withValues(alpha: 0.2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  widget.module.description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 15),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: Icon(Icons.rocket_launch, size: 35, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(int totalVideos) {
    return Container(
      padding: EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.white, Color(0xFFE3F2FD)]),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.blue.withValues(alpha: 0.2), width: 2),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      widget.module.color.withValues(alpha: 0.2),
                      widget.module.color.withValues(alpha: 0.1),
                    ],
                  ),
                  border: Border.all(
                    color: widget.module.color.withValues(alpha: 0.3),
                    width: 3,
                  ),
                ),
              ),
              SizedBox(
                width: 80,
                height: 80,
                child: CircularProgressIndicator(
                  value: _progressPercentage,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _progressPercentage == 1.0
                        ? Colors.green
                        : widget.module.color,
                  ),
                  strokeWidth: 8,
                ),
              ),
              Column(
                children: [
                  Text(
                    '${(_progressPercentage * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _progressPercentage == 1.0
                          ? Colors.green
                          : widget.module.color,
                      fontFamily: 'ComicNeue',
                    ),
                  ),
                  Text(
                    'Complete!',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('🏆 ', style: TextStyle(fontSize: 18)),
                    Text(
                      'Your Progress',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                        fontFamily: 'ComicNeue',
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'You\'ve completed $_completedCount of $totalVideos adventures!',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                SizedBox(height: 15),
                LinearProgressIndicator(
                  value: _progressPercentage,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _progressPercentage == 1.0
                        ? Colors.green
                        : widget.module.color,
                  ),
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Keep going!',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${_completedCount}/$totalVideos',
                      style: TextStyle(
                        color: widget.module.color,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChaptersHeader(int totalVideos) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  widget.module.color,
                  Color.lerp(widget.module.color, Colors.purple, 0.3)!,
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: widget.module.color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.play_circle_filled, color: Colors.white, size: 20),
                SizedBox(width: 6),
                Text(
                  'Video Chapters',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'ComicNeue',
                  ),
                ),
              ],
            ),
          ),
          Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.module.color.withValues(alpha: 0.3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              '$totalVideos fun lessons!',
              style: TextStyle(
                color: widget.module.color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                fontFamily: 'ComicNeue',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoChapterCard(ChapterVideo video, int index) {
    final isCompleted = _completedChapters[index] ?? false;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(25),
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: () {
            _playVideo(video, index);
          },
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isCompleted
                    ? [Color(0xFF4CAF50), Color(0xFF8BC34A)]
                    : [Colors.white, Color(0xFFF5F5F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
              border: isCompleted
                  ? Border.all(color: Colors.green.withValues(alpha: 0.5), width: 3)
                  : Border.all(
                      color: widget.module.color.withValues(alpha: 0.2),
                      width: 2,
                    ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isCompleted
                          ? [Colors.green, Colors.lightGreen]
                          : [
                              widget.module.color,
                              Color.lerp(
                                widget.module.color,
                                Colors.purple,
                                0.3,
                              )!,
                            ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color:
                            (isCompleted ? Colors.green : widget.module.color)
                                .withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: isCompleted
                        ? Icon(Icons.check, color: Colors.white, size: 30)
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(video.emoji, style: TextStyle(fontSize: 24)),
                              Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isCompleted
                                  ? Colors.green.withValues(alpha: 0.2)
                                  : widget.module.color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Chapter ${index + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isCompleted
                                    ? Colors.green
                                    : widget.module.color,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'ComicNeue',
                              ),
                            ),
                          ),
                          if (isCompleted) ...[
                            SizedBox(width: 8),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check,
                                    size: 12,
                                    color: Colors.green,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'COMPLETED!',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          Spacer(),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              video.duration,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        video.chapterTitle,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                          fontFamily: 'ComicNeue',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 6),
                      Text(
                        video.description,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontFamily: 'ComicNeue',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                Container(
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isCompleted
                          ? [Colors.green, Colors.lightGreen]
                          : [
                              widget.module.color,
                              Color.lerp(
                                widget.module.color,
                                Colors.orange,
                                0.3,
                              )!,
                            ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color:
                            (isCompleted ? Colors.green : widget.module.color)
                                .withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    isCompleted ? Icons.replay : Icons.play_arrow,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Video Player Page (child) — only notifies parent when completed via callback
class VideoPlayerPage extends StatefulWidget {
  final ChapterVideo video;
  final Color moduleColor;
  final VoidCallback? onVideoCompleted;

  const VideoPlayerPage({
    super.key,
    required this.video,
    required this.moduleColor,
    this.onVideoCompleted,
  });

  @override
  _VideoPlayerPageState createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage>
    with SingleTickerProviderStateMixin {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isLoading = true;
  bool _hasError = false;
  bool _videoCompleted = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _animationController.forward();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      _videoPlayerController = VideoPlayerController.network(
        widget.video.videoUrl,
      );
      await _videoPlayerController.initialize();

      _videoPlayerController.addListener(() {
        if (_videoPlayerController.value.position >=
                _videoPlayerController.value.duration &&
            !_videoCompleted) {
          setState(() {
            _videoCompleted = true;
          });
          // notify parent (which will save progress)
          widget.onVideoCompleted?.call();
          _animationController.reset();
          _animationController.forward();
        }
      });

      setState(() {
        _chewieController = ChewieController(
          videoPlayerController: _videoPlayerController,
          autoPlay: true,
          looping: false,
          aspectRatio: _videoPlayerController.value.aspectRatio,
          materialProgressColors: ChewieProgressColors(
            playedColor: widget.moduleColor,
            handleColor: Colors.white,
            backgroundColor: Colors.grey[600]!,
            bufferedColor: Colors.grey[400]!,
          ),
          placeholder: Container(
            color: Colors.grey[900],
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      widget.moduleColor,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Loading adventure...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          autoInitialize: true,
          showControls: true,
          allowFullScreen: true,
          allowMuting: true,
          allowPlaybackSpeedChanging: true,
        );
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Video init error: $e");
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    try {
      _videoPlayerController.dispose();
    } catch (_) {}
    _chewieController?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black, Colors.grey[900]!],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.moduleColor.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.video.chapterTitle,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'ComicNeue',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Safety Adventure Time!',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontFamily: 'ComicNeue',
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_videoCompleted)
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.green, Colors.lightGreen],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withValues(alpha: 0.5),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.celebration,
                              color: Colors.white,
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'COMPLETED!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'ComicNeue',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black, Colors.grey[900]!],
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                widget.moduleColor,
                              ),
                              strokeWidth: 6,
                            ),
                            SizedBox(height: 20),
                            Text(
                              'Loading your adventure...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'ComicNeue',
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _hasError
                  ? Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black, Colors.grey[900]!],
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.sentiment_dissatisfied,
                              size: 80,
                              color: Colors.red,
                            ),
                            SizedBox(height: 20),
                            Text(
                              'Oops! Adventure Not Found',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontFamily: 'ComicNeue',
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Let\'s try that again',
                              style: TextStyle(
                                color: Colors.white70,
                                fontFamily: 'ComicNeue',
                              ),
                            ),
                            SizedBox(height: 30),
                            ElevatedButton(
                              onPressed: _initializeVideo,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: widget.moduleColor,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 30,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: Text(
                                'Try Again',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'ComicNeue',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Stack(
                      children: [
                        Chewie(controller: _chewieController!),
                        if (_videoCompleted)
                          Container(
                            color: Colors.black.withValues(alpha: 0.7),
                            child: Center(
                              child: ScaleTransition(
                                scale: _scaleAnimation,
                                child: Container(
                                  padding: EdgeInsets.all(30),
                                  margin: EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Colors.green, Colors.lightGreen],
                                    ),
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.green.withValues(alpha: 0.5),
                                        blurRadius: 20,
                                        offset: Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.celebration,
                                        size: 60,
                                        color: Colors.white,
                                      ),
                                      SizedBox(height: 20),
                                      Text(
                                        'Awesome! 🎉',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'ComicNeue',
                                        ),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        'Chapter Completed!',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontFamily: 'ComicNeue',
                                        ),
                                      ),
                                      SizedBox(height: 20),
                                      ElevatedButton(
                                        onPressed: () => Navigator.pop(context),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 30,
                                            vertical: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Continue Learning',
                                          style: TextStyle(
                                            color: Colors.green,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'ComicNeue',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            if (!_isLoading && !_hasError)
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.grey[900]!, Colors.black],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: widget.moduleColor.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            widget.video.emoji,
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Now Playing:',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'ComicNeue',
                          ),
                        ),
                        Spacer(),
                        Row(
                          children: [
                            Icon(Icons.timer, size: 16, color: Colors.white70),
                            SizedBox(width: 4),
                            Text(
                              widget.video.duration,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontFamily: 'ComicNeue',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      widget.video.chapterTitle,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'ComicNeue',
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      widget.video.description,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontFamily: 'ComicNeue',
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ChapterVideo {
  final String chapterTitle;
  final String videoUrl;
  final String duration;
  final String description;
  final String emoji;

  ChapterVideo({
    required this.chapterTitle,
    required this.videoUrl,
    required this.duration,
    required this.description,
    required this.emoji,
  });
}

class DisasterModule {
  final String name;
  final IconData icon;
  late Color color; // avoid late init error by keeping final
  final String description;
  final List<String> topics;
  final String heroImage;

  DisasterModule({
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
    required this.topics,
    required this.heroImage,
  });
}
