import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'Abcscreen.dart';

class AddAlphabetItemScreen extends StatefulWidget {
  @override
  _AddAlphabetItemScreenState createState() => _AddAlphabetItemScreenState();
}

class _AddAlphabetItemScreenState extends State<AddAlphabetItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _letterController = TextEditingController();
  final _wordController = TextEditingController();
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('alphabet_items');

  final ImagePicker _picker = ImagePicker();
  XFile? _image;
  String? _baseImage;
  String? _baseAudio;

  Future<void> pickImage() async {
    final result = await _picker.pickImage(source: ImageSource.gallery);
    if (result != null) {
      setState(() => _image = result);
      final bytes = await result.readAsBytes();
      _baseImage = base64Encode(bytes);
    }
  }

  Future<void> pickAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.bytes != null) {
      _baseAudio = base64Encode(result.files.single.bytes!);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Audio selected")));
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate() && _baseImage != null && _baseAudio != null) {
      final newEntry = {
        'letter': _letterController.text.trim(),
        'word': _wordController.text.trim(),
        'image': _baseImage,
        'audio': _baseAudio,
      };

      await _dbRef.push().set(newEntry);

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Alphabet item added!')));

      _letterController.clear();
      _wordController.clear();
      setState(() {
        _image = null;
        _baseImage = null;
        _baseAudio = null;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please fill all fields and select both image and audio')));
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
      backgroundColor: Color(0xFFF3E5F5),
      appBar: AppBar(
        title: Text('Add Alphabet Item'),
        backgroundColor: Color(0xFFBA68C8),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text('Tap below to add image'),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.purple.shade200),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: _image == null
                        ? Icon(Icons.add_a_photo, size: 90, color: Colors.purple)
                        : kIsWeb
                        ? Image.network(_image!.path)
                        : Image.file(File(_image!.path)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: pickAudio,
                icon: Icon(Icons.audiotrack),
                label: Text("Pick Audio"),
              ),
              const SizedBox(height: 20),
              _buildTextField(_letterController, 'Letter (e.g., A)'),
              _buildTextField(_wordController, 'Word (e.g., Apple)'),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                child: Text('Add', style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                      context, MaterialPageRoute(builder: (context) => AlphabetScreen()));
                },
                child: Text('Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
      ),
    );
  }
}
