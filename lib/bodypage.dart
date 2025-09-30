import 'package:flutter/material.dart';

class Bodyscreen extends StatefulWidget {
  const Bodyscreen({super.key});

  @override
  State<Bodyscreen> createState() => _BodyscreenState();
}

class _BodyscreenState extends State<Bodyscreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Parts of Body")),
    );
  }
}
