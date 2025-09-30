import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'coloursuser.dart';

class AdminColorScreen extends StatefulWidget {
  @override
  _AdminColorScreenState createState() => _AdminColorScreenState();
}

class _AdminColorScreenState extends State<AdminColorScreen> {
  final TextEditingController _colorNameController = TextEditingController();
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('colors');
  final ImagePicker _picker = ImagePicker();

  XFile? _image;
  String? _baseImage;
  String? _baseSound;

  Future<void> pickImage() async {
    final result = await _picker.pickImage(source: ImageSource.gallery);
    if (result != null) {
      final bytes = await result.readAsBytes();
      setState(() {
        _image = result;
        _baseImage = base64Encode(bytes);
      });
    }
  }

  Future<void> pickSound() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _baseSound = base64Encode(result.files.single.bytes!);
      });
    }
  }

  Future<void> uploadColor() async {
    if (_colorNameController.text.isEmpty || _baseImage == null || _baseSound == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter name, image, and sound')),
      );
      return;
    }

    await _dbRef.push().set({
      'name': _colorNameController.text,
      'image': _baseImage,
      'sound': _baseSound,
    });

    _colorNameController.clear();
    setState(() {
      _image = null;
      _baseImage = null;
      _baseSound = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Color Added Successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      appBar: AppBar(
        title: Text('Admin - Add Colors',style: TextStyle(color: Colors.white),),
        centerTitle: true,
        backgroundColor: Colors.purple.shade400,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _colorNameController,
                decoration: InputDecoration(
                  labelText: 'Color Name',
                  prefixIcon: Icon(Icons.color_lens, color: Colors.purple),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.purple),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: _image == null
                        ? Text('Tap to select Image', style: TextStyle(color: Colors.grey))
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: kIsWeb
                          ? Image.network(_image!.path, fit: BoxFit.cover)
                          : Image.file(File(_image!.path), fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: pickSound,
                icon: Icon(Icons.audiotrack),
                label: Text('Pick Sound',style: TextStyle(color: Colors.white),),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple.shade400),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: uploadColor,
                icon: Icon(Icons.upload),
                label: Text('Upload Color',style: TextStyle(color: Colors.white),),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple.shade400,
                  padding: EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => UserColorScreen()));
                },
                icon: Icon(Icons.arrow_forward),
                label: Text('Go to User Page'),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.purple),
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
