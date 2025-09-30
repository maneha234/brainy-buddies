import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:audioplayers/audioplayers.dart';
import 'homepage.dart';
import 'shapeuserquiz.dart';

class UserShapesScreen extends StatefulWidget {
  const UserShapesScreen({super.key});

  @override
  State<UserShapesScreen> createState() => _UserShapesScreenState();
}

class _UserShapesScreenState extends State<UserShapesScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child('shapes');
  final AudioPlayer _audioPlayer = AudioPlayer();
  final PageController _pageController = PageController();

  List<Map<String, dynamic>> _shapesList = [];
  bool _loading = true;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    fetchShapes();
  }

  void fetchShapes() {
    _dbRef.onValue.listen((event) {
      final Map<dynamic, dynamic>? data = event.snapshot.value as Map<dynamic, dynamic>?;
      final List<Map<String, dynamic>> loadedShapes = [];

      if (data != null) {
        data.forEach((key, value) {
          loadedShapes.add({
            'name': value['name'],
            'image': value['image'],
            'sound': value['sound'],
          });
        });
      }

      setState(() {
        _shapesList = loadedShapes;
        _loading = false;
      });

      if (_shapesList.isNotEmpty) {
        _playSound(_shapesList[0]['sound']);
      }
    });
  }

  void _playSound(String base64Sound) async {
    try {
      Uint8List soundBytes = base64Decode(base64Sound);
      await _audioPlayer.play(BytesSource(soundBytes));
    } catch (e) {
      print("Error playing sound: $e");
    }
  }

  Widget _buildSwipePage(Map<String, dynamic> shape) {
    Uint8List imageBytes = base64Decode(shape['image']);
    return Padding(
      padding:  EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding:  EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Image.memory(imageBytes, fit: BoxFit.contain),
              ),
               SizedBox(height: 8),
              Text(
                shape['name'],
                style:  TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
               SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () => _playSound(shape['sound']),
                icon:  Icon(Icons.volume_up),
                label:  Text("Play Sound"),
                style: ElevatedButton.styleFrom(

                  padding:  EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text("Swipe Shapes"),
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
      body: SafeArea(
        child: _loading
            ?  Center(child: CircularProgressIndicator())
            : _shapesList.isEmpty
            ?  Center(child: Text("No shapes found"))
            : Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _shapesList.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                  _playSound(_shapesList[index]['sound']);
                },
                itemBuilder: (context, index) {
                  return _buildSwipePage(_shapesList[index]);
                },
              ),
            ),
             SizedBox(height: 10),
            if (_currentPage == _shapesList.length - 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) =>  UserShapeQuizPage()),
                      );
                    },
                    icon:  Icon(Icons.quiz, size: 16),
                    label:  Text("Next to Quiz"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding:  EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      textStyle:  TextStyle(fontSize: 14,color: Colors.white),
                    ),
                  ),
                   SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) =>  LearningAppScreen()),
                      );
                    },
                    icon:  Icon(Icons.home, size: 16),
                    label:  Text("Go to Home"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding:  EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      textStyle:  TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
             SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}


