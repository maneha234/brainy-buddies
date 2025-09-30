import 'package:flutter/material.dart';

import 'Loginpage.dart';
import 'Signuppage.dart';

class First extends StatefulWidget {
  const First({super.key});

  @override
  State<First> createState() => _FirstState();
}

class _FirstState extends State<First> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // White background
      body: Stack(
        children: [
          // Top Right Decorative Clip
          Align(
            alignment: Alignment.topRight,
            child: ClipPath(
              clipper: PurpleClipper(),
              child: Container(
                width: 200,
                height: 200,
                color: const Color(0xFF9D4EDD), // Vibrant purple
              ),
            ),
          ),

          // Bottom Left Decorative Clip (mirrored)
          Align(
            alignment: Alignment.bottomLeft,
            child: Transform.rotate(
              angle: 3.14,
              child: ClipPath(
                clipper: PurpleClipper(),
                child: Container(
                  width: 200,
                  height: 200,
                  color: const Color(0xFF9D4EDD),
                ),
              ),
            ),
          ),

          // Main Content
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Welcome \n Brainy Budies',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6A0DAD), // Deep purple text
                      shadows: [
                        Shadow(
                          blurRadius: 6.0,
                          color: Colors.black26,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),

                  // Buttons side-by-side
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {

                            Navigator.push(context, MaterialPageRoute(builder: (context)=>Signup(),));

                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9D4EDD),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(fontSize: 20),
                          ),
                          child: const Text('Sign-Up'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {

                            Navigator.push(context, MaterialPageRoute(builder: (context)=>Login(),));
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF9D4EDD),
                            side: const BorderSide(color: Color(0xFF9D4EDD), width: 2),
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(fontSize: 20),
                          ),
                          child: const Text('Login'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Decorative clipper for top-right and bottom-left corners
class PurpleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height * 0.75);
    path.quadraticBezierTo(
      size.width * 0.5, size.height,
      0, size.height * 0.5,
    );
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
