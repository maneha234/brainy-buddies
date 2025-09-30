import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({Key? key}) : super(key: key);

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final currentPassController = TextEditingController();
  final newPassController = TextEditingController();
  final confirmPassController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Flags to toggle visibility
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;

  Future<void> changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      User user = _auth.currentUser!;
      String email = user.email!;
      String uid = user.uid;

      // Re-authenticate
      AuthCredential credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassController.text.trim(),
      );
      await user.reauthenticateWithCredential(credential);

      // Update in Firebase Auth
      await user.updatePassword(newPassController.text.trim());

      // Update in Realtime Database (optional)
      final dbRef = FirebaseDatabase.instance.ref().child('users').child(uid);
      await dbRef.update({'password': newPassController.text.trim()});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }

    setState(() => _isLoading = false);
  }

  InputDecoration buildDecoration(
      String label, IconData icon, bool isVisible, VoidCallback toggle) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.purple),
      suffixIcon: IconButton(
        icon: Icon(
          isVisible ? Icons.visibility : Icons.visibility_off,
          color: Colors.black,
        ),
        onPressed: toggle,
      ),
      labelStyle: const TextStyle(color: Colors.purple),
      filled: true,
      fillColor: Colors.purple.shade50,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.purple.shade300, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.purple.shade700, width: 2.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.red, width: 2.0),
      ),
    );
  }

  @override
  void dispose() {
    currentPassController.dispose();
    newPassController.dispose();
    confirmPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Change Password",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.purple.shade400,
        elevation: 4,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple.shade100, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: _isLoading
              ? const Center(
              child: CircularProgressIndicator(color: Colors.purple))
              : Form(
            key: _formKey,
            child: ListView(
              children: [
                const SizedBox(height: 30),

                // Current Password
                TextFormField(
                  controller: currentPassController,
                  obscureText: !_showCurrent,
                  decoration: buildDecoration(
                    'Current Password',
                    Icons.lock_outline,
                    _showCurrent,
                        () {
                      setState(() {
                        _showCurrent = !_showCurrent;
                      });
                    },
                  ),
                  validator: (val) => val == null || val.isEmpty
                      ? 'Enter current password'
                      : null,
                ),

                const SizedBox(height: 20),

                // New Password
                TextFormField(
                  controller: newPassController,
                  obscureText: !_showNew,
                  decoration: buildDecoration(
                    'New Password',
                    Icons.lock,
                    _showNew,
                        () {
                      setState(() {
                        _showNew = !_showNew;
                      });
                    },
                  ),
                  validator: (val) => val != null && val.length >= 6
                      ? null
                      : 'Min 6 characters required',
                ),

                const SizedBox(height: 20),

                // Confirm New Password
                TextFormField(
                  controller: confirmPassController,
                  obscureText: !_showConfirm,
                  decoration: buildDecoration(
                    'Confirm New Password',
                    Icons.lock_reset,
                    _showConfirm,
                        () {
                      setState(() {
                        _showConfirm = !_showConfirm;
                      });
                    },
                  ),
                  validator: (val) => val == newPassController.text
                      ? null
                      : 'Passwords do not match',
                ),

                const SizedBox(height: 40),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 5,
                    ),
                    onPressed: changePassword,
                    child: const Text(
                      "Update Password",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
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
