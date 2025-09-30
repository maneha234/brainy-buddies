import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:untitled/usermodel.dart';

class Userslist extends StatefulWidget {
  const Userslist({super.key});

  @override
  State<Userslist> createState() => _UserslistState();
}

class _UserslistState extends State<Userslist> {
  final _ref = FirebaseDatabase.instance.ref().child('users');
  List<Usermodel> alldata = [];

  @override
  void initState() {
    super.initState();
    readdata();
  }

  void readdata() {
    _ref.onValue.listen((event) {
      final data = event.snapshot.value;
      final List<Usermodel> fetchdata = [];
      if (data != null && data is Map) {
        data.forEach((key, value) {
          fetchdata.add(Usermodel.fromMap(Map<String, dynamic>.from(value)));
        });
      }
      setState(() {
        alldata = fetchdata;
      });
    });
  }

  bool isBase64(String str) {
    try {
      base64Decode(str);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple.shade50,
      appBar: AppBar(
        title: const Text('All Users'),
        backgroundColor: Colors.purple,
        centerTitle: true,
      ),
      body: alldata.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: alldata.length,
        itemBuilder: (context, index) {
          final user = alldata[index];
          final isValidImage = user.imagepath != null &&
              user.imagepath.trim().isNotEmpty &&
              user.imagepath != 'N/A' &&
              isBase64(user.imagepath);

          return Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                radius: 30,
                backgroundImage: isValidImage
                    ? MemoryImage(base64Decode(user.imagepath))
                    : const AssetImage('images/placeholder.png') as ImageProvider,
              ),
              title: Text(
                user.username,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Email: ${user.email}",
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      "Password: ${user.password}",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
