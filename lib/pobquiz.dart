import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image_picker/image_picker.dart';
import 'package:untitled/pobnquizuser.dart';

class AdminQuizScreen extends StatefulWidget {
  @override
  _AdminQuizScreenState createState() => _AdminQuizScreenState();
}

class _AdminQuizScreenState extends State<AdminQuizScreen> {
  final _questionController = TextEditingController();
  final _optionAController = TextEditingController();
  final _optionBController = TextEditingController();
  final _optionCController = TextEditingController();
  String _correctAnswer = 'A';
  final ImagePicker _picker = ImagePicker();
  XFile? _image;
  String? _baseImage;
  Future<void> imagePick() async {
    final result = await _picker.pickImage(source: ImageSource.gallery);
    if (result != null) {
      setState(() {
        _image = result;
      });
      final bytes = await result.readAsBytes();
      _baseImage = base64Encode(bytes);
    }
  }

  Future<void> _submit() async {
    if (_image == null) return;

    final imageBytes = await _image!.readAsBytes();
    final imageBase64 = base64Encode(imageBytes);

    final ref = FirebaseDatabase.instance.ref("quizzes").push();
    await ref.set({
      "image": _baseImage,
      "question": _questionController.text,
      "options": {
        "A": _optionAController.text,
        "B": _optionBController.text,
        "C": _optionCController.text,
      },
      "correctAnswer": _correctAnswer,
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Question added")));
    _questionController.clear();
    _optionAController.clear();
    _optionBController.clear();
    _optionCController.clear();
    setState(() => _image = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Admin - Add Quiz")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
            children: [
              TextField(controller: _questionController, decoration: InputDecoration(labelText: "Question")),
              SizedBox(height: 10),
              TextField(controller: _optionAController, decoration: InputDecoration(labelText: "Option A")),
              TextField(controller: _optionBController, decoration: InputDecoration(labelText: "Option B")),
              TextField(controller: _optionCController, decoration: InputDecoration(labelText: "Option C")),
              DropdownButton<String>(
                value: _correctAnswer,
                onChanged: (val) => setState(() => _correctAnswer = val!),
                items: ['A', 'B', 'C'].map((opt) => DropdownMenuItem(value: opt, child: Text("Correct: $opt"))).toList(),
              ),
              SizedBox(height: 10),
              const Text('Tap to add image'),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: imagePick,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: _image == null
                        ? const Icon(Icons.add_a_photo, size: 90)
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: kIsWeb
                          ? Image.network(_image!.path, fit: BoxFit.cover)
                          : Image.file(File(_image!.path), fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
              ElevatedButton(onPressed: _submit, child: Text("Submit Question")),
              ElevatedButton(onPressed:(){
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => UserQuizScreen()),
                );
              }, child: Text("Next")),
            ]
        ),
      ),
    );
  }
}