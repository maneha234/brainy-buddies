import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image_picker/image_picker.dart';
class AdminAddQuizScreen extends StatefulWidget {
  @override
  _AdminAddQuizScreenState createState() => _AdminAddQuizScreenState();
}
class _AdminAddQuizScreenState extends State<AdminAddQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final _letterController = TextEditingController();
  final _wordController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _image;
  String? _baseImage;
  final DatabaseReference dbRef = FirebaseDatabase.instance.ref().child('quiz_items');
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
  void _submitForm() async {
    if (_formKey.currentState!.validate() && _baseImage != null) {
      final newEntry = {
        'letter': _letterController.text.trim().toUpperCase(),
        'word': _wordController.text.trim(),
        'image': _baseImage,
      };
      await dbRef.push().set(newEntry);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Quiz item successfully added')),
      );
      _letterController.clear();
      _wordController.clear();
      setState(() {
        _image = null;
        _baseImage = null;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields and select an image')),
      );
    }
  }
  @override
  void dispose() {
    _letterController.dispose();
    _wordController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Quiz Question (Admin)")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _letterController,
                decoration: InputDecoration(labelText: 'Letter (A-Z)'),
                validator: (value) => value!.isEmpty ? 'Enter letter' : null,
              ),
              TextFormField(
                controller: _wordController,
                decoration: InputDecoration(labelText: 'Word (e.g. Apple)'),
                validator: (value) => value!.isEmpty ? 'Enter word' : null,
              ),
              const SizedBox(height: 20),
              const Text('Tap to add image'),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: imagePick,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: Center(
                    child: _image == null
                        ? const Icon(Icons.add_a_photo, size: 90)
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: kIsWeb
                          ? Image.network(
                        _image!.path,
                        fit: BoxFit.cover,
                      )
                          : Image.file(
                        File(_image!.path),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: Text('Add to Database'),
              ), const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}