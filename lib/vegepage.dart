import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:untitled/vegeuser.dart';

class AdminVegetableScreen extends StatefulWidget {
  @override
  _AdminVegetableScreenState createState() => _AdminVegetableScreenState();
}

class _AdminVegetableScreenState extends State<AdminVegetableScreen> {
  final _nameController = TextEditingController();
  String? _base64Image;
  String? _base64Sound;
  final _picker = ImagePicker();
  final dbRef = FirebaseDatabase.instance.ref().child('vegetables');

  Future<void> pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _base64Image = base64Encode(bytes);
      });
    }
  }

  Future<void> pickSound() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _base64Sound = base64Encode(result.files.single.bytes!);
      });
    }
  }

  void uploadVegetable(BuildContext context) async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _base64Image == null || _base64Sound == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter name, image, and sound')),
      );
      return;
    }

    final newVegRef = dbRef.push();
    await newVegRef.set({
      'name': name,
      'image': _base64Image,
      'sound': _base64Sound,
    });

    _nameController.clear();
    setState(() {
      _base64Image = null;
      _base64Sound = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Vegetable uploaded successfully!')),
    );
  }

  Widget previewImage() {
    if (_base64Image == null) return Text('No image selected');
    final bytes = base64Decode(_base64Image!);
    return Image.memory(bytes, height: 120);
  }

  Widget previewSound() {
    return _base64Sound == null ? Text('No sound selected') : Text('Sound selected ✅');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Admin - Add Vegetable")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: "Vegetable Name"),
            ),
            SizedBox(height: 16),
            previewImage(),
            ElevatedButton.icon(
              onPressed: pickImage,
              icon: Icon(Icons.image),
              label: Text("Pick Image"),
            ),
            SizedBox(height: 16),
            previewSound(),
            ElevatedButton.icon(
              onPressed: pickSound,
              icon: Icon(Icons.music_note),
              label: Text("Pick Sound"),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => uploadVegetable(context),
              child: Text("Upload to Firebase"),
            ),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => UserVegetableSwipeScreen()));
              },
              child: Text("View User Screen →"),
            ),
          ],
        ),
      ),
    );
  }
}
