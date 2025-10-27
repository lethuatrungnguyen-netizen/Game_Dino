import 'package:flutter/material.dart';

class GameOverOverlay extends StatelessWidget {
  final int score;
  final VoidCallback onPlayAgain;

  const GameOverOverlay({
    super.key,
    required this.score,
    required this.onPlayAgain,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      // <- có Material để ElevatedButton/Ink hiệu lực
      color: Colors.black.withOpacity(0.35),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          width: 520,
          decoration: BoxDecoration(
            color: const Color(0xFF1B2430).withOpacity(0.9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'GAME OVER',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Score: $score',
                style: const TextStyle(
                  color: Color.fromARGB(179, 237, 80, 80),
                  fontSize: 30,
                ),
              ),
              const SizedBox(height: 35),
              ElevatedButton(
                onPressed: onPlayAgain,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 28, vertical: 25),
                  child: Text('PLAY AGAIN'),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Tap/Space để chơi lại',
                style: TextStyle(color: Colors.white30, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
