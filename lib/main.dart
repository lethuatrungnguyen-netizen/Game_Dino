import 'package:flutter/material.dart';
import 'screens/game_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _App());
}

class _App extends StatelessWidget {
  const _App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dino',
      home: const Scaffold(
        // Có Material & Scaffold => tránh lỗi InkWell/ElevatedButton
        body: SafeArea(child: DinoGameView()),
      ),
    );
  }
}
