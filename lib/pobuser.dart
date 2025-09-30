import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:untitled/pobnquizuser.dart';
import 'pobmodel.dart';


class UserBodyScreen extends StatefulWidget {
  @override
  _UserBodyScreenState createState() => _UserBodyScreenState();
}

class _UserBodyScreenState extends State<UserBodyScreen> {
  List<BodyPart> allBodyParts = [];
  List<BodyPart> bodyPartsWithImages = [];
  final AudioPlayer _audioPlayer = AudioPlayer();
  PageController _pageController = PageController();
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchBodyParts();
  }

  void fetchBodyParts() async {
    final snapshot = await FirebaseDatabase.instance.ref().child('bodyParts/parts').get();
    if (snapshot.exists) {
      final List<dynamic> data = snapshot.value as List;
      List<BodyPart> fetchedParts = data.map((e) => BodyPart.fromMap(e)).toList();

      // Filter out parts with empty image string
      List<BodyPart> filteredParts = fetchedParts.where((part) => part.image.trim().isNotEmpty).toList();

      setState(() {
        allBodyParts = fetchedParts;
        bodyPartsWithImages = filteredParts;
      });

      if (filteredParts.isNotEmpty) {
        Future.delayed(Duration(milliseconds: 500), () {
          playSound(filteredParts[0].sound);
        });
      }
    }
  }

  void playSound(String base64Sound) async {
    try {
      if (base64Sound.trim().isEmpty) return;
      final bytes = base64Decode(base64Sound);
      await _audioPlayer.stop();
      await _audioPlayer.play(BytesSource(bytes));
    } catch (e) {
      print('Sound error: $e');
    }
  }

  Widget imageFromBase64(String base64Str) {
    try {
      final bytes = base64Decode(base64Str);
      return Image.memory(
        bytes,
        height: 250,
        width: 250,
        fit: BoxFit.contain,
      );
    } catch (e) {
      return SizedBox.shrink();
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Swipe Body Parts')),
      body: bodyPartsWithImages.isEmpty
          ? Center(child: CircularProgressIndicator())
          : PageView.builder(
        controller: _pageController,
        itemCount: bodyPartsWithImages.length,
        onPageChanged: (index) {
          setState(() {
            currentIndex = index;
          });
          playSound(bodyPartsWithImages[index].sound);
        },
        itemBuilder: (context, index) {
          final part = bodyPartsWithImages[index];
          return Container(
            padding: EdgeInsets.all(20),
            color: Colors.accents[index % Colors.accents.length].shade100,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  part.name,
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 30),
                imageFromBase64(part.image),
                SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: () => playSound(part.sound),
                  icon: Icon(Icons.volume_up),
                  label: Text('Play Sound'),
                ),
                SizedBox(height: 20),
                if (index == bodyPartsWithImages.length - 1)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => UserQuizScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "Next to Quiz",
                      style: TextStyle(fontSize: 18, color: Colors.white),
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
