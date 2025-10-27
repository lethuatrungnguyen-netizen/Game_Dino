import 'package:flutter/material.dart';

class SoundToggle extends StatelessWidget {
  final bool soundOn;
  final VoidCallback onTap;

  const SoundToggle({super.key, required this.soundOn, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      // <- rất quan trọng cho InkWell
      color: const Color.fromARGB(0, 47, 24, 24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(0, 47, 24, 24),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            soundOn ? 'SOUND: ON' : 'SOUND: OFF',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
      ),
    );
  }
}
