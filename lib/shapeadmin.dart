import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:untitled/shapeuser.dart';

class AdminShapesScreen extends StatefulWidget {
  const AdminShapesScreen({super.key});

  @override
  State<AdminShapesScreen> createState() => _AdminShapesScreenState();
}

class _AdminShapesScreenState extends State<AdminShapesScreen> {
  final TextEditingController _shapeNameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _image;
  String? _baseImage;
  String? _baseSound;
  String? _soundFileName;

  final DatabaseReference _dbRef =
  FirebaseDatabase.instance.ref().child('shapes');

  Future<void> imagePick() async {
    final result = await _picker.pickImage(source: ImageSource.gallery);
    if (result != null) {
      final bytes = await result.readAsBytes();
      setState(() {
        _image = result;
        _baseImage = base64Encode(bytes);
      });
    }
  }

  Future<void> soundPick() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _baseSound = base64Encode(result.files.single.bytes!);
        _soundFileName = result.files.single.name;
      });
    }
  }

  Future<void> _uploadShape() async {
    final name = _shapeNameController.text.trim();

    if (name.isEmpty || _image == null || _baseImage == null || _baseSound == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter name, image, and sound')),
      );
      return;
    }

    final newShapeRef = _dbRef.push();
    await newShapeRef.set({
      'name': name,
      'image': _baseImage,
      'sound': _baseSound,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Shape added successfully!')),
    );

    setState(() {
      _shapeNameController.clear();
      _image = null;
      _baseImage = null;
      _baseSound = null;
      _soundFileName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Shape'),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _shapeNameController,
              decoration: InputDecoration(
                labelText: 'Enter Shape Name',
                prefixIcon: const Icon(Icons.title),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Image Picker
            GestureDetector(
              onTap: imagePick,
              child: Container(
                height: 230,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: _image == null
                    ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate_outlined,
                          size: 70, color: Colors.grey),
                      SizedBox(height: 10),
                      Text("Tap to select image",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: kIsWeb
                      ? Image.network(_image!.path, fit: BoxFit.cover)
                      : Image.file(File(_image!.path), fit: BoxFit.cover),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Sound Picker
            OutlinedButton.icon(
              icon: const Icon(Icons.music_note, color: Colors.deepPurple),
              label: Text(
                _soundFileName ?? 'Pick Sound File',
                style: const TextStyle(color: Colors.deepPurple),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.deepPurple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: soundPick,
            ),

            const SizedBox(height: 25),

            // Upload Button
            ElevatedButton.icon(
              icon: const Icon(Icons.cloud_upload_rounded),
              label: const Text('Upload Shape'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                textStyle: const TextStyle(fontSize: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _uploadShape,
            ),

            const SizedBox(height: 30),
            const Divider(thickness: 1),
            const SizedBox(height: 10),

            // Go to User Screen
            OutlinedButton.icon(
              icon: const Icon(Icons.arrow_forward, color: Colors.deepPurple),
              label: const Text(
                'Go to User Shapes Page',
                style: TextStyle(color: Colors.deepPurple),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.deepPurple),
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => UserShapesScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
