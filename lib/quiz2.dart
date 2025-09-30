import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:untitled/quizfecth2.dart';

class AdminAddQuestionScreen extends StatefulWidget {
  const AdminAddQuestionScreen({Key? key}) : super(key: key);

  @override
  _AdminAddQuestionScreenState createState() => _AdminAddQuestionScreenState();
}

class _AdminAddQuestionScreenState extends State<AdminAddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final List<TextEditingController> optionControllers =
  List.generate(3, (_) => TextEditingController());

  String? _correctAnswer;
  String? _base64Image;

  void _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.bytes != null) {
      final bytes = result.files.single.bytes!;
      setState(() {
        _base64Image = base64Encode(bytes);
      });
    } else if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final bytes = await file.readAsBytes();
      setState(() {
        _base64Image = base64Encode(bytes);
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate() ||
        _base64Image == null ||
        _correctAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields.')),
      );
      return;
    }

    final newQuestion = {
      'question': _questionController.text.trim(),
      'number': _numberController.text.trim(),
      'image': _base64Image!,
      'options': optionControllers.map((e) => e.text.trim()).toList(),
      'correctAnswer': _correctAnswer!,
    };

    final ref = FirebaseDatabase.instance.ref('counting_quiz').push();
    await ref.set(newQuestion);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Question added successfully')),
    );

    _questionController.clear();
    _numberController.clear();
    optionControllers.forEach((c) => c.clear());
    setState(() {
      _base64Image = null;
      _correctAnswer = null;
    });
  }

  @override
  void dispose() {
    _questionController.dispose();
    _numberController.dispose();
    optionControllers.forEach((c) => c.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Counting Question")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _questionController,
                decoration: const InputDecoration(labelText: 'Question'),
                validator: (value) =>
                value!.isEmpty ? 'Enter question' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _numberController,
                keyboardType: TextInputType.number,
                decoration:
                const InputDecoration(labelText: 'Correct Number (e.g., 3)'),
                validator: (value) =>
                value!.isEmpty ? 'Enter number' : null,
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: const Text('Pick Image'),
              ),
              if (_base64Image != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Image.memory(
                    base64Decode(_base64Image!),
                    height: 100,
                  ),
                ),
              const SizedBox(height: 10),
              const Text("Options (3):"),
              ...List.generate(3, (index) {
                final controller = optionControllers[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: controller,
                          decoration: InputDecoration(
                            labelText: 'Option ${index + 1}',
                          ),
                          onChanged: (_) {
                            setState(() {}); // Refresh to update radio text
                          },
                          validator: (value) =>
                          value!.isEmpty ? 'Enter option' : null,
                        ),
                      ),
                      Radio<String>(
                        value: controller.text,
                        groupValue: _correctAnswer,
                        onChanged: (value) {
                          setState(() {
                            _correctAnswer = controller.text;
                          });
                        },
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('Submit Question'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CountingQuizScreen()),
                  );
                },
                child: const Text('Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
