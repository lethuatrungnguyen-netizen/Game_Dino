import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../assets/assets_loader.dart';

class DinoAnimator {
  static void draw({
    required Canvas canvas,
    required Offset base,
    required double t,
    required bool grounded,
    required bool flying,
    required bool form3,
  }) {
    ui.Image? img;
    if (form3 && GameAssets.hasForm3) {
      final phase = (t * 10) % 3;
      img = phase < 1
          ? GameAssets.dino3_1
          : (phase < 2 ? GameAssets.dino3_2 : GameAssets.dino3_3);
    } else if (flying && GameAssets.hasFly) {
      final phase = (t * 8) % 2;
      img = phase < 1 ? GameAssets.dinoFly1 : GameAssets.dinoFly2;
    } else if (grounded && GameAssets.hasRun) {
      final phase = (t * 8) % 2;
      img = phase < 1 ? GameAssets.dinoRun1 : GameAssets.dinoRun2;
    } else {
      img = GameAssets.dinoIdle ?? GameAssets.dinoRun1;
    }
    if (img == null) return;

    final src = Rect.fromLTWH(
      0,
      0,
      img.width.toDouble(),
      img.height.toDouble(),
    );
    final dst = Rect.fromLTWH(
      base.dx.roundToDouble(),
      (base.dy - C.dinoH).roundToDouble(),
      C.dinoW,
      C.dinoH,
    );
    final p = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    canvas.drawImageRect(img, src, dst, p);
  }
}
