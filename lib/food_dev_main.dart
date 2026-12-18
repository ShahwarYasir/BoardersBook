// Dev-only preview; this is not part of the app.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'screens/food_list_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const FoodDevApp());
}

class FoodDevApp extends StatelessWidget {
  const FoodDevApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BoardersBook Food Preview',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const Scaffold(body: FoodListScreen()),
    );
  }
}
