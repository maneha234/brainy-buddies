import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:untitled/quiz2model.dart';

import 'homepage.dart'; // Ensure this model is correct

class CountingQuizScreen extends StatefulWidget {
  const CountingQuizScreen({super.key});

  @override
  CountingQuizScreenState createState() => CountingQuizScreenState();
}

class CountingQuizScreenState extends State<CountingQuizScreen> {
  final _dbRef = FirebaseDatabase.instance.ref('counting_quiz');
  List<CountingItems> _items = [];
  int _currentIndex = 0;
  String? _selectedAnswer;
  int _score = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  void _loadQuestions() {
    _dbRef.onValue.listen((event) {
      final data = event.snapshot.value;
      if (data != null && data is Map) {
        List<CountingItems> loaded = [];
        data.forEach((key, value) {
          loaded.add(CountingItems.fromMap(Map<String, dynamic>.from(value)));
        });
        setState(() {
          _items = loaded;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  void _submitAnswer() {
    if (_selectedAnswer == null) return;

    final current = _items[_currentIndex];
    final isCorrect = _selectedAnswer == current.correctAnswer;

    if (isCorrect) _score++;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(isCorrect ? "✅ Correct!" : "❌ Wrong!"),
      duration: Duration(seconds: 1),
    ));

    Future.delayed(Duration(seconds: 1), () {
      if (_currentIndex + 1 < _items.length) {
        setState(() {
          _selectedAnswer = null;
          _currentIndex++;
        });
      } else {
        _showResultDialog();
      }
    });
  }

  void _showResultDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text("🎉 Quiz Completed"),
        content: Text("Your Score: $_score / ${_items.length}"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              setState(() {
                _currentIndex = 0;
                _score = 0;
                _selectedAnswer = null;
              });
            },
            child: Text("Restart"),
          ),
          TextButton(
            onPressed: () {
             Navigator.push(context, MaterialPageRoute(builder: (context)=>LearningAppScreen()));
            },
            child: Text("Back to Home"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text("Counting Quiz")),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text("Counting Quiz")),
        body: Center(child: Text("No quiz data found.")),
      );
    }

    final item = _items[_currentIndex];
    final imageBytes = base64Decode(item.image);
    final imageCount = int.tryParse(item.number) ?? 1;

    return Scaffold(
      appBar: AppBar(
        title: Text("Counting Quiz", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple.shade500,
        centerTitle: true,
      ),
      body: Container(
        color: Color(0xFFF3E5F5), // light purple background
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.deepPurple, width: 2),
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white,
                ),
                child: Text(
                  item.question,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(imageCount, (_) {
                  return Image.memory(imageBytes, width: 80, height: 80);
                }),
              ),
              const SizedBox(height: 30),
              ...item.options.map((opt) => RadioListTile<String>(
                value: opt,
                groupValue: _selectedAnswer,
                onChanged: (value) {
                  setState(() {
                    _selectedAnswer = value;
                  });
                },
                title: Text(opt),
                activeColor: Colors.deepPurple,
              )),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: _submitAnswer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding:
                    EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    "Next",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
