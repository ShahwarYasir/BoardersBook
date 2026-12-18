// Dev-only preview; this is not part of the app.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'screens/map_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MapDevApp());
}

class MapDevApp extends StatelessWidget {
  const MapDevApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BoardersBook Map Preview',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.lightTheme,
    home: const MapScreen(),
  );
}
