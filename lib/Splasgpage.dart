import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'Firstpage.dart';   // Login Page
import 'homepage.dart';    // User Page
import 'Adminpage.dart';   // Admin Page

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Wait 3 seconds then check login status
    Timer(const Duration(seconds: 3), () {
      _checkLogin();
    });
  }

  void _checkLogin() {
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      // User is already logged in
      if (user.email == 'manehakhalil29@gmail.com') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Adminportal()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LearningAppScreen()),
        );
      }
    } else {
      // Not logged in → go to login page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const First()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'images/logo1.png', // Your logo path
          width: 400,
          height: 400,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
