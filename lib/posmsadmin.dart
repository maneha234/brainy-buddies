import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image_picker/image_picker.dart';
import 'package:untitled/poemuser.dart';

class AdminVideoUploadPage extends StatefulWidget {
  @override
  _AdminVideoUploadPageState createState() => _AdminVideoUploadPageState();
}

class _AdminVideoUploadPageState extends State<AdminVideoUploadPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  final DatabaseReference _database =
  FirebaseDatabase.instance.ref('video_links');

  File? _pickedImageFile; // for mobile
  Uint8List? _pickedImageBytes; // for web
  final ImagePicker _picker = ImagePicker();

  List<Map<String, dynamic>> _videos = [];

  @override
  void initState() {
    super.initState();
    _fetchVideos();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _pickedImageBytes = bytes;
        });
      } else {
        setState(() {
          _pickedImageFile = File(pickedFile.path);
        });
      }
    }
  }

  Future<void> _saveVideo() async {
    if (_titleController.text.trim().isEmpty ||
        _urlController.text.trim().isEmpty ||
        (_pickedImageFile == null && _pickedImageBytes == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill all fields and select image")),
      );
      return;
    }

    String base64Image;
    if (kIsWeb) {
      base64Image = base64Encode(_pickedImageBytes!);
    } else {
      final bytes = await _pickedImageFile!.readAsBytes();
      base64Image = base64Encode(bytes);
    }

    await _database.push().set({
      'title': _titleController.text.trim(),
      'url': _urlController.text.trim(),
      'image': base64Image,
    });

    _titleController.clear();
    _urlController.clear();
    setState(() {
      _pickedImageFile = null;
      _pickedImageBytes = null;
    });
  }

  void _fetchVideos() {
    _database.onValue.listen((event) {
      final data = event.snapshot.value;
      final List<Map<String, dynamic>> loaded = [];

      if (data != null && data is Map<dynamic, dynamic>) {
        data.forEach((key, value) {
          loaded.add({
            'key': key,
            'title': value['title'],
            'url': value['url'],
            'image': value['image'],
          });
        });
      }

      setState(() {
        _videos = loaded;
      });
    });
  }

  Future<void> _deleteVideo(String key) async {
    await _database.child(key).remove();
  }

  @override
  Widget build(BuildContext context) {
    Widget imagePreview = Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(child: Text("No Image Selected")),
    );

    if (kIsWeb && _pickedImageBytes != null) {
      imagePreview = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(_pickedImageBytes!, height: 150, fit: BoxFit.cover, width: double.infinity),
      );
    } else if (!kIsWeb && _pickedImageFile != null) {
      imagePreview = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(_pickedImageFile!, height: 150, fit: BoxFit.cover, width: double.infinity),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Admin - Manage Poem Videos',
          style: TextStyle(fontSize: 20),
        ),
        backgroundColor: Colors.purple.shade200,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ====== INPUTS ======
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: "Poem Title",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _urlController,
              decoration: InputDecoration(
                labelText: "YouTube Video URL",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 12),
            imagePreview,
            SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: Icon(Icons.image),
              label: Text("Pick Image"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple.shade100,
                padding: EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _saveVideo,
              icon: Icon(Icons.save),
              label: Text("Save Poem Video"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 20),
            Divider(thickness: 1.2),
            Text(
              "Uploaded Poems",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),

            // ====== LIST OF UPLOADED POEMS ======
            _videos.isEmpty
                ? Center(
              child: Text("No poems uploaded yet."),
            )
                : ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: _videos.length,
              itemBuilder: (context, index) {
                final video = _videos[index];
                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 3,
                  margin: EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: video['image'] != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        base64Decode(video['image']),
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    )
                        : Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[300],
                    ),
                    title: Text(
                      video['title'],
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Text(
                      video['url'],
                      style: TextStyle(color: Colors.blueAccent),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteVideo(video['key']),
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => UserVideoPage()));
              },
              child: Text("Go to User Page"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple.shade50,
                padding: EdgeInsets.symmetric(vertical: 10,horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
