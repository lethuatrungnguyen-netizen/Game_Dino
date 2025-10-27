import 'dart:ui' as ui;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart' show debugPrint;

class GameAssets {
  static ui.Image? dinoIdle, dinoRun1, dinoRun2;
  static ui.Image? dinoFly1, dinoFly2;
  static ui.Image? dino3_1, dino3_2, dino3_3;

  static ui.Image? itemSpeed, itemJump, itemHeal, itemFly, itemForm3;

  static ui.Image? cactusA1, cactusA2, cactusB1, cactusB2;

  static ui.Image? enemyPtero;

  static Future<void> load() async {
    dinoIdle = await _safe('assets/images/minion.png');
    dinoRun1 = await _safe('assets/images/1.png');
    dinoRun2 = await _safe('assets/images/2.png');
    dinoFly1 = await _safe('assets/images/bay1.png');
    dinoFly2 = await _safe('assets/images/bay2.png');

    dino3_1 = await _safe('assets/images/a.png');
    dino3_2 = await _safe('assets/images/b.png');
    dino3_3 = await _safe('assets/images/c.png');

    itemSpeed = await _safe('assets/images/tangtoc.png');
    itemJump = await _safe('assets/images/nhaycao.png');
    itemHeal = await _safe('assets/images/mau.png');
    itemFly = await _safe('assets/images/sh.png');
    itemForm3 = await _safe('assets/images/chuoi.png');

    cactusA1 = await _safe('assets/images/quaivat.png');
    cactusA2 = await _safe('assets/images/quaivat1.png');
    cactusB1 = await _safe('assets/images/quaivat3.png');
    cactusB2 = await _safe('assets/images/quaivat4.png');

    enemyPtero = await _safe('assets/images/mattrang.png');
  }

  static Future<void> reload() => load();

  static bool get hasRun => dinoRun1 != null && dinoRun2 != null;
  static bool get hasFly => dinoFly1 != null && dinoFly2 != null;
  static bool get hasForm3 =>
      dino3_1 != null && dino3_2 != null && dino3_3 != null;

  static bool get hasCactusA => cactusA1 != null && cactusA2 != null;
  static bool get hasCactusB => cactusB1 != null && cactusB2 != null;

  static Future<ui.Image?> _safe(String path) async {
    try {
      final data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      debugPrint('[Assets] Loaded: $path');
      return frame.image;
    } catch (e) {
      debugPrint('[Assets] Missing: $path — $e');
      return null;
    }
  }
}
