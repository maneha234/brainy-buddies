import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:untitled/userquizcolour.dart';

import 'homepage.dart';

class UserColorScreen extends StatefulWidget {
  @override
  _UserColorScreenState createState() => _UserColorScreenState();
}

class _UserColorScreenState extends State<UserColorScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('colors');
  final AudioPlayer _audioPlayer = AudioPlayer();
  final PageController _pageController = PageController();

  List<Map<String, dynamic>> _colorList = [];
  int _currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchColors();
  }

  void _fetchColors() {
    _dbRef.onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data != null) {
        final List<Map<String, dynamic>> loadedColors = [];
        data.forEach((key, value) {
          loadedColors.add({
            'name': value['name'],
            'image': value['image'],
            'sound': value['sound'],
          });
        });
        setState(() => _colorList = loadedColors);
      }
    });
  }

  Image _imageFromBase64(String base64String) {
    Uint8List bytes = base64Decode(base64String);
    return Image.memory(
      bytes,
      fit: BoxFit.contain,
      width: MediaQuery.of(context).size.width * 0.7,
      height: MediaQuery.of(context).size.height * 0.35,
    );
  }

  Future<void> _playSound(String base64Sound) async {
    try {
      Uint8List bytes = base64Decode(base64Sound);
      await _audioPlayer.stop();
      await _audioPlayer.play(BytesSource(bytes));
    } catch (e) {
      print("Sound Error: $e");
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _goToQuizPage() {
    Navigator.pushNamed(context, '/quiz');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple[50],
      appBar: AppBar(
        title: Text(
          'Learn Colors',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.purple.shade400,
        centerTitle: true,
      ),
      body: _colorList.isEmpty
          ? Center(child: CircularProgressIndicator(color: Colors.deepPurple))
          : PageView.builder(
        controller: _pageController,
        itemCount: _colorList.length,
        onPageChanged: (index) {
          setState(() {
            _currentPageIndex = index;
          });
          _playSound(_colorList[index]['sound']);
        },
        itemBuilder: (context, index) {
          final color = _colorList[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Color ${index + 1} of ${_colorList.length}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.purple.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 15),
                _imageFromBase64(color['image']),
                const SizedBox(height: 25),
                Text(
                  color['name'],
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple.shade300,
                  ),
                ),
                const SizedBox(height: 15),
                TextButton.icon(
                  onPressed: () => _playSound(color['sound']),
                  icon: Icon(Icons.volume_up_rounded, size: 28, color: Colors.deepPurpleAccent),
                  label: Text(
                    "Play Sound",
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.deepPurpleAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 20), // reduced gap instead of Spacer()
                if (_currentPageIndex == _colorList.length - 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple.shade300,
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => LearningAppScreen()),
                            );
                          },
                          icon: Icon(Icons.home, color: Colors.white),
                          label: Text("Home Page", style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          onPressed: (){ Navigator.push(context, MaterialPageRoute(builder: (context)=>ColourQuiz()),);},
                          icon: Icon(Icons.quiz, color: Colors.white),
                          label: Text("Next to Quiz", style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
