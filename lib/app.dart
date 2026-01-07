// App Widget - Main application configuration
import 'package:flutter/material.dart';
import 'features/home/home_screen.dart';

class SnapLogApp extends StatelessWidget {
  const SnapLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnapLog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
