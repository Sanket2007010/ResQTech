// ignore_for_file: unnecessary_null_comparison

import 'package:emergency_alert_app/screens/Emergency_tab/add_contact_dialog.dart';
import 'package:emergency_alert_app/screens/Emergency_tab/alert_screen.dart';
import 'package:emergency_alert_app/screens/Emergency_tab/auth_screen.dart';
import 'package:emergency_alert_app/screens/Emergency_tab/first_aid_screen.dart';
import 'package:emergency_alert_app/screens/Emergency_tab/hospital_screen.dart';
import 'package:emergency_alert_app/screens/Learning_tab/learning_page.dart';
import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  final User user;
  const HomePage({super.key, required this.user});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isSending = false;
  Map<String, dynamic>? _userData;
  bool _loadingUserData = true;
  int _currentIndex = 0;

  final List<Widget> _pages = [];

  @override
  void initState() {
    super.initState();
    _fetchUserData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _pages.addAll([
          _buildEmergencyTab(),
          LearningPage(user: widget.user),
        ]);
      });
    });
  }

  Widget _buildEmergencyTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Emergency Button
            Container(
              height: 185,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Stack(
                children: [
                  // Background with curved edges
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: LinearGradient(
                          colors: [Colors.red.shade700, Colors.red.shade500],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withValues(alpha: 0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Content
                  Positioned.fill(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(25),
                        onTap: _isSending ? null : sendPanicAlert,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 70,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Icon(Icons.emergency, size: 45, color: Colors.white),
                                  if (_isSending)
                                    CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _isSending ? 'SAVING RECORD...' : 'DEMO ALERT',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Demo record only — no emergency dispatch',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 12,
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

            const SizedBox(height: 24),

            // Contacts Section
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.teal.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.contacts,
                            size: 22,
                            color: Colors.teal,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          "Emergency Contacts",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                        const Spacer(),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .doc(FirebaseAuth.instance.currentUser!.uid)
                              .collection('contacts')
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              );
                            }
                            final contacts = snapshot.data?.docs ?? [];
                            if (contacts.length >= 3) {
                              return const SizedBox.shrink();
                            }

                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.teal,
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                onPressed: _showAddContactDialog,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildContactList(),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Quick Actions Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                "Quick Actions",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Quick Actions Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                _buildActionCard(
                  icon: Icons.local_hospital,
                  label: "Nearby Hospitals",
                  color: Colors.green,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NearbyHospitalsScreen(),
                    ),
                  ),
                ),
                _buildActionCard(
                  icon: Icons.medical_services,
                  label: "First Aid Guide",
                  color: Colors.orange,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FirstAidScreen(),
                    ),
                  ),
                ),
                _buildActionCard(
                  icon: Icons.history,
                  label: "Alert History",
                  color: Colors.purple,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AlertsListPage(),
                    ),
                  ),
                ),
                _buildActionCard(
                  icon: Icons.phone,
                  label: "Emergency Numbers",
                  color: Colors.red,
                  onTap: () => showEmergencyPopup(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.1),
                color.withValues(alpha: 0.05),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _fetchUserData() async {
    final user = widget.user;

    print("here$user");
    if (user == null) {
      setState(() {
        _loadingUserData = false;
      });
      return;
    }

    try {
      QuerySnapshot querySnapshot;

      if (user.providerData.any((info) => info.providerId == 'google.com')) {
        final email = user.email;
        if (email == null) {
          throw Exception('Google user has no email');
        }
        querySnapshot = await FirebaseFirestore.instance
            .collection('users')
            .where('email', isEqualTo: email)
            .limit(1)
            .get();
        _userData = querySnapshot.docs.first.data() as Map<String, dynamic>?;
      } else {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        _userData = doc.data();
      }

      setState(() {
        _loadingUserData = false;
      });
    } catch (e) {
      print('Error fetching user data: $e');
      setState(() {
        _userData = null;
        _loadingUserData = false;
      });
    }
  }

  Future<void> _logoutUser() async {
    try {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(child: CircularProgressIndicator()),
      );

      await FirebaseAuth.instance.signOut();

      final googleSignIn = GoogleSignIn();
      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.signOut();
      }

      Navigator.pop(context);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => AuthScreen()),
        (Route<dynamic> route) => false,
      );
    } catch (e) {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error during logout: $e')),
      );
    }
  }

  void _showAddContactDialog() {
    showDialog(context: context, builder: (context) => AddContactDialog());
  }

  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Location services are disabled. Please enable the services',
          ),
        ),
      );
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location permissions are denied')),
        );
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Location permissions are permanently denied, we cannot request permissions.',
          ),
        ),
      );
      return false;
    }

    return true;
  }

  Future<void> sendPanicAlert() async {
    setState(() {
      _isSending = true;
    });

    print('⏳ Starting panic alert process...');

    bool hasPermission = await _handleLocationPermission();
    print('🔐 Location permission: $hasPermission');
    if (!hasPermission) {
      setState(() => _isSending = false);
      _showErrorDialog('❌ Location permission denied. Cannot send alert.');
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("User not logged in");

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      String address = await getAddressFromLatLng(
        position.latitude,
        position.longitude,
      );

      await FirebaseFirestore.instance.collection('alerts').add({
        'userId': user.uid,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'address': address,
        'timestamp': Timestamp.now(),
        'status': 'active',
      });
      print('💾 Alert saved to Firestore');

      _showSuccessDialog(address);
    } catch (e) {
      print('🚨 Error in sendPanicAlert: $e');
      _showErrorDialog('❌ Failed to send alert:\n$e');
    } finally {
      setState(() => _isSending = false);
      print('🏁 Panic alert process finished.');
    }
  }

  void _showSuccessDialog(String address) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('Alert record saved', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Record saved to your configured database only. No messages were sent.',
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on, color: Colors.red, size: 16),
                  SizedBox(width: 8),
                  Expanded(child: Text(address, style: TextStyle(fontSize: 12))),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.error, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text('Error', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  Future<String> getAddressFromLatLng(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;


        List<String> parts = [];

        if (place.street != null && place.street!.trim().isNotEmpty) {
          parts.add(place.street!.trim());
        }
        if (place.locality != null && place.locality!.trim().isNotEmpty) {
          parts.add(place.locality!.trim());
        }
        if (place.postalCode != null && place.postalCode!.trim().isNotEmpty) {
          parts.add(place.postalCode!.trim());
        }
        if (place.country != null && place.country!.trim().isNotEmpty) {
          parts.add(place.country!.trim());
        }

        if (parts.isNotEmpty) {
          return parts.join(', ');
        } else {
          return 'Unknown location';
        }
      } else {
        return 'Unknown location';
      }
    } catch (e, stacktrace) {
      print(stacktrace);
      return 'Error fetching address';
    }
  }

  Widget _buildDrawerHeader() {
    return Container(
      height: 290,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
        ),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2),
        ],
      ),
      child: _loadingUserData
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ),
            )
          : _userData == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 40, color: Colors.white70),
                  SizedBox(height: 16),
                  Text(
                    'No user data available',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.8),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 38,
                        backgroundColor: Colors.white,
                        backgroundImage:
                            _userData!['photoUrl'] != null &&
                                _userData!['photoUrl'].isNotEmpty
                            ? NetworkImage(_userData!['photoUrl'])
                            : null,
                        child:
                            _userData!['photoUrl'] == null ||
                                _userData!['photoUrl'].isEmpty
                            ? Icon(
                                Icons.person,
                                size: 40,
                                color: Colors.blueGrey[300],
                              )
                            : null,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _userData!['name'] ?? 'No Name',
                            style: TextStyle(
                              fontSize: 22,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                          Text(
                            _userData!['email'] ?? 'No Email',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildInfoTile(
                        Icons.phone_rounded,
                        _userData!['number'] ?? 'No Phone',
                      ),
                      SizedBox(height: 12),
                      _buildInfoTile(
                        Icons.person_outline_rounded,
                        _userData!['gender'] ?? 'Not Specified',
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildInfoTile(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.white),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.white, fontSize: 15),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactList() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'User not logged in.',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Error loading contacts',
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
          );
        }

        final userDoc = snapshot.data;
        if (userDoc == null || !userDoc.exists) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'No data found for user.',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          );
        }

        final data = userDoc.data() as Map<String, dynamic>? ?? {};
        final contacts = data['contacts'] as List<dynamic>? ?? [];

        if (contacts.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(Icons.contacts, size: 40, color: Colors.grey.shade400),
                SizedBox(height: 8),
                Text(
                  'No emergency contacts',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                SizedBox(height: 4),
                Text(
                  'Add contacts to send emergency alerts',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: contacts.length,
          separatorBuilder: (_, _) => SizedBox(height: 8),
          itemBuilder: (context, index) {
            final contact = contacts[index] as Map<String, dynamic>;

            return Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.teal.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person, color: Colors.teal.shade800),
                ),
                title: Text(
                  contact['name'] ?? '',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact['relation'] ?? '', style: TextStyle(fontSize: 12)),
                    SizedBox(height: 2),
                    Text(
                      contact['phone'] ?? '',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                    ),
                  ],
                ),
                trailing: IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.redAccent.shade400, size: 20),
                  onPressed: () async {
                    try {
                      final userRef = FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid);

                      await userRef.update({
                        'contacts': FieldValue.arrayRemove([contact]),
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Contact deleted'),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to delete contact'),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      );
                    }
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _makePhoneCall(String phoneNumber) async {
    final Uri uri = Uri(scheme: 'tel', path: phoneNumber);

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open dialer: $e')),
      );
    }
  }

  void showEmergencyPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.emergency, color: Colors.red, size: 28),
                    SizedBox(width: 12),
                    Text(
                      "Emergency Numbers",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildEmergencyTile("Ambulance", "108", "🚑"),
                    _buildEmergencyTile("Fire Department", "101", "🔥"),
                    _buildEmergencyTile("Police", "100", "🚓"),
                    _buildEmergencyTile("Emergency", "112", "📞"),
                    _buildEmergencyTile("Women Helpline", "1091", "👩"),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, size: 18),
                    label: Text("Close"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade100,
                      foregroundColor: Colors.grey.shade800,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyTile(String label, String number, String emoji) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.red.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(emoji, style: TextStyle(fontSize: 16)),
          ),
        ),
        title: Text(label, style: TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text("Call $number", style: TextStyle(fontSize: 12)),
        trailing: Container(
          decoration: BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(Icons.call, color: Colors.white, size: 18),
            onPressed: () => _makePhoneCall(number),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _currentIndex == 0 ? 'Emergency Alert' : 'Learning Center',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        actions: _currentIndex == 0 ? [
          IconButton(
            icon: Badge(
              label: Text('3', style: TextStyle(color: Colors.white, fontSize: 10)),
              child: Icon(Icons.notifications, color: Colors.red),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AlertsListPage()),
            ),
          ),
        ] : null,
      ),
      drawer: Drawer(
        width: MediaQuery.of(context).size.width * 0.85,
        child: Column(
          children: [
            _buildDrawerHeader(),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.exit_to_app, color: Colors.red, size: 20),
                    ),
                    title: Text('Logout', style: TextStyle(color: Colors.red)),
                    onTap: _logoutUser,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: _pages.isEmpty 
          ? Center(child: CircularProgressIndicator())
          : _pages[_currentIndex],
          bottomNavigationBar: CurvedNavigationBar(
      currentIndex: _currentIndex,
      height: 70,
      items: [
        Icon(Icons.emergency),
        Icon(Icons.school),
      ],
      backgroundColor: const Color.fromARGB(255, 247, 240, 219),
      activeColor: Colors.blue,
      inactiveColor: const Color.fromARGB(255, 116, 116, 116),
      onTap: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
    ),
      floatingActionButton: _currentIndex == 0 ? FloatingActionButton(
        onPressed: () => showEmergencyPopup(context),
        child: Icon(Icons.emergency, color: Colors.white),
        backgroundColor: Colors.red,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ) : null,
    );
  }


}

// Custom Curved Navigation Bar
// Curved Bottom Navigation Bar - Enhanced Version
class CurvedNavigationBar extends StatefulWidget {
  final int currentIndex;
  final double height;
  final List<Widget> items;
  final Color backgroundColor;
  final Color activeColor;
  final Color inactiveColor;
  final Duration animationDuration;
  final Curve animationCurve;
  final Function(int) onTap;

  const CurvedNavigationBar({
    super.key,
    required this.currentIndex,
    this.height = 65,
    required this.items,
    this.backgroundColor = Colors.white,
    this.activeColor = Colors.blue,
    this.inactiveColor = Colors.grey,
    this.animationDuration = const Duration(milliseconds: 300),
    this.animationCurve = Curves.easeInOut,
    required this.onTap,
  });

  @override
  _CurvedNavigationBarState createState() => _CurvedNavigationBarState();
}

class _CurvedNavigationBarState extends State<CurvedNavigationBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: widget.animationCurve,
    );
    _animationController.forward();
  }

  @override
  void didUpdateWidget(CurvedNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        color: Colors.transparent,
      ),
      child: Column(
        children: [
          // Main navigation content
          Expanded(
            child: Stack(
              children: [
                // Background curve
                CustomPaint(
                  size: Size(MediaQuery.of(context).size.width, widget.height),
                  painter: _CurvedNavigationPainter(
                    currentIndex: widget.currentIndex,
                    itemCount: widget.items.length,
                    backgroundColor: widget.backgroundColor,
                    activeColor: widget.activeColor,
                    animation: _animation.value,
                  ),
                ),
                
                // Navigation items
                Row(
                  children: List.generate(widget.items.length, (index) {
                    final isActive = index == widget.currentIndex;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onTap(index),
                        behavior: HitTestBehavior.opaque,
                        child: SizedBox(
                          height: widget.height,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Animated icon container
                              AnimatedContainer(
                                duration: widget.animationDuration,
                                curve: widget.animationCurve,
                                width: isActive ? 50 : 40,
                                height: isActive ? 50 : 40,
                                decoration: BoxDecoration(
                                  color: isActive 
                                      ? widget.activeColor
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                  boxShadow: isActive
                                      ? [
                                          BoxShadow(
                                            color: widget.activeColor.withValues(alpha: 0.4),
                                            blurRadius: 8,
                                            offset: Offset(0, 3),
                                          ),
                                        ]
                                      : [],
                                ),
                                child: IconTheme(
                                  data: IconThemeData(
                                    color: isActive ? Colors.white : widget.inactiveColor,
                                    size: isActive ? 24 : 22,
                                  ),
                                  child: widget.items[index],
                                ),
                              ),
                              SizedBox(height: 4),
                              
                              // Label
                              AnimatedDefaultTextStyle(
                                duration: widget.animationDuration,
                                style: TextStyle(
                                  fontSize: isActive ? 12 : 11,
                                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                                  color: isActive ? widget.activeColor : widget.inactiveColor,
                                ),
                                child: Text(
                                  _getLabelForIndex(index),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          
          // Bottom safe area
          Container(
            height: MediaQuery.of(context).padding.bottom,
            color: widget.backgroundColor,
          ),
        ],
      ),
    );
  }

  String _getLabelForIndex(int index) {
    switch (index) {
      case 0: return 'Emergency';
      case 1: return 'Learning';
      default: return '';
    }
  }
}

class _CurvedNavigationPainter extends CustomPainter {
  final int currentIndex;
  final int itemCount;
  final Color backgroundColor;
  final Color activeColor;
  final double animation;

  _CurvedNavigationPainter({
    required this.currentIndex,
    required this.itemCount,
    required this.backgroundColor,
    required this.activeColor,
    required this.animation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = backgroundColor;
    final path = Path();
    
    final itemWidth = size.width / itemCount;
    final centerX = itemWidth * (currentIndex + 0.5);
    final curveHeight = 20.0 * animation;
    
    // Draw main background
    path.moveTo(0, size.height);
    path.lineTo(0, curveHeight);
    
    // Draw curved section for active item
    path.quadraticBezierTo(
      centerX - itemWidth * 0.7,
      curveHeight,
      centerX - itemWidth * 0.3,
      curveHeight * 2,
    );
    
    path.quadraticBezierTo(
      centerX,
      curveHeight * 3,
      centerX + itemWidth * 0.3,
      curveHeight * 2,
    );
    
    path.quadraticBezierTo(
      centerX + itemWidth * 0.7,
      curveHeight,
      size.width,
      curveHeight,
    );
    
    path.lineTo(size.width, size.height);
    path.close();
    
    canvas.drawPath(path, paint);
    
    // Draw active indicator dot
    final dotPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.fill;
    
    final dotRadius = 4.0 * animation;
    canvas.drawCircle(Offset(centerX, curveHeight * 0.5), dotRadius, dotPaint);
  }

  @override
  bool shouldRepaint(_CurvedNavigationPainter oldDelegate) {
    return oldDelegate.currentIndex != currentIndex ||
           oldDelegate.animation != animation;
  }
}

// Alternative Simple Curved Navigation Bar (if you prefer a simpler version)
class SimpleCurvedNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const SimpleCurvedNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          _buildNavItem(0, Icons.emergency, 'Emergency', context),
          _buildNavItem(1, Icons.school, 'Learning', context),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, BuildContext context) {
    final isActive = index == currentIndex;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onTap(index),
          borderRadius: BorderRadius.circular(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated icon container
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isActive ? Colors.blue.withValues(alpha: 0.1) : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: isActive ? Colors.blue : Colors.grey,
                  size: isActive ? 28 : 24,
                ),
              ),
              SizedBox(height: 4),
              
              // Label with animation
              AnimatedDefaultTextStyle(
                duration: Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: isActive ? 12 : 11,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  color: isActive ? Colors.blue : Colors.grey,
                ),
                child: Text(label),
              ),
              
              // Active indicator
              if (isActive)
                Container(
                  margin: EdgeInsets.only(top: 4),
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class NavButton extends StatelessWidget {
  final Function(int) onTap;
  final double position;
  final int length;
  final int index;
  final Widget child;

  const NavButton({super.key,
    required this.onTap,
    required this.position,
    required this.length,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final desiredPosition = 1.0 / length * index;
    final difference = (position - desiredPosition).abs();
    final verticalAlignment = 1 - length * difference;
    final opacity = length * difference;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          onTap(index);
        },
        child: SizedBox(
          height: 75,
          child: Transform.translate(
            offset: Offset(0, difference < 1.0 / length ? verticalAlignment * 40 : 0),
            child: Opacity(
              opacity: difference < 1.0 / length * 0.99 ? opacity : 1.0,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class NavCustomPainter extends CustomPainter {
  late double loc;
  late double s;
  final int length;
  final Color color;

  NavCustomPainter(double startingLoc, this.length, this.color) {
    final span = 1.0 / length;
    s = 0.2;
    double l = startingLoc + (span - s) / 2;
    loc = l.clamp(0.0, 1.0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo((loc - 0.1) * size.width, 0)
      ..cubicTo(
        (loc + s * 0.20) * size.width,
        size.height * 0.05,
        loc * size.width,
        size.height * 0.60,
        (loc + s * 0.50) * size.width,
        size.height * 0.60,
      )
      ..cubicTo(
        (loc + s) * size.width,
        size.height * 0.60,
        (loc + s - s * 0.20) * size.width,
        size.height * 0.05,
        (loc + s + 0.1) * size.width,
        0,
      )
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}