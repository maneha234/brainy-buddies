import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'fruitmodelqui.dart';
import 'homepage.dart';

class UserMatchFruit extends StatefulWidget {
  @override
  _UserMatchFruitState createState() => _UserMatchFruitState();
}

class _UserMatchFruitState extends State<UserMatchFruit> {
  List<Fruit1> allFruits = [];
  List<Fruit1> currentBatch = [];
  Map<String, String?> globalMatched = {};
  int batchIndex = 0;
  int score = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchFruits();
  }

  void fetchFruits() async {
    final snapshot = await FirebaseDatabase.instance.ref('fruitquiz').once();
    final data = snapshot.snapshot.value as Map?;
    if (data != null) {
      List<Fruit1> loadedFruits = data.values
          .map((e) => Fruit1.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      loadedFruits.shuffle();
      setState(() {
        allFruits = loadedFruits.take(13).toList();
        isLoading = false;
        loadBatch();
      });
    }
  }

  void loadBatch() {
    int start = batchIndex * 3;
    int end = (batchIndex + 1) * 3;
    setState(() {
      currentBatch = allFruits.sublist(
        start,
        end > allFruits.length ? allFruits.length : end,
      );
    });
  }

  void showScoreDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text("Quiz Complete"),
        content: Text("Your score: $score / ${allFruits.length}"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                batchIndex = 0;
                score = 0;
                globalMatched.clear();
                loadBatch();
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

  void nextBatch() {
    if ((batchIndex + 1) * 3 < allFruits.length) {
      setState(() {
        batchIndex++;
        loadBatch();
      });
    } else {
      showScoreDialog();
    }
  }

  Uint8List? decodeImage(String? base64) {
    try {
      if (base64 == null || base64.isEmpty) return null;
      return base64Decode(base64);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || currentBatch.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Match the Fruits"),
          backgroundColor: Colors.purple.shade300,
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Match the Fruits"),
        backgroundColor: Colors.purple.shade100,
        leading: BackButton(),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 16),
            Text(
              "Drag fruit image to its correct outline",
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),

            // OUTLINE TARGETS
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: currentBatch.map((fruit) {
                final outlineBytes = decodeImage(fruit.outlineBase64);
                final matchedName = globalMatched[fruit.name];
                final matchedFruit = allFruits.firstWhere(
                      (f) => f.name == matchedName,
                  orElse: () => Fruit1(name: '', imageBase64: '', outlineBase64: ''),
                );
                final fruitBytes = decodeImage(matchedFruit.imageBase64);

                return DragTarget<String>(
                  onWillAccept: (data) => true,
                  onAccept: (receivedName) {
                    if (receivedName == fruit.name) {
                      setState(() {
                        globalMatched[fruit.name] = receivedName;
                        score++;
                      });
                    }
                  },
                  builder: (_, __, ___) => Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: globalMatched[fruit.name] == fruit.name
                        ? (fruitBytes != null
                        ? Image.memory(fruitBytes, fit: BoxFit.contain)
                        : Center(child: Text("✓")))
                        : (outlineBytes != null
                        ? Image.memory(outlineBytes, fit: BoxFit.contain)
                        : Center(child: Text("No Outline"))),
                  ),
                );
              }).toList(),
            ),

            Divider(),

            // DRAGGABLE FRUIT IMAGES
            Wrap(
              spacing: 16,
              runSpacing: 10,
              children: currentBatch.map((fruit) {
                final fruitImgBytes = decodeImage(fruit.imageBase64);
                return Draggable<String>(
                  data: fruit.name,
                  feedback: fruitImgBytes != null
                      ? Material(
                    color: Colors.transparent,
                    child: Container(
                      width: 80,
                      height: 80,
                      child: Image.memory(fruitImgBytes),
                    ),
                  )
                      : SizedBox.shrink(),
                  childWhenDragging: Opacity(
                    opacity: 0.3,
                    child: fruitImgBytes != null
                        ? Container(
                      width: 80,
                      height: 80,
                      child: Image.memory(fruitImgBytes),
                    )
                        : Container(
                        width: 80,
                        height: 80,
                        child: Text("No Img")),
                  ),
                  child: fruitImgBytes != null
                      ? Container(
                    width: 110,
                    height: 110,
                    margin: EdgeInsets.all(8),
                    child: Image.memory(fruitImgBytes),
                  )
                      : Container(
                      width: 80,
                      height: 80,
                      margin: EdgeInsets.all(8),
                      child: Text("No Img")),
                );
              }).toList(),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: nextBatch,
              child: Text("Next", style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(minimumSize: Size(120, 48)),
            ),
            SizedBox(height: 16),

            Text("Score: $score / ${allFruits.length}",
                style: TextStyle(fontSize: 16)),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
