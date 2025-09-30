import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:file_picker/file_picker.dart';

import 'dowfetch.dart'; // Your existing import, keep it if needed

class AdminScreen extends StatefulWidget {
  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final DatabaseReference rootRef = FirebaseDatabase.instance.ref();

  final List<String> emojiWeekDays = [
    'M-O-N-D-A-Y\nMonday 🥑',
    'T-U-E-S-D-A-Y\nTuesday 🧸',
    'W-E-D-N-E-S-D-A-Y\nWednesday ✏',
    'T-H-U-R-S-D-A-Y\nThursday 🍇',
    'F-R-I-D-A-Y\nFriday 🐨',
    'S-A-T-U-R-D-A-Y\nSaturday 🍿',
    'S-U-N-D-A-Y\nSunday 💡',
  ];

  final List<String> plainWeekDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final Map<String, Color> dayTextColors = {
    'Monday': Colors.green.shade700,
    'Tuesday': Colors.orange.shade700,
    'Wednesday': Colors.blue.shade700,
    'Thursday': Colors.purple.shade700,
    'Friday': Colors.red.shade700,
    'Saturday': Colors.yellow.shade800,
    'Sunday': Colors.teal.shade700,
  };

  Map<String, Uint8List?> soundFiles = {};
  Map<String, String> soundNames = {};

  Future<void> pickSoundForDay(String day) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a'],
    );

    if (result != null && result.files.single.bytes != null) {
      setState(() {
        soundFiles[day] = result.files.single.bytes!;
        soundNames[day] = result.files.single.name;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sound picked for $day: ${result.files.single.name}')),
      );
    }
  }

  void addDaysAndSoundsToDatabase(BuildContext context) async {
    Map<String, String> encodedSounds = {};

    for (String day in plainWeekDays) {
      if (soundFiles[day] != null) {
        encodedSounds[day] = base64Encode(soundFiles[day]!);
      }
    }

    try {
      // Upload days and sounds under /dow node
      await rootRef.child('dow/weekDays').set(emojiWeekDays);
      await rootRef.child('dow/sounds').set(encodedSounds);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Week days and sounds uploaded successfully under /dow')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Admin Panel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: plainWeekDays.length,
              itemBuilder: (context, index) {
                String day = plainWeekDays[index];
                Color textColor = dayTextColors[day] ?? Colors.black;

                return Card(
                  child: ListTile(
                    title: Text(
                      "Pick sound for $day",
                      style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      soundNames[day] ?? 'No file selected',
                      style: TextStyle(color: Colors.grey[800]),
                    ),
                    trailing: Icon(Icons.audiotrack),
                    onTap: () => pickSoundForDay(day),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => addDaysAndSoundsToDatabase(context),
              child: Text('Upload All Week Days & Sounds'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserScreen(userId: 'user1'),
                  ),
                );
              },
              child: Text('Next → View User Week Days'),
            ),
          ],
        ),
      ),
    );
  }
}
