import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image_picker/image_picker.dart';
import 'package:untitled/pobnquizuser.dart';
import 'package:untitled/userquizcolour.dart';

class AdminScreen5 extends StatefulWidget {
  @override
  _AdminScreen5State createState() => _AdminScreen5State();
}

class _AdminScreen5State extends State<AdminScreen5> {
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();
  final DatabaseReference _dbRef =
  FirebaseDatabase.instance.ref().child('colors_quiz');
  Uint8List? _imageBytes;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _imageBytes = bytes;
      });
    }
  }

  void _saveQuestion() {
    if (_questionController.text.isNotEmpty &&
        _answerController.text.isNotEmpty &&
        _imageBytes != null) {
      String base64Image = base64Encode(_imageBytes!);
      _dbRef.push().set({
        'question': _questionController.text,
        'answer': _answerController.text.toUpperCase(), // YES or NO
        'image': base64Image,
      });
      _questionController.clear();
      _answerController.clear();
      setState(() {
        _imageBytes = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Question Added Successfully")));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please fill all fields and select image")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text("Admin Color Quiz"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(2, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              TextField(
                controller: _questionController,
                decoration: InputDecoration(
                  labelText: "Enter Question",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 15),
              TextField(
                controller: _answerController,
                decoration: InputDecoration(
                  labelText: "Correct Answer (YES / NO)",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 15),
              _imageBytes != null
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(_imageBytes!, height: 150),
              )
                  : Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey[200],
                ),
                child: Center(child: Text("No Image Selected")),
              ),
              SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: Icon(Icons.image),
                label: Text("Pick Image"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
              SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: _saveQuestion,
                icon: Icon(Icons.save),
                label: Text("Save Question"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
              SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ColourQuiz()),
                  );
                },
                icon: Icon(Icons.arrow_forward),
                label: Text("Next (Go to User Quiz)"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.deepPurple,
                  side: BorderSide(color: Colors.deepPurple),
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
