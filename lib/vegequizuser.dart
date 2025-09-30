import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:untitled/vagequizmodel.dart';

import 'homepage.dart';

class UserMatchVegetable extends StatefulWidget {
  @override
  _UserMatchVegetableState createState() => _UserMatchVegetableState();
}

class _UserMatchVegetableState extends State<UserMatchVegetable> {
  List<Vegetable1> allVegetables = [];
  int currentIndex = 0;
  int score = 0;
  Map<int, bool> matchedStatus = {};
  bool isAnsweredCorrectly = false;

  @override
  void initState() {
    super.initState();
    fetchVegetables();
  }

  void fetchVegetables() async {
    final snapshot =
    await FirebaseDatabase.instance.ref('vegetablequiz').once();
    final data = snapshot.snapshot.value as Map?;
    if (data != null) {
      List<Vegetable1> loaded = data.values
          .map((e) => Vegetable1.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      loaded.shuffle();
      setState(() {
        allVegetables = loaded;
        matchedStatus.clear();
        currentIndex = 0;
        score = 0;
      });
    }
  }

  void showScoreDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text("Quiz Completed!"),
        content: Text("Your score: $score / ${allVegetables.length}"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                currentIndex = 0;
                score = 0;
                matchedStatus.clear();
              });
            },
            child: Text("Restart"),
          ),
          TextButton(
            onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context)=>LearningAppScreen()));
            },
            child: Text("Exit"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (allVegetables.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text("Vegetable Quiz")),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final current = allVegetables[currentIndex];

    // Prepare outlines
    List<Map<String, dynamic>> outlines = [];
    outlines.add({
      'bytes': base64Decode(current.outlineBase64),
      'isCorrect': true,
    });

    final otherOutlines = allVegetables
        .where((e) => e.name != current.name)
        .toList()
      ..shuffle();

    outlines.addAll(otherOutlines.take(2).map((e) => {
      'bytes': base64Decode(e.outlineBase64),
      'isCorrect': false,
    }));

    outlines.shuffle();

    return Scaffold(
      appBar: AppBar(title: Text("Match the Vegetable"),backgroundColor: Colors.purple.shade200,),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "Drag the vegetable onto the correct outline",
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 20),
            Draggable<String>(
              data: current.name,
              feedback: Image.memory(
                base64Decode(current.imageBase64),
                height: 150,
              ),
              childWhenDragging: Opacity(
                opacity: 0.3,
                child: Image.memory(base64Decode(current.imageBase64), height: 100),
              ),
              child: Image.memory(
                base64Decode(current.imageBase64),
                height: 150,
              ),
            ),
            SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(outlines.length, (index) {
                final item = outlines[index];
                final isMatched = matchedStatus[index] == true;

                return DragTarget<String>(
                  onWillAccept: (data) => true,
                  onAccept: (data) {
                    if (!isAnsweredCorrectly && item['isCorrect']) {
                      score++;
                      isAnsweredCorrectly = true;
                    }

                    setState(() {
                      if (item['isCorrect']) {
                        matchedStatus[index] = true;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Correct!"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Wrong!"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    });
                  },
                  builder: (context, candidateData, rejectedData) {
                    return Container(
                      height: 100,
                      width: 100,
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black),
                      ),
                      child: isMatched
                          ? Image.memory(
                        base64Decode(current.imageBase64),
                        fit: BoxFit.contain,
                      )
                          : Image.memory(
                        item['bytes'],
                        fit: BoxFit.contain,
                      ),
                    );
                  },
                );
              }),
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                if (currentIndex + 1 == allVegetables.length) {
                  showScoreDialog();
                } else {
                  setState(() {
                    currentIndex++;
                    matchedStatus.clear();
                    isAnsweredCorrectly = false;
                  });
                }
              },
              child: Text("Next"),
            ),
            SizedBox(height: 10),
            Text("Score: $score / ${allVegetables.length}"),
          ],
        ),
      ),
    );
  }
}
