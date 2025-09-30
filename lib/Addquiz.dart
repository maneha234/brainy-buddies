import 'package:flutter/material.dart';
import 'package:untitled/pobquiz.dart';
import 'package:untitled/quiz2.dart';
import 'package:untitled/quizpage.dart';
import 'package:untitled/shapeadminquiz.dart';
import 'package:untitled/vegequizuadmin.dart';
import 'additem.dart';
import 'colourquizadmin.dart';
import 'daysoweek.dart';
import 'fruitquiz.dart';

class Quizpage extends StatefulWidget {
  const Quizpage({super.key});

  @override
  State<Quizpage> createState() => _Quizpage();
}

class _Quizpage extends State<Quizpage> {
  @override
  Widget build(BuildContext context) {
    // Define outlined button style
    final buttonStyle = OutlinedButton.styleFrom(
      side: BorderSide(color: Colors.purple.shade300, width: 2), // Border color and width
      foregroundColor: Colors.purple.shade700, // Text and icon color
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add Quiz',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28,color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.purple.shade300,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            buildStyledButton('ABC', buttonStyle,AdminAddQuizScreen()),
            buildStyledButton('123', buttonStyle, AdminAddQuestionScreen()),
            buildStyledButton('Colours', buttonStyle, AdminScreen5()),
            buildStyledButton('Shapes', buttonStyle, AdminShapeQuizPage()),
            buildStyledButton('Fruits', buttonStyle, AdminFruitQuizPage()),
            buildStyledButton('Vegetables', buttonStyle, AdminVegetableQuizPage()),
            buildStyledButton('Parts of Body', buttonStyle, AdminQuizScreen()),
          ],
        ),
      ),
    );
  }

  // Function to build each outlined button
  Widget buildStyledButton(String label, ButtonStyle style, Widget destination) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: OutlinedButton(
        style: style,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        },
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
