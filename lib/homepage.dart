import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import 'Adminpage.dart';
import '123page.dart';
import 'Abcscreen.dart';
import 'alertdialougpage.dart';
import 'bodypage.dart';
import 'changepassw.dart';
import 'coloursuser.dart';
import 'daysoweek.dart';
import 'dowfetch.dart';
import 'fruitsuser.dart';
import 'islamicuser.dart';
import 'pobuser.dart';
import 'updateprofile.dart';
import 'userspage.dart';
import 'vegepage.dart';
import 'shapeuser.dart';
import 'poemuser.dart';
import 'vegeuser.dart';

class LearningAppScreen extends StatefulWidget {
  @override
  State<LearningAppScreen> createState() => _LearningAppScreenState();
}

class _LearningAppScreenState extends State<LearningAppScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child("users");
  final _auth = FirebaseAuth.instance;

  bool isAdminUser = false;

  @override
  void initState() {
    super.initState();
    checkAdmin();
  }

  Future<void> checkAdmin() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      final snapshot = await _dbRef.child(uid).get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        setState(() {
          isAdminUser = data['role'] == "admin";
        });
      }
    }
  }

  final List<Map<String, dynamic>> items = [
    {'label': 'ALPHABET', 'image': 'images/abc.png', 'screen': AlphabetScreen()},
    {'label': 'NUMBERS', 'image': 'images/123.png', 'screen': CountingScreen()},
    {'label': 'COLORS', 'image': 'images/colours.png', 'screen': UserColorScreen()},
    {'label': 'SHAPES', 'image': 'images/shapes.jpg', 'screen': UserShapesScreen()},
    {'label': 'DAYS OF WEEK', 'image': 'images/calendar.png', 'screen': UserScreen(userId: 'user1')},
    {'label': 'FRUITS', 'image': 'images/fruit.png', 'screen': UserFruitSwipeScreen()},
    {'label': 'VEGETABLES', 'image': 'images/vege.png', 'screen': UserVegetableSwipeScreen()},
    {'label': 'PARTS OF BODY', 'image': 'images/body.png', 'screen': UserBodyScreen()},
    {'label': 'POEMS', 'image': 'images/poem.png', 'screen': UserVideoPage()},
    {'label': 'Islamic Poems', 'image': 'images/duas.jpg', 'screen': UserIslamicPage()},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown[50],
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.purple.shade200),
              child: FutureBuilder(
                future: _dbRef.child(_auth.currentUser!.uid).get(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }
                  if (snapshot.hasData && snapshot.data!.exists) {
                    final data = Map<String, dynamic>.from(snapshot.data!.value as Map);
                    final baseImage = data['imagepath'] ?? '';
                    final username = data['username'] ?? 'Brainy Buddies';

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.white,
                          backgroundImage: baseImage.isNotEmpty
                              ? MemoryImage(base64Decode(baseImage))
                              : null,
                          child: baseImage.isEmpty
                              ? Icon(Icons.person, size: 30, color: Colors.purple)
                              : null,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Welcome, $username!',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                  } else {
                    return const Text(
                      'Welcome!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }
                },
              ),
            ),
            Divider(),
            _buildDrawerTile(
              icon: Icons.home,
              text: 'Home',
              onTap: () => Navigator.pop(context),
            ),
            Divider(),
            _buildDrawerTile(
              icon: Icons.info_outline,
              text: 'Update profile',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UpdateProfilePage()),
                );
              },
            ),
            Divider(),
            _buildDrawerTile(
              icon: Icons.settings,
              text: 'Change Password',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ChangePasswordPage()),
                );
              },
            ),
            const Divider(),
            // ✅ Only show for admins
            if (isAdminUser)
              _buildDrawerTile(
                icon: Icons.admin_panel_settings,
                text: 'Back to Admin Portal',
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const Adminportal()),
                  );
                },
              ),
            Padding(
              padding: const EdgeInsets.only(top: 120.0),
              child: _buildDrawerTile(
                icon: Icons.logout,
                text: 'Logout',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Logoutbox()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.purple.shade300,
        title: const Text(
          'Brainy Buddies',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 7,
          mainAxisSpacing: 7,
          padding: const EdgeInsets.all(12),
          children: items.map((item) {
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => item['screen'],
                    transitionsBuilder: (_, animation, __, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                  ),
                );
              },
              splashColor: Colors.purpleAccent.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade300,
                      blurRadius: 5,
                      offset: const Offset(2, 2),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Image.asset(
                          item['image'],
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFF7B1FA2),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(12),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        item['label'],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildDrawerTile({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.purple, width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.purple),
        title: Text(text),
        onTap: onTap,
      ),
    );
  }
}
