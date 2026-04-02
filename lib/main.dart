import 'package:flutter/material.dart';
import 'screens/home_screen.dart'; // 引入你的主屏幕

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fair Tracker',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomeScreen(), // 直接启动 HomeScreen
    );
  }
}