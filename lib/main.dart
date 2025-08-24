import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cricbuzz/Dashboard.dart';
import 'package:cricbuzz/leagues.dart';
import 'package:cricbuzz/login.dart';
import 'package:cricbuzz/officialdashboard.dart';
import 'package:cricbuzz/teamrankings.dart';
import 'package:cricbuzz/test.dart';
import 'package:cricbuzz/trendingplayer.dart';
import 'package:cricbuzz/upcomingMatches.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

void main()async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
);

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({Key? key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState(){
    super.initState();
  
    // Navigate to the desired page after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Login()),
      );
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/live.jpg"), // Add your background imageq
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child:
              CircularProgressIndicator(), // You can add a logo or any other widget here
        ),
      ),
    );
  }
}
