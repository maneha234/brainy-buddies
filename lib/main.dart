import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:untitled/pob.dart';
import 'package:untitled/pobquiz.dart';
import 'package:untitled/poemuser.dart';
import 'package:untitled/posmsadmin.dart';
import 'package:untitled/shapeadmin.dart';
import 'package:untitled/shapeadminquiz.dart';
import 'package:untitled/vegepage.dart';
import 'package:untitled/vegequizuadmin.dart';

import '123page.dart';
import 'Abcscreen.dart';
import 'Adminpage.dart';
import 'Firstpage.dart';
import 'Loginpage.dart';
import 'Splasgpage.dart';
import 'additem.dart';
import 'changepassw.dart';
import 'colourquizadmin.dart';
import 'coloursadmin.dart';
import 'firebase_options.dart';
import 'fruitquiz.dart';
import 'fruitsadmin.dart';
import 'homepage.dart';
import 'islamicadmin.dart';

Future<void> main()async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home:
      //UserVideoPage(),
      //AdminVideoUploadPage(),
      //AdminScreen5(),
      //AdminColorScreen(),
      //AdminShapesScreen(),
      //AdminVegetableQuizPage(),
      //AdminFruitQuizPage(),
      //AlphabetScreen()
      //Adminportal()
      //AddAlphabetItemScreen(),
      //firstpage(),
      //CountingScreen(),
      //AdminBodyScreen(),
      //AdminFruitScreen(),
      //ChangePasswordPage(),
      SplashScreen(),
      //IslamicAdminPage(),
      //AdminVegetableScreen(),
      //AdminQuizScreen(),
      //First(),
      //AdminShapeQuizPage(),
      //LearningAppScreen(),
    );
  }}