import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image_picker/image_picker.dart';
import 'package:untitled/shapeuserquiz.dart';

class AdminShapeQuizPage extends StatefulWidget {
  @override
  _AdminShapeQuizPageState createState() => _AdminShapeQuizPageState();
}

class _AdminShapeQuizPageState extends State<AdminShapeQuizPage> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('shapequiz');
  final ImagePicker _picker = ImagePicker();

  Uint8List? leftImage;
  Uint8List? rightImage;

  Future<void> pickLeftImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      Uint8List bytes = await image.readAsBytes();
      setState(() => leftImage = bytes);
    }
  }

  Future<void> pickRightImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      Uint8List bytes = await image.readAsBytes();
      setState(() => rightImage = bytes);
    }
  }

  Future<void> saveQuiz() async {
    if (leftImage == null || rightImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please pick both images')),
      );
      return;
    }

    try {
      String leftBase64 = base64Encode(leftImage!);
      String rightBase64 = base64Encode(rightImage!);

      await _dbRef.push().set({
        'image': leftBase64,
        'answerImage': rightBase64,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Quiz saved successfully!')),
      );

      setState(() {
        leftImage = null;
        rightImage = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving quiz: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Admin Shape Quiz')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: pickLeftImage,
                    child: Container(
                      height: 150,
                      color: Colors.grey[300],
                      child: leftImage != null
                          ? Image.memory(leftImage!, fit: BoxFit.cover)
                          : Center(child: Text('Pick Left Image')),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: pickRightImage,
                    child: Container(
                      height: 150,
                      color: Colors.grey[300],
                      child: rightImage != null
                          ? Image.memory(rightImage!, fit: BoxFit.cover)
                          : Center(child: Text('Pick Right Image')),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: saveQuiz, child: Text('Save Quiz')),
            ElevatedButton(onPressed: (){Navigator.push(context, MaterialPageRoute(builder: (context)=>UserShapeQuizPage()));},
                child: Text('Next to User Page'))

          ],
        ),
      ),
    );
  }
}
