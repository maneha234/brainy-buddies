import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:io'; // for exit()

class GoodbyeScreen extends StatefulWidget {
  const GoodbyeScreen({super.key});

  @override
  State<GoodbyeScreen> createState() => _GoodbyeScreenState();
}

class _GoodbyeScreenState extends State<GoodbyeScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    playGoodbyeAudio();
  }

  void playGoodbyeAudio() async {
    await _audioPlayer.play(AssetSource('assets/sounds/audion.mp3'));

    // Close the app after audio completes
    _audioPlayer.onPlayerComplete.listen((event) {
      exit(0);
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown[50],
      body: Center(
        child: Text(
          'Goodbye! SEE YOU SOON.',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.purple,
          ),
        ),
      ),
    );
  }
}
