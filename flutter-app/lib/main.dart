/// Find JM! - Picture Puzzle Game
/// Entry point for the JM Travel game
import 'package:flutter/material.dart';
import 'games/jm_travel/theme/jm_theme.dart';
import 'games/jm_travel/screens/title_screen.dart';

void main() {
  runApp(const FindJMApp());
}

class FindJMApp extends StatelessWidget {
  const FindJMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Find JM!',
      theme: JMTheme.theme,
      debugShowCheckedModeBanner: false,
      home: const TitleScreen(),
    );
  }
}
