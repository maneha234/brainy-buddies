import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ColourQuiz extends StatefulWidget {
  @override
  _ColourQuizState createState() => _ColourQuizState();
}

class _ColourQuizState extends State<ColourQuiz> {
  final DatabaseReference _dbRef =
  FirebaseDatabase.instance.ref().child('colors_quiz');
  List<Map<String, dynamic>> _quizList = [];
  int _currentIndex = 0;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _fetchQuiz();
  }

  void _fetchQuiz() {
    _dbRef.onValue.listen((event) {
      List<Map<String, dynamic>> temp = [];
      if (event.snapshot.exists) {
        Map data = event.snapshot.value as Map;
        data.forEach((key, value) {
          temp.add({
            'question': value['question'],
            'answer': value['answer'],
            'image': value['image'],
          });
        });
      }
      setState(() {
        _quizList = temp;
      });
    });
  }

  void _checkAnswer(String userAnswer) {
    if (userAnswer == _quizList[_currentIndex]['answer']) {
      _score++;
    }
    if (_currentIndex < _quizList.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      _showResult();
    }
  }

  void _showResult() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title:
        Text("Quiz Completed", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text("Your Score: $_score / ${_quizList.length}",
            style: TextStyle(fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _currentIndex = 0;
                _score = 0;
              });
            },
            child: Text("Retry", style: TextStyle(color: Colors.deepPurple)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_quizList.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Color Quiz"),
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    Uint8List imageBytes = base64Decode(_quizList[_currentIndex]['image']);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text("Color Quiz"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(20),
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
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(imageBytes, height: 180),
                ),
                SizedBox(height: 20),
                Text(
                  _quizList[_currentIndex]['question'],
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () => _checkAnswer("YES"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding:
                        EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text("YES", style: TextStyle(fontSize: 16)),
                    ),
                    SizedBox(width: 20),
                    ElevatedButton(
                      onPressed: () => _checkAnswer("NO"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding:
                        EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text("NO", style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Text(
                  "Question ${_currentIndex + 1} of ${_quizList.length}",
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
