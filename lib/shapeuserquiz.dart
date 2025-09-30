import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'shapequizmodel.dart';

class UserShapeQuizPage extends StatefulWidget {
  @override
  _UserShapeQuizPageState createState() => _UserShapeQuizPageState();
}

class _UserShapeQuizPageState extends State<UserShapeQuizPage> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('shapequiz');
  List<ShapeQuizModel> quizItems = [];
  Map<int, bool> matched = {};

  @override
  void initState() {
    super.initState();
    fetchQuiz();
  }

  void fetchQuiz() {
    _dbRef.onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data != null) {
        List<ShapeQuizModel> temp = [];
        data.forEach((key, value) {
          temp.add(ShapeQuizModel.fromMap(value));
        });
        setState(() => quizItems = temp);
      }
    });
  }

  void submitQuiz() {
    int score = matched.values.where((v) => v).length;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Quiz Result'),
        content: Text('You scored $score out of ${quizItems.length}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Drag And Drop the Shapes'),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon:  Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        flexibleSpace: Container(
          decoration:  BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView( // ✅ Prevents overflow
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // LEFT SIDE (draggable original shapes)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: quizItems.asMap().entries.map((entry) {
                          int index = entry.key;
                          ShapeQuizModel item = entry.value;

                          if (matched[index] == true) {
                            return SizedBox(height: 90);
                          }

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Draggable<int>(
                              data: index,
                              feedback: Material(
                                color: Colors.transparent,
                                child: Image.memory(
                                  base64Decode(item.image),
                                  width: 80,
                                  height: 80,
                                ),
                              ),
                              childWhenDragging: Container(
                                height: 80,
                                width: 80,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: Colors.blueAccent, width: 2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Image.memory(
                                  base64Decode(item.image),
                                  width: 80,
                                  height: 80,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    SizedBox(width: 20),

                    // RIGHT SIDE (drop targets)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: quizItems.asMap().entries.map((entry) {
                          int index = entry.key;
                          ShapeQuizModel item = entry.value;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: DragTarget<int>(
                              builder: (context, candidateData, rejectedData) {
                                return Container(
                                  height: 80,
                                  width: 80,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: Colors.green, width: 2),
                                    borderRadius: BorderRadius.circular(12),
                                    color: candidateData.isNotEmpty
                                        ? Colors.green[100]
                                        : Colors.grey[200],
                                  ),
                                  child: matched[index] == true
                                      ? Image.memory(
                                    base64Decode(item.image),
                                    fit: BoxFit.cover,
                                  )
                                      : Image.memory(
                                    base64Decode(item.answerImage),
                                    fit: BoxFit.cover,
                                  ),
                                );
                              },
                              onWillAccept: (dragIndex) {
                                return dragIndex == index; // ✅ Match by index
                              },
                              onAccept: (dragIndex) {
                                setState(() {
                                  matched[index] = true;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: submitQuiz,
              child: Text('Submit Quiz'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                textStyle: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
