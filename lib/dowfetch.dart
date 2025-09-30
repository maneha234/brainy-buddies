import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:audioplayers/audioplayers.dart';

import 'homepage.dart';

class UserScreen extends StatefulWidget {
  final String userId;

  const UserScreen({required this.userId, Key? key}) : super(key: key);

  @override
  _UserScreenState createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  List<String> userDays = [];
  Map<String, String> userSounds = {};
  final AudioPlayer _audioPlayer = AudioPlayer();
  final PageController _pageController = PageController();
  bool isLoading = true;
  int currentPageIndex = 0;

  final Map<String, Color> dayTextColors = {
    'Monday': Colors.green.shade800,
    'Tuesday': Colors.orange.shade800,
    'Wednesday': Colors.blue.shade800,
    'Thursday': Colors.purple.shade800,
    'Friday': Colors.red.shade800,
    'Saturday': Colors.yellow.shade800,
    'Sunday': Colors.teal.shade800,
  };

  @override
  void initState() {
    super.initState();
    currentPageIndex = 0;
    fetchDataFromDatabase();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void fetchDataFromDatabase() async {
    try {
      final DatabaseReference rootRef = FirebaseDatabase.instance.ref();

      // Fetch global weekDays & sounds from dow node
      final weekDaysSnap = await rootRef.child('dow/weekDays').get();
      final soundsSnap = await rootRef.child('dow/sounds').get();

      if (weekDaysSnap.exists && soundsSnap.exists) {
        final fetchedWeekDays = List<String>.from(weekDaysSnap.value as List);
        final fetchedSounds = Map<String, dynamic>.from(soundsSnap.value as Map);
        final sounds = fetchedSounds.map((key, value) => MapEntry(key.toString(), value.toString()));

        setState(() {
          userDays = fetchedWeekDays;
          userSounds = sounds;
          isLoading = false;
        });

        if (fetchedWeekDays.isNotEmpty) {
          final firstPlainDay = getPlainDay(fetchedWeekDays[0]);
          await Future.delayed(Duration(milliseconds: 300));
          playSound(firstPlainDay);
        }
      } else {
        print("No data found in dow node.");
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("Error fetching data: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> playSound(String day) async {
    try {
      if (userSounds.containsKey(day) && userSounds[day]!.isNotEmpty) {
        final base64Str = userSounds[day]!;
        final bytes = base64Decode(base64Str);

        await _audioPlayer.stop();
        await _audioPlayer.play(BytesSource(Uint8List.fromList(bytes)));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("No sound available for $day")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to play sound for $day")),
      );
      print("Sound error for $day: $e");
    }
  }

  String getPlainDay(String emojiDay) {
    final lines = emojiDay.split('\n');
    if (lines.length < 2) return emojiDay.trim();
    final secondLine = lines[1];
    return secondLine.split(' ').first.trim();
  }

  void handlePageChange(int index) {
    if (index >= 0 && index < userDays.length) {
      final plainDay = getPlainDay(userDays[index]);
      playSound(plainDay);
      setState(() {
        currentPageIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Swipe Week Days',
          style: TextStyle(color: Colors.purple),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: IconThemeData(color: Colors.purple),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : userDays.isEmpty
          ? Center(child: Text("No week days data available."))
          : PageView.builder(
        controller: _pageController,
        onPageChanged: handlePageChange,
        itemCount: userDays.length,
        itemBuilder: (context, index) {
          final dayWithEmoji = userDays[index];
          final plainDay = getPlainDay(dayWithEmoji);
          final bgColor = Colors.primaries[index % Colors.primaries.length].shade100;
          final textColor = dayTextColors[plainDay] ?? Colors.black;

          return Container(
            color: bgColor,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dayWithEmoji,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => playSound(plainDay),
                      icon: Icon(Icons.play_arrow),
                      label: Text("Play Sound"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple.shade300,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        textStyle: TextStyle(fontSize: 18),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (index == userDays.length - 1)
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => LearningAppScreen()),
                          );
                        },
                        icon: Icon(Icons.home),
                        label: Text("Back to Home Page"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple.shade300,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          textStyle: TextStyle(fontSize: 18),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
