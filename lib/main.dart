
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tracks/SCREENS/welcome.dart';

import 'firebase_options.dart'; 


 // if using named routes

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,

  );
  runApp(MaterialApp(home :MindoraApp()));
}
