import 'dart:async';

import 'package:cricbuzz/test.dart';
import 'package:cricbuzz/winners.dart';
import 'package:flutter/material.dart';


class Success extends StatefulWidget {
  const Success({Key? key}) : super(key: key);

  @override
  State<Success> createState() => _SuccessState();
}

class _SuccessState extends State<Success> {
  int _countDown = 3;

  @override
  void initState() {
    super.initState();
    startCountDown();
  }

  void startCountDown() {
    const oneSec = Duration(seconds: 1);
    Timer.periodic(oneSec, (Timer timer) {
      if (_countDown == 0) {
        timer.cancel();
        navigateToMyWidget();
      } else {
        setState(() {
          _countDown--;
        });
      }
    });
  }

  void navigateToMyWidget() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => WinnerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Redirecting in $_countDown seconds",
                style: TextStyle(fontSize: 20),
              ),
              SizedBox(height: 20),
              Text(
                "Success",
                style: TextStyle(fontSize: 24),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

