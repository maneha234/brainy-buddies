import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:audioplayers/audioplayers.dart';
import 'fruitmodel.dart';
import 'fruitquizuser.dart';

class UserFruitSwipeScreen extends StatefulWidget {
  @override
  _UserFruitSwipeScreenState createState() => _UserFruitSwipeScreenState();
}

class _UserFruitSwipeScreenState extends State<UserFruitSwipeScreen> {
  List<Fruit> fruits = [];
  final AudioPlayer _audioPlayer = AudioPlayer();
  late PageController _pageController;
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    fetchFruits();
  }

  void fetchFruits() async {
    final snapshot = await FirebaseDatabase.instance.ref().child('fruits').get();
    if (snapshot.exists) {
      final data = snapshot.value as Map<dynamic, dynamic>;
      final loaded = data.values
          .map((e) => Fruit.fromMap(Map<String, dynamic>.from(e)))
          .where((f) => f.image.trim().isNotEmpty)
          .toList();

      setState(() => fruits = loaded);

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

  Widget animatedFruitImage(String base64Str) {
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
        title:  Text("Swipe Fruits"),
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
      body: fruits.isEmpty
          ? Center(child: CircularProgressIndicator())
          : Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: fruits.length,
            onPageChanged: (index) {
              setState(() {
                currentPage = index;
              });
              playSound(fruits[index].sound);
            },
            itemBuilder: (context, index) {
              final fruit = fruits[index];

              return Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(''), // optional background
                    fit: BoxFit.cover,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        fruit.name,
                        style: TextStyle(
                          fontSize: 50,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                        ),
                      ),
                      SizedBox(height: 30),
                      animatedFruitImage(fruit.image),
                      SizedBox(height: 100),
                      ElevatedButton.icon(
                        icon: Icon(Icons.volume_up),
                        label: Text(
                          "Play Sound",
                          style: TextStyle(color: Colors.black),
                        ),
                        onPressed: () => playSound(fruit.sound),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow,
                          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          textStyle: TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          /// Show "Next to Quiz" only on last page
          if (currentPage == fruits.length - 1)
            Positioned(
              bottom: 70,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => UserMatchFruit()),
                    );
                  },
                  child: Text("Next to Quiz",style: TextStyle(color: Colors.white),),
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
    );
  }
}
