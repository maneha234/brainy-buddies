import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class DragDropMatchQuiz extends StatefulWidget {
  @override
  _DragDropMatchQuizState createState() => _DragDropMatchQuizState();
}

class _DragDropMatchQuizState extends State<DragDropMatchQuiz> {
  final dbRef = FirebaseDatabase.instance.ref().child('quiz_items');
  final scoreRef = FirebaseDatabase.instance.ref().child('quiz_scores');
  List<Map<String, dynamic>> items = [];
  Map<String, String?> matchedAnswers = {};
  int score = 0;

  @override
  void initState() {
    super.initState();
    fetchQuizData();
  }

  void fetchQuizData() async {
    final snapshot = await dbRef.get();
    if (snapshot.exists) {
      List<Map<String, dynamic>> loadedItems = [];
      for (final child in snapshot.children) {
        final data = Map<String, dynamic>.from(child.value as Map);
        loadedItems.add(data);
      }
      loadedItems.shuffle(Random());
      setState(() {
        items = loadedItems.take(5).toList(); // Use only 5 items for quiz
        matchedAnswers = {};
        score = 0;
      });
    }
  }

  void checkMatch(String letter, String word) {
    final correct = items.firstWhere((item) => item['word'] == word);
    if (correct['letter'] == letter) {
      setState(() {
        matchedAnswers[letter] = word;
        score++;
      });
    }
  }

  Future<void> submitScore() async {
    final scoreEntry = {
      'score': score,
      'timestamp': DateTime.now().toIso8601String(),
    };
    await scoreRef.push().set(scoreEntry);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Score submitted successfully!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final letterList = items.map((item) => item['letter'] as String).toList();
    letterList.shuffle();

    return Scaffold(
      appBar: AppBar(
        title: Text('Drag And Drop Letters with Objects'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchQuizData,
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Draggable Letters
                Expanded(
                  flex: 1,
                  child: Column(
                    children: letterList.map((letter) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Draggable<String>(
                          data: letter,
                          feedback: Material(
                            color: Colors.transparent,
                            child: Text(
                              letter,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                          childWhenDragging: Text(
                            letter,
                            style: TextStyle(
                              fontSize: 32,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: Text(
                            letter,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                // Drop Targets with Images
                Expanded(
                  flex: 2,
                  child: Column(
                    children: items.map((item) {
                      final matchedLetter = matchedAnswers.entries
                          .firstWhere(
                            (e) => e.value == item['word'],
                        orElse: () => MapEntry('', null),
                      )
                          .key;
                      return DragTarget<String>(
                        onAccept: (receivedLetter) {
                          checkMatch(receivedLetter, item['word']);
                        },
                        builder: (context, candidateData, rejectedData) {
                          return Card(
                            elevation: 4,
                            margin: EdgeInsets.symmetric(vertical: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    child: Image.memory(
                                      base64Decode(item['image']),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      item['word'],
                                      style: TextStyle(fontSize: 18),
                                    ),
                                  ),
                                  Text(
                                    matchedLetter,
                                    style: TextStyle(
                                      fontSize: 35,
                                      fontWeight: FontWeight.bold,
                                      color: matchedLetter.isNotEmpty
                                          ? Colors.green
                                          : Colors.black38,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            SizedBox(height: 30),
            Text(
              "Score: $score / ${items.length}",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: submitScore,
              icon: Icon(Icons.upload),
              label: Text("Submit Score"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding:
                EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
