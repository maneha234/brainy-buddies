import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:untitled/vagequizmodel.dart';
import 'package:untitled/vegequizuser.dart';

class AdminVegetableQuizPage extends StatefulWidget {
  @override
  _AdminVegetableQuizPageState createState() => _AdminVegetableQuizPageState();
}

class _AdminVegetableQuizPageState extends State<AdminVegetableQuizPage> {
  final TextEditingController _nameController = TextEditingController();
  String? _vegetableImageBase64;
  String? _outlineImageBase64;

  final picker = ImagePicker();

  Future<void> pickImage(bool isVegetableImage) async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      final base64 = base64Encode(bytes);
      setState(() {
        if (isVegetableImage) {
          _vegetableImageBase64 = base64;
        } else {
          _outlineImageBase64 = base64;
        }
      });
    }
  }

  Future<void> saveToFirebase() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _vegetableImageBase64 == null || _outlineImageBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please provide all fields")),
      );
      return;
    }

    final veg = Vegetable1(
      name: name,
      imageBase64: _vegetableImageBase64!,
      outlineBase64: _outlineImageBase64!,
    );

    final ref = FirebaseDatabase.instance.ref("vegetablequiz").push();
    await ref.set(veg.toJson());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Vegetable Quiz Saved")),
    );

    _nameController.clear();
    setState(() {
      _vegetableImageBase64 = null;
      _outlineImageBase64 = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Vegetable Quiz")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: "Vegetable Name"),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => pickImage(true),
                  child: Text("Pick Vegetable Image"),
                ),
                SizedBox(width: 8),
                if (_vegetableImageBase64 != null)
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
                  MaterialPageRoute(builder: (_) => UserMatchVegetable()),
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
