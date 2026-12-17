// ignore_for_file: prefer_const_constructors, unnecessary_cast
import 'package:emergency_alert_app/screens/admin/teacher_dashboard.dart';
import 'package:emergency_alert_app/screens/Emergency_tab/auth_screen.dart';
import 'package:emergency_alert_app/screens/Emergency_tab/profile_setup_screen.dart';
import 'package:emergency_alert_app/screens/home_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import '/firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(MyApp());
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Connected mode is not configured. Run lib/main.dart for the offline demo.',
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Emergency Alert App',
      theme: ThemeData(primarySwatch: Colors.red),
      debugShowCheckedModeBanner: false,
      home: StartDecider(),
    );
  }
}

/// Widget that decides where to send the user at startup.
/// Shows a loading indicator while it fetches the Firestore user doc.
class StartDecider extends StatefulWidget {
  const StartDecider({super.key});
  @override
  _StartDeciderState createState() => _StartDeciderState();
}

class _StartDeciderState extends State<StartDecider> {
  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        // Not signed in -> AuthScreen
        _pushAndReplace(AuthScreen());
        return;
      }

      // Signed in -> fetch user doc safely
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid);

      final snapshot = await docRef.get();

      if (!snapshot.exists) {
        // No user doc yet -> might need profile setup
        _pushAndReplace(ProfileSetupPage(isGoogleSignIn: false));
        return;
      }

      final data = snapshot.data() as Map<String, dynamic>? ?? {};

      final role = data.containsKey('role')
          ? (data['role']?.toString() ?? '')
          : '';
      final name = (data['name'] ?? '').toString();

      if (role == 'teacher') {
        _pushAndReplace(TeacherDashboard());
        return;
      }

      // If user doesn't have name, send to profile setup
      if (name.isEmpty) {
        _pushAndReplace(ProfileSetupPage(isGoogleSignIn: false));
        return;
      }

      // Default student flow
      _pushAndReplace(HomePage(user: currentUser));
    } catch (e) {
      // On error, go to AuthScreen (safe fallback) and print error
      debugPrint('Startup routing error: $e');
      _pushAndReplace(AuthScreen());
    }
  }

  void _pushAndReplace(Widget target) {
    // Use WidgetsBinding to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => target));
    });
  }

  @override
  Widget build(BuildContext context) {
    // Simple splash / loader
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Checking session...'),
          ],
        ),
      ),
    );
  }
}
