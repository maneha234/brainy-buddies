import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'fruitmodelqui.dart';
import 'fruitquizuser.dart';

class AdminFruitQuizPage extends StatefulWidget {
  @override
  _AdminFruitQuizPageState createState() => _AdminFruitQuizPageState();
}

class _AdminFruitQuizPageState extends State<AdminFruitQuizPage> {
  final TextEditingController _nameController = TextEditingController();
  String? _fruitImageBase64;
  String? _outlineImageBase64;

  final picker = ImagePicker();

  Future<void> pickImage(bool isFruitImage) async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      final base64 = base64Encode(bytes);
      setState(() {
        if (isFruitImage) {
          _fruitImageBase64 = base64;
        } else {
          _outlineImageBase64 = base64;
        }
      });
    }
  }

  Future<void> saveToFirebase() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _fruitImageBase64 == null || _outlineImageBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please provide all fields")),
      );
      return;
    }

    final fruit = Fruit1(
      name: name,
      imageBase64: _fruitImageBase64!,
      outlineBase64: _outlineImageBase64!,
    );

    final ref = FirebaseDatabase.instance.ref("fruitquiz").push();
    await ref.set(fruit.toJson());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Fruit Quiz Saved")),
    );

    _nameController.clear();
    setState(() {
      _fruitImageBase64 = null;
      _outlineImageBase64 = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Fruit Quiz")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: "Fruit Name"),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => pickImage(true),
                  child: Text("Pick Fruit Image"),
                ),
                SizedBox(width: 8),
                if (_fruitImageBase64 != null)
                  Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => pickImage(false),
                  child: Text("Pick Outline Image"),
                ),
                SizedBox(width: 8),
                if (_outlineImageBase64 != null)
                  Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: saveToFirebase,
              child: Text("Save Quiz"),
              style: ElevatedButton.styleFrom(minimumSize: Size(150, 48)),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => UserMatchFruit()),
                );
              },
              child: const Text('Next'),
            ),
          ],
        ),
      ),
    );
  }
}
