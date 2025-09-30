import 'dart:convert';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:untitled/quizfetch.dart';
import 'homepage.dart';
import 'itemmodel.dart';

class AlphabetScreen extends StatefulWidget {
  @override
  _AlphabetScreenState createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends State<AlphabetScreen> {
  final PageController _controller = PageController();
  final DatabaseReference _dbRef =
  FirebaseDatabase.instance.ref('alphabet_items');
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<AlphabetItem> _alphabetItems = [];
  int _lastPlayedIndex = -1;

  @override
  void initState() {
    super.initState();
    fetchData();
    _controller.addListener(_handlePageChange);
  }

  void fetchData() {
    _dbRef.onValue.listen((event) {
      final data = event.snapshot.value;
      if (data != null && data is Map) {
        List<AlphabetItem> newItems = [];
        data.forEach((key, value) {
          newItems.add(AlphabetItem.fromMap(Map<String, dynamic>.from(value)));
        });
        newItems.sort((a, b) =>
            a.letter.toLowerCase().compareTo(b.letter.toLowerCase()));
        setState(() => _alphabetItems = newItems);
      }
    });
  }

  void _handlePageChange() {
    final pageIndex = _controller.page?.round() ?? 0;

    if (_alphabetItems.isNotEmpty &&
        pageIndex < _alphabetItems.length &&
        pageIndex != _lastPlayedIndex &&
        _controller.page == pageIndex.toDouble()) {
      _lastPlayedIndex = pageIndex;
      final audio = _alphabetItems[pageIndex].audio;
      if (audio.isNotEmpty) {
        _playAudio(audio);
      }
    }
  }

  Uint8List? _decodeBase64(String base64String) {
    try {
      return base64Decode(base64String);
    } catch (e) {
      print("Decode error: $e");
      return null;
    }
  }

  Future<void> _playAudio(String base64Audio) async {
    try {
      Uint8List audioBytes = base64Decode(base64Audio);
      await _audioPlayer.stop();
      await _audioPlayer.play(BytesSource(audioBytes));
    } catch (e) {
      print("Audio play error: $e");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text("Swipe ABC"),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon:  Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        flexibleSpace: Container(
          decoration:  BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade200, Colors.blue.shade300],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('images/background.jpg', fit: BoxFit.cover),
          ),
          if (_alphabetItems.isEmpty)
            Center(child: CircularProgressIndicator())
          else
            PageView.builder(
              controller: _controller,
              itemCount: _alphabetItems.length,
              itemBuilder: (context, index) {
                final item = _alphabetItems[index];
                final imageBytes = _decodeBase64(item.image);
                final isLastPage = index == _alphabetItems.length - 1;

                return Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "${item.letter} for ${item.word}",
                          style: TextStyle(fontSize: 48, color: Colors.white),
                        ),
                        SizedBox(height: 20),
                        imageBytes != null
                            ? Image.memory(imageBytes,
                            width: 300, height: 300)
                            : Icon(Icons.image_not_supported,
                            size: 100, color: Colors.white),
                        SizedBox(height: 20),
                        GestureDetector(
                          onTap: () => _playAudio(item.audio),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.volume_up,
                                  color: Colors.deepPurple, size: 26),
                              SizedBox(width: 8),
                              Text(
                                "Tap to hear '${item.letter} for ${item.word}'",
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.black,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isLastPage) ...[
                          SizedBox(height: 30),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => DragDropMatchQuiz()),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 32, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Next to Quiz',
                              style:
                              TextStyle(fontSize: 18, color: Colors.white),
                            ),
                          ),

                          SizedBox(height: 30),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => LearningAppScreen()),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 32, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Back To Home page',
                              style:
                              TextStyle(fontSize: 18, color: Colors.white),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
