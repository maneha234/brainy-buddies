import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'Loginpage.dart'; // Import Login page

class Signup extends StatefulWidget {
  final bool isUpdating;
  final Map<String, dynamic>? userData;

  const Signup({super.key, this.isUpdating = false, this.userData});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final _auth = FirebaseAuth.instance;
  final _databaseref = FirebaseDatabase.instance.ref();

  final email = TextEditingController();
  final password = TextEditingController();
  final confirmpass = TextEditingController();
  final username = TextEditingController();
  final age = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  XFile? _image;
  String? _baseimage;

  @override
  void initState() {
    super.initState();

    if (widget.isUpdating && widget.userData != null) {
      username.text = widget.userData!['username'] ?? '';
      age.text = widget.userData!['age'] ?? '';
      email.text = widget.userData!['email'] ?? '';
      _baseimage = widget.userData!['imagepath'];
    }
  }

  Future<void> imagePick() async {
    final result = await _picker.pickImage(source: ImageSource.gallery);
    if (result != null) {
      setState(() {
        _image = result;
      });
      final bytes = await result.readAsBytes();
      _baseimage = base64Encode(bytes);
    }
  }

  void submit() async {
    if (!widget.isUpdating && password.text != confirmpass.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    try {
      String uid;

      if (widget.isUpdating) {
        uid = FirebaseAuth.instance.currentUser!.uid;
      } else {
        UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text.trim(),
        );
        uid = userCredential.user!.uid;
      }

      final userData = {
        'age': age.text.trim(),
        'username': username.text.trim(),
        'email': email.text.trim(),
        'imagepath': _baseimage ?? '',
        'uid': uid,
      };

      if (!widget.isUpdating) {
        userData['password'] = password.text.trim();
      }

      await _databaseref.child('users').child(uid).set(userData);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.isUpdating ? 'Profile updated' : 'User registered')),
      );

      if (widget.isUpdating) {
        Navigator.pop(context); // Close update profile page
      } else {
        // Navigate to login page after successful registration
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Login()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple.shade100,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Container(
            padding: const EdgeInsets.all(25),
            width: 700,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 11)],
            ),
            child: Column(
              children: [
                Text(
                  widget.isUpdating ? 'Update Profile' : 'Create New Account',
                  style: const TextStyle(
                      fontSize: 25, fontWeight: FontWeight.bold, color: Colors.purple),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: username,
                  decoration: buildInputDecoration('Username', Icons.person),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: age,
                  decoration: buildInputDecoration('Age', Icons.calendar_month),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: email,
                  decoration: buildInputDecoration('Email', Icons.email),
                ),
                if (!widget.isUpdating) ...[
                  const SizedBox(height: 15),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: buildInputDecoration('Password', Icons.lock_open),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: confirmpass,
                    obscureText: true,
                    decoration: buildInputDecoration('Confirm Password', Icons.lock_outline),
                  ),
                ],
                const SizedBox(height: 15),
                const Text("Profile Image"),
                const SizedBox(height: 10),
                Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.purple),
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.grey[200],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _image != null
                        ? kIsWeb
                        ? Image.network(_image!.path, fit: BoxFit.cover)
                        : Image.file(File(_image!.path), fit: BoxFit.cover)
                        : (_baseimage != null && _baseimage!.isNotEmpty)
                        ? Image.memory(base64Decode(_baseimage!), fit: BoxFit.cover)
                        : Icon(Icons.image, size: 50, color: Colors.deepPurple.shade300),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: imagePick,
                  child: const Text("Pick Image"),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Colors.purple),
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  ),
                  child: Text(
                    widget.isUpdating ? 'Update' : 'Submit',
                    style: const TextStyle(
                      color: Colors.purple,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.purple.shade50,
      hintText: 'Enter $label',
      labelText: label,
      labelStyle: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold),
      hintStyle: TextStyle(color: Colors.deepPurple[300]),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      prefixIcon: Icon(icon, color: Colors.deepPurple.shade300),
    );
  }
}
