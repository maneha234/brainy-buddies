import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import 'homepage.dart';

class UserQuizScreen extends StatefulWidget {
  @override
  _UserQuizScreenState createState() => _UserQuizScreenState();
}

class _UserQuizScreenState extends State<UserQuizScreen> {
  List<Map> questions = [];
  int currentIndex = 0;
  String? selectedOption;
  int score = 0;
  bool quizCompleted = false;

  @override
  void initState() {
    super.initState();
    fetchQuiz();
  }

  void fetchQuiz() async {
    final ref = FirebaseDatabase.instance.ref("quizzes");
    final snapshot = await ref.get();
    if (snapshot.exists) {
      final data = snapshot.value as Map;
      setState(() {
        questions = data.values.map<Map>((e) => Map<String, dynamic>.from(e)).toList();
      });
    }
  }

  void submitAnswer() {
    if (selectedOption == questions[currentIndex]['correctAnswer']) {
      score++;
    }

    if (currentIndex < questions.length - 1) {
      setState(() {
        currentIndex++;
        selectedOption = null;
      });
    } else {
      setState(() {
        quizCompleted = true;
      });
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("🎉 Quiz Complete", style: TextStyle(color: Colors.deepPurple)),
          content: Text("Your Score: $score/${questions.length}"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("OK", style: TextStyle(color: Colors.deepPurple)),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.purple[50],
        body: Center(child: CircularProgressIndicator(color: Colors.deepPurple)),
      );
    }

    final current = questions[currentIndex];
    final image = base64Decode(current['image']);

    return Scaffold(
      backgroundColor: Colors.purple[50],
      appBar: AppBar(
        title: Text("Quiz Time 🧠", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.deepPurple, width: 2),
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.shade100,
                      blurRadius: 10,
                      offset: Offset(2, 4),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Text(
                        "Q${currentIndex + 1}: ${current['question']}",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                      ),
                      SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.memory(image, height: 160, fit: BoxFit.cover),
                      ),
                      SizedBox(height: 16),
                      ...['A', 'B', 'C'].map((key) {
                        return Container(
                          margin: EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: selectedOption == key ? Colors.deepPurple : Colors.grey.shade300,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            color: selectedOption == key ? Colors.deepPurple[50] : Colors.white,
                          ),
                          child: RadioListTile<String>(
                            title: Text(
                              current['options'][key],
                              style: TextStyle(fontSize: 18, color: Colors.black87),
                            ),
                            value: key,
                            groupValue: selectedOption,
                            activeColor: Colors.deepPurple,
                            onChanged: (val) => setState(() => selectedOption = val),
                          ),
                        );
                      }).toList(),
                      SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: selectedOption == null ? null : submitAnswer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(
                          "Submit Answer",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            /// Show "Back to Home Page" button only when quiz is completed
            if (quizCompleted)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context)=>LearningAppScreen()));
                  },
                  icon: Icon(Icons.home),
                  label: Text("Back to Home Page"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                    textStyle: TextStyle(fontSize: 18),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
