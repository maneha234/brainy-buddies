import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:untitled/vegemodel.dart';
import 'package:untitled/vegequizuser.dart';


class UserVegetableSwipeScreen extends StatefulWidget {
  @override
  _UserVegetableSwipeScreenState createState() => _UserVegetableSwipeScreenState();
}

class _UserVegetableSwipeScreenState extends State<UserVegetableSwipeScreen> {
  List<Vegetable> vegetables = [];
  final AudioPlayer _audioPlayer = AudioPlayer();
  late PageController _pageController;
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    fetchVegetables();
  }

  void fetchVegetables() async {
    final snapshot = await FirebaseDatabase.instance.ref().child('vegetables').get();
    if (snapshot.exists) {
      final data = snapshot.value as Map<dynamic, dynamic>;
      final loaded = data.values
          .map((e) => Vegetable.fromMap(Map<String, dynamic>.from(e)))
          .where((v) => v.image.trim().isNotEmpty)
          .toList();

      setState(() => vegetables = loaded);

      if (loaded.isNotEmpty) {
        Future.delayed(Duration(milliseconds: 400), () {
          playSound(loaded[0].sound);
        });
      }
    }
  }

  void playSound(String base64Sound) async {
    if (base64Sound.trim().isEmpty) return;
    final bytes = base64Decode(base64Sound);
    await _audioPlayer.stop();
    await _audioPlayer.play(BytesSource(bytes));
  }

  Widget animatedVegetableImage(String base64Str) {
    try {
      final bytes = base64Decode(base64Str);
      return AnimatedScale(
        scale: 1.0,
        duration: Duration(milliseconds: 400),
        curve: Curves.easeOutBack,
        child: Image.memory(
          bytes,
          height: 250,
          width: 250,
          fit: BoxFit.contain,
        ),
      );
    } catch (_) {
      return Icon(Icons.image_not_supported, size: 80);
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
      appBar: AppBar(
        title:  Text("Swipe Vegetables"),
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
      body: vegetables.isEmpty
          ? Center(child: CircularProgressIndicator())
          : Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("images/background.jpg"), // 🔁 Set your image path here
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: vegetables.length,
              onPageChanged: (index) {
                setState(() {
                  currentPage = index;
                });
                playSound(vegetables[index].sound);
              },
              itemBuilder: (context, index) {
                final vegetable = vegetables[index];

                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        vegetable.name,
                        style: TextStyle(
                          fontSize: 50,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                          shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                        ),
                      ),
                      SizedBox(height: 20),
                      animatedVegetableImage(vegetable.image),
                      SizedBox(height: 110),
                      ElevatedButton.icon(
                        icon: Icon(Icons.volume_up),
                        label: Text(
                          "Play Sound",
                          style: TextStyle(color: Colors.white),
                        ),
                        onPressed: () => playSound(vegetable.sound),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber.shade400,
                          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          textStyle: TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            if (currentPage == vegetables.length - 1)
              Positioned(
                bottom: 70,
                left: 0,
                right: 0,
                child: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => UserMatchVegetable()),
                      );
                    },
                    child: Text("Next to Quiz", style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple.shade400,
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      textStyle: TextStyle(fontSize: 20),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
