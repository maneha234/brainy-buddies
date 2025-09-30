import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import 'Addquiz.dart';
import 'alertdialougpage.dart';
import 'homepage.dart';
import 'userspage.dart';
import 'add123.dart';
import 'additem.dart';
import 'coloursadmin.dart';
import 'pob.dart';
import 'shapeadmin.dart';
import 'islamicadmin.dart';
import 'posmsadmin.dart';
import 'fruitsadmin.dart';
import 'vegepage.dart';
import 'daysoweek.dart';

class Adminportal extends StatefulWidget {
  const Adminportal({super.key});

  @override
  State<Adminportal> createState() => _AdminportalState();
}

class _AdminportalState extends State<Adminportal> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child("users");
  final _auth = FirebaseAuth.instance;

  Future<bool> isAdmin() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;

    final snapshot = await _dbRef.child(uid).get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      return data['role'] == "admin";
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: isAdmin(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data == true) {
          // ✅ Admin UI
          return Scaffold(
            drawer: Drawer(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(color: Colors.purple.shade200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.school, color: Colors.purple, size: 30),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Welcome to Brainy Buddies!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  _buildDrawerTile(
                    icon: Icons.home,
                    text: 'Home',
                    onTap: () => Navigator.pop(context),
                  ),
                  const Divider(),
                  _buildDrawerTile(
                    icon: Icons.person_search,
                    text: 'Users List',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => Userslist()),
                    ),
                  ),
                  const Divider(),
                  // ✅ Only admin sees this
                  _buildDrawerTile(
                    icon: Icons.person,
                    text: 'User Portal',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LearningAppScreen()),
                    ),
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
              title: const Text(
                'Admin Portal',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28),
              ),
              centerTitle: true,
              backgroundColor: Colors.purple.shade300,
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    buildStyledButton('Add Alphabet', AddAlphabetItemScreen()),
                    buildStyledButton('Add Counting', AddCountingItemScreen()),
                    buildStyledButton('Add Colours', AdminColorScreen()),
                    buildStyledButton('Add Parts Of Body', AdminBodyScreen()),
                    buildStyledButton('Add Shapes', AdminShapesScreen()),
                    buildStyledButton('Add Poems', AdminVideoUploadPage()),
                    buildStyledButton('Add Islamic Poems', IslamicAdminPage()),
                    buildStyledButton('Add Fruits', AdminFruitScreen()),
                    buildStyledButton('Add Days', AdminScreen()),
                    buildStyledButton('Add Vegetables', AdminVegetableScreen()),
                    buildStyledButton('Add Quiz', Quizpage()),
                  ],
                ),
              ),
            ),
          );
        } else {
          // ❌ Not admin
          return const Scaffold(
            body: Center(
              child: Text(
                "Access Denied! Admins only.",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ),
          );
        }
      },
    );
  }

  Widget buildStyledButton(String label, Widget destination) {
    final buttonStyle = TextButton.styleFrom(
      backgroundColor: Colors.purple.shade200,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: TextButton(
        style: buttonStyle,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        },
        child: Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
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
