import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:untitled/quizfecth2.dart';
import '123model.dart'; // Your CountingItem model

class CountingScreen extends StatefulWidget {
  @override
  _CountingScreenState createState() => _CountingScreenState();
}

class _CountingScreenState extends State<CountingScreen> {
  final PageController _controller = PageController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final DatabaseReference _countingRef =
  FirebaseDatabase.instance.ref('counting_items');

  List<CountingItem> _items = [];
  int _lastPlayedIndex = -1;

  @override
  void initState() {
    super.initState();
    fetchCountingItems();
    _controller.addListener(_handlePageChange);
  }

  void fetchCountingItems() {
    _countingRef.onValue.listen((event) {
      final data = event.snapshot.value;
      if (data != null && data is Map) {
        List<CountingItem> newList = [];
        data.forEach((key, value) {
          newList.add(CountingItem.fromMap(Map<String, dynamic>.from(value)));
        });
        newList.sort((a, b) => int.tryParse(a.number)?.compareTo(int.tryParse(b.number ?? '0') ?? 0) ?? 0);
        setState(() => _items = newList);
      }
    });
  }

  void _handlePageChange() {
    final pageIndex = _controller.page?.round() ?? 0;

    if (_items.isNotEmpty &&
        pageIndex < _items.length &&
        pageIndex != _lastPlayedIndex &&
        _controller.page == pageIndex.toDouble()) {
      _lastPlayedIndex = pageIndex;
      final audio = _items[pageIndex].audio;
      if (audio != null && audio.isNotEmpty) {
        _playAudio(audio);
      }
    }
  }

  Uint8List? _decodeBase64Image(String base64String) {
    try {
      return base64Decode(base64String);
    } catch (e) {
      print("Image decode error: $e");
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
        title:  Text("Swipe & Count"),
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
          // Background Image
          Positioned.fill(
            child: Image.asset('images/background.jpg', fit: BoxFit.cover),
          ),
          if (_items.isEmpty)
            Center(child: CircularProgressIndicator())
          else
            PageView.builder(
              controller: _controller,
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                final imageBytes = item.images.isNotEmpty
                    ? _decodeBase64Image(item.images.first)
                    : null;
                final count = int.tryParse(item.number) ?? 1;
                final isLastPage = index == _items.length - 1;

                return Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "${item.number}-${item.word}",
                          style: TextStyle(
                            fontSize: 60,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20),
                        imageBytes != null
                            ? Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(
                            count.clamp(1, 20),
                                (i) => Image.memory(
                              imageBytes,
                              width:100 ,
                              height: 100,
                            ),
                          ),
                        )
                            : Icon(Icons.image_not_supported,
                            size: 100, color: Colors.white),
                        SizedBox(height: 30),
                        GestureDetector(
                          onTap: () {
                            if (item.audio != null &&
                                item.audio!.isNotEmpty) {
                              _playAudio(item.audio!);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("No audio available")),
                              );
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.volume_up,
                                  color: Colors.deepPurple, size: 28),
                              SizedBox(width: 8),
                              Text(
                                "Tap to hear '${item.word}'",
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
                          SizedBox(height: 40),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context)=>CountingQuizScreen(),)); // or navigate elsewhere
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
