import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '123page.dart';

class AddCountingItemScreen extends StatefulWidget {
  @override
  _AddCountingItemScreenState createState() => _AddCountingItemScreenState();
}

class _AddCountingItemScreenState extends State<AddCountingItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numberController = TextEditingController();
  final _wordController = TextEditingController();
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('counting_items');

  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  String _base64Image = '';
  String _baseaudio1 = '';

  @override
  void dispose() {
    _numberController.dispose();
    _wordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await _picker.pickImage(source: ImageSource.gallery);
    if (result != null) {
      final bytes = await result.readAsBytes();
      setState(() {
        _selectedImage = result;
        _base64Image = base64Encode(bytes);
      });
    }
  }

  Future<void> pickAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.bytes != null) {
      _baseaudio1 = base64Encode(result.files.single.bytes!);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Audio selected")));
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (_base64Image.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please select an image')),
        );
        return;
      }

      final newEntry = {
        'number': _numberController.text.trim(),
        'word': _wordController.text.trim(),
        'images': [_base64Image], // ✅ must be a list
        'audio': _baseaudio1,
      };

      try {
        await _dbRef.push().set(newEntry);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Counting item added!')),
        );
        _numberController.clear();
        _wordController.clear();
        setState(() {
          _selectedImage = null;
          _base64Image = '';
          _baseaudio1 = '';
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add item: \$e')),
        );
      }
    }
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
        keyboardType: label.toLowerCase().contains("number")
            ? TextInputType.number
            : TextInputType.text,
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: _selectedImage != null
              ? (kIsWeb
              ? Image.network(_selectedImage!.path, fit: BoxFit.cover)
              : Image.file(File(_selectedImage!.path), fit: BoxFit.cover))
              : Icon(Icons.add_photo_alternate_outlined, size: 70),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Counting Item')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField(_numberController, 'Number (e.g., 2)'),
              _buildTextField(_wordController, 'Word/Item (e.g., Two Apples)'),
              const SizedBox(height: 10),
              Text('Tap to add an image'),
              _buildImagePicker(),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: pickAudio,
                icon: Icon(Icons.audiotrack),
                label: Text("Pick Audio"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: Text('Add'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => CountingScreen()));
                },
                child: Text('Next'),
              ),

            ],
          ),
        ),
      ),
    );
  }
}