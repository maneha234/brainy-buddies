import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'pobuser.dart';

class AdminBodyScreen extends StatefulWidget {
  @override
  _AdminBodyScreenState createState() => _AdminBodyScreenState();
}

class _AdminBodyScreenState extends State<AdminBodyScreen> {
  final DatabaseReference dbRef = FirebaseDatabase.instance.ref().child('bodyParts');
  final List<String> bodyParts = [
     'Head 🧑', 'Shoulder 🫅 ','Knee 🧼', 'Toe 🦶','Eye 👁','Ear 👂','Mouth 👄','Nose 👃',
    'Eyebrow 😯', 'Teeth 🦷', 'Tongue 👅', 'Neck 🧃', 'Arm 💪', 'Elbow 📂',
    'Hand 🤚', 'Stomach 🤢', 'Leg 🦵', 'Ankle 🦶', 'Feet 🦶', 'Toe 🦶',
  ];

  final ImagePicker _picker = ImagePicker();
  final Map<String, String> selectedImages = {};
  final Map<String, String> selectedSounds = {};

  Future<void> pickImage(String partName) async {
    final result = await _picker.pickImage(source: ImageSource.gallery);
    if (result != null) {
      final bytes = await result.readAsBytes();
      setState(() {
        selectedImages[partName] = base64Encode(bytes);
      });
    }
  }

  Future<void> pickSound(String partName) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        selectedSounds[partName] = base64Encode(result.files.single.bytes!);
      });
    }
  }

  void uploadToFirebase(BuildContext context) async {
    final parts = bodyParts.map((part) => {
      'name': part,
      'image': selectedImages[part] ?? '',
      'sound': selectedSounds[part] ?? '',
    }).toList();

    await dbRef.set({'parts': parts});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Uploaded successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Admin Body Parts')),
      body: ListView.builder(
        itemCount: bodyParts.length,
        itemBuilder: (context, index) {
          final part = bodyParts[index];
          return Card(
            margin: EdgeInsets.all(10),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(part, style: TextStyle(fontWeight: FontWeight.bold)),
                  selectedImages[part] != null
                      ? Image.memory(base64Decode(selectedImages[part]!), height: 100)
                      : Text('No image selected'),
                  ElevatedButton.icon(
                    icon: Icon(Icons.image),
                    label: Text('Pick Image'),
                    onPressed: () => pickImage(part),
                  ),
                  ElevatedButton.icon(
                    icon: Icon(Icons.music_note),
                    label: Text('Pick Sound'),
                    onPressed: () => pickSound(part),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () => uploadToFirebase(context),
              child: Text('Upload All to Firebase'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UserBodyScreen())),
              child: Text('Next → View User Screen'),
            ),
          ],
        ),
      ),
    );
  }
}
