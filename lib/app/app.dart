import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import 'theme.dart';

class CompoundInterestApp extends StatelessWidget {
  const CompoundInterestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Compound Interest Calculator',
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}