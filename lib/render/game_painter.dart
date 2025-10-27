// lib/render/game_painter.dart
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../assets/assets_loader.dart';

class GamePainter extends CustomPainter {
  final double dinoY;
  final double runPhase;
  final bool grounded;

  final double obsX;
  final int obsType;

  final int score;
  final bool playing;
  final bool over;

  final double time;
  final double speed;

  final List<Offset> speedItems;
  final List<Offset> jumpItems;
  final List<Offset> healItems;
  final List<Offset> flyItems;
  final List<Offset> form3Items;

  final bool boostActive;
  final double boostLeft;
  final double jumpBoostLeft;
  final bool isFlying;
  final double flightLeft;

  final bool isForm3;
  final double form3Left;

  final int hp;

  // ===== External BG =====
  final bool useExternalBg;

  // ===== Aerial enemies (ptero) =====
  final List<Offset> pteros;

  const GamePainter({
    // dino
    required this.dinoY,
    required this.runPhase,
    required this.grounded,
    // ground obstacle
    required this.obsX,
    required this.obsType,
    // game
    required this.score,
    required this.playing,
    required this.over,
    // time/speed
    required this.time,
    required this.speed,
    // items
    this.speedItems = const [],
    this.jumpItems = const [],
    this.healItems = const [],
    this.flyItems = const [],
    this.form3Items = const [],
    // boosts / fly / form3
    this.boostActive = false,
    this.boostLeft = 0,
    this.jumpBoostLeft = 0,
    this.isFlying = false,
    this.flightLeft = 0,
    this.isForm3 = false,
    this.form3Left = 0,
    // hp
    required this.hp,
    // bg + pteros
    this.useExternalBg = true,
    this.pteros = const [],
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / C.W;
    final sy = size.height / C.H;
    canvas.save();
    canvas.scale(sx, sy);

    // nếu không dùng nền ngoài, vẽ trời đơn giản
    if (!useExternalBg) {
      _drawSky(canvas, time);
    }
    _drawGround(canvas);

    // dino (ưu tiên form3 > fly > run/idle), KHÔNG vẽ bóng/bụi
    _drawDino(
      canvas,
      Offset(C.dinoX, dinoY),
      runPhase,
      grounded,
      isFlying,
      isForm3,
    );

    // chướng ngại mặt đất
    _drawGroundObstacle(canvas, obsX, obsType, time);

    // items
    _drawItems(canvas);

    // ptero (kẻ bay)
    _drawPteros(canvas, pteros);

    // HUD
    _drawHUD(canvas);

    if (!playing && !over) {
      _centerText(canvas, C.W, C.H, 'TAP/SPACE TO START', Palette.hint);
    }
    if (over) {
      _centerText(canvas, C.W, C.H, 'GAME OVER — TAP TO RESTART', Palette.hint);
    }

    canvas.restore();
  }

  // ===== Background =====
  void _drawSky(Canvas canvas, double t) {
    final top = Color.lerp(
      C.skyTop,
      const Color(0xFF0B1220),
      (sin(t * 0.2) * 0.5 + 0.5) * 0.2,
    )!;
    final bottom = Color.lerp(
      C.skyBottom,
      const Color(0xFF202B3C),
      (cos(t * 0.2) * 0.5 + 0.5) * 0.2,
    )!;
    final rect = Rect.fromLTWH(0, 0, C.W, C.H);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [top, bottom],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  void _drawGround(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(0, C.groundY, C.W, C.H - C.groundY),
      Paint()..color = C.groundDark,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, C.groundY, C.W, 4),
      Paint()..color = C.groundLine,
    );
  }

  // ===== Dino =====
  void _drawDino(
    Canvas canvas,
    Offset base,
    double t,
    bool grounded,
    bool flying,
    bool form3,
  ) {
    ui.Image? img;

    if (form3 && GameAssets.dino3_1 != null) {
      final phase = (t * 10) % 3;
      if (phase < 1) {
        img = GameAssets.dino3_1;
      } else if (phase < 2) {
        img = GameAssets.dino3_2;
      } else {
        img = GameAssets.dino3_3;
      }
    } else if (flying &&
        GameAssets.dinoFly1 != null &&
        GameAssets.dinoFly2 != null) {
      final phase = (t * 8) % 2;
      img = (phase < 1) ? GameAssets.dinoFly1 : GameAssets.dinoFly2;
    } else if (grounded &&
        GameAssets.dinoRun1 != null &&
        GameAssets.dinoRun2 != null) {
      final phase = (t * 8) % 2;
      img = (phase < 1) ? GameAssets.dinoRun1 : GameAssets.dinoRun2;
    } else if (GameAssets.dinoIdle != null) {
      img = GameAssets.dinoIdle;
    }

    if (img != null) {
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

  // ===== Ground obstacle (2 dạng, mỗi dạng 2 khung) =====
  void _drawGroundObstacle(Canvas canvas, double x, int type, double t) {
    final y = C.groundY.toDouble();
    ui.Image? f1;
    ui.Image? f2;
    if (type == 0) {
      f1 = GameAssets.cactusA1;
      f2 = GameAssets.cactusA2;
    } else {
      f1 = GameAssets.cactusB1;
      f2 = GameAssets.cactusB2;
    }
    // Có cả 2 khung -> hoạt hoạ ~6fps
    if (f1 != null && f2 != null) {
      final phase = (t * 6) % 2;
      final ui.Image img = (phase < 1) ? f1 : f2;
      final dst = Rect.fromLTWH(x, y - C.obsH, C.obsW, C.obsH);
      final src = Rect.fromLTWH(
        0,
        0,
        img.width.toDouble(),
        img.height.toDouble(),
      );
      final p = Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false;
      canvas.drawImageRect(img, src, dst, p);
      return;
    }
    // Có 1 khung -> vẽ tĩnh
    final ui.Image? single = f1 ?? f2;
    if (single != null) {
      final dst = Rect.fromLTWH(x, y - C.obsH, C.obsW, C.obsH);
      final src = Rect.fromLTWH(
        0,
        0,
        single.width.toDouble(),
        single.height.toDouble(),
      );
      final p = Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false;
      canvas.drawImageRect(single, src, dst, p);
    }
    // nếu thiếu ảnh -> không vẽ gì (đã yêu cầu xoá fallback vector)
  }

  // ===== Items =====
  void _drawItems(Canvas canvas) {
    void drawList(List<Offset> list, ui.Image? img, Color fallback) {
      for (final o in list) {
        final rr = RRect.fromRectAndRadius(
          Rect.fromLTWH(o.dx, C.groundY - C.itemH, C.itemW, C.itemH),
          const Radius.circular(6),
        );
        if (img != null) {
          _drawImageInRRect(canvas, img, rr);
        } else {
          canvas.drawRRect(rr, Paint()..color = fallback);
        }
      }
    }

    drawList(speedItems, GameAssets.itemSpeed, const Color(0xFF49C6E5));
    drawList(jumpItems, GameAssets.itemJump, const Color(0xFFB388FF));
    drawList(healItems, GameAssets.itemHeal, const Color(0xFFFF6B6B));
    drawList(flyItems, GameAssets.itemFly, const Color(0xFF22D3EE));
    drawList(form3Items, GameAssets.itemForm3, const Color(0xFFFFD54F));
  }

  void _drawImageInRRect(Canvas canvas, ui.Image img, RRect rr) {
    final dst = rr.outerRect;
    final src = Rect.fromLTWH(
      0,
      0,
      img.width.toDouble(),
      img.height.toDouble(),
    );
    final p = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    canvas.save();
    final clip = Path()..addRRect(rr);
    canvas.clipPath(clip);
    canvas.drawImageRect(img, src, dst, p);
    canvas.restore();
  }

  // ===== Aerial enemies =====
  void _drawPteros(Canvas canvas, List<Offset> list) {
    final ui.Image? img = GameAssets.enemyPtero;
    if (img == null) return;
    final p = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;

    for (final o in list) {
      final dst = Rect.fromLTWH(o.dx, o.dy - C.pteroH / 2, C.pteroW, C.pteroH);
      final src = Rect.fromLTWH(
        0,
        0,
        img.width.toDouble(),
        img.height.toDouble(),
      );
      canvas.drawImageRect(img, src, dst, p);
    }
  }

  // ======= HUD (NHÃN BÊN TRÁI CÁC THANH) =======
  void _drawHUD(Canvas canvas) {
    // ==== PHẦN CÓ THỂ CHỈNH LINH HOẠT ====
    const double scoreTop = 40; // <-- vị trí Y của score
    const double hpW = 120.0; // <-- chiều rộng thanh HP
    const double hpH = 10.0; // <-- chiều cao thanh HP
    const double barsW = 120.0; // <-- chiều rộng các thanh timer
    const double barsH = 6.0; // <-- chiều cao các thanh timer
    const double barsGap = 6.0; // <-- khoảng cách giữa các thanh timer
    const double groupLeftPad = 12.0; // <-- lề phải (cách mép màn hình)
    const double topOffset = 10.0; // <-- vị trí Y bắt đầu nhóm thanh
    const double labelPad = 6.0; // <-- khoảng cách nhãn so với mép trái thanh
    // =====================================

    // Score (góc trái)
    final tpScore = TextPainter(
      text: TextSpan(text: 'Score: $score', style: Palette.hud),
      textDirection: TextDirection.ltr,
    )..layout();
    tpScore.paint(canvas, Offset(8, scoreTop));

    // Góc phải trên: HP + các thanh timer (JUMP/DINO2/DINO3/SPD)
    final double barsLeftX = C.W - groupLeftPad - hpW; // dùng hpW cho HP
    final double yTop = topOffset;

    // === HP ===
    final double hpRatio = (hp.clamp(0, C.maxHP) / C.maxHP).toDouble().clamp(
      0.0,
      1.0,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(barsLeftX, yTop, hpW, hpH),
        const Radius.circular(6),
      ),
      Paint()..color = Colors.white12,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(barsLeftX, yTop, hpW * hpRatio, hpH),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF22C55E),
    );
    // Nhãn HP bên trái
    _drawBarLabelLeft(
      canvas,
      text: 'HP',
      barLeftX: barsLeftX,
      yCenter: yTop + hpH / 2,
      labelPad: labelPad,
    );

    // === TIMER BARS (không hiện số giây, chỉ fill % thời gian) ===
    double by = yTop + hpH + 8; // bắt đầu dưới HP

    const double boostMax = C.boostDuration;
    const double jumpMax = C.jumpBoostDuration;
    const double form3Max = C.form3Duration;
    const double flyMax = 30.0;

    final double pJump = (jumpBoostLeft > 0 ? (jumpBoostLeft / jumpMax) : 0.0)
        .clamp(0.0, 1.0);
    final double pSpd = (boostLeft > 0 ? (boostLeft / boostMax) : 0.0).clamp(
      0.0,
      1.0,
    );
    final double pForm3 =
        ((isForm3 && form3Left > 0) ? (form3Left / form3Max) : 0.0).clamp(
          0.0,
          1.0,
        );
    final double pFly =
        ((isFlying && flightLeft > 0) ? (flightLeft / flyMax) : 0.0).clamp(
          0.0,
          1.0,
        );

    void drawTimerBarLeft({
      required double progress,
      required Color color,
      required String label,
    }) {
      if (progress <= 0) return;
      // nền
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barsLeftX, by, barsW, barsH),
          const Radius.circular(4),
        ),
        Paint()..color = Colors.white12,
      );
      // fill
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barsLeftX, by, barsW * progress, barsH),
          const Radius.circular(4),
        ),
        Paint()..color = color,
      );
      // nhãn bên trái, sát mép
      _drawBarLabelLeft(
        canvas,
        text: label,
        barLeftX: barsLeftX,
        yCenter: by + barsH / 2,
        labelPad: labelPad,
      );
      by += barsH + barsGap;
    }

    // Thứ tự yêu cầu: JUMP, DINO2, DINO3, SPD
    drawTimerBarLeft(
      progress: pJump,
      color: const Color(0xFF22D3EE),
      label: 'JUMP',
    );
    drawTimerBarLeft(
      progress: pFly,
      color: const Color(0xFF22D3EE),
      label: 'DINO2',
    );
    drawTimerBarLeft(
      progress: pForm3,
      color: const Color(0xFF22D3EE),
      label: 'DINO3',
    );
    drawTimerBarLeft(
      progress: pSpd,
      color: const Color(0xFF22D3EE),
      label: 'SPD',
    );
  }

  // Nhãn nhỏ đặt BÊN TRÁI, canh phải sát mép thanh
  void _drawBarLabelLeft(
    Canvas canvas, {
    required String text,
    required double barLeftX, // x bắt đầu của thanh
    required double yCenter, // tâm theo trục dọc của thanh
    double labelPad = 6.0, // <-- bạn có thể chỉnh khoảng cách nhãn so với thanh
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: ui.Color.fromARGB(179, 227, 6, 105),
          fontSize: 11,
          height: 1,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 160);

    // canh phải: đặt x = barLeftX - labelPad - width
    final dx = barLeftX - labelPad - tp.width;
    final dy = yCenter - tp.height / 2;
    tp.paint(canvas, Offset(dx, dy));
  }

  void _centerText(
    Canvas canvas,
    double W,
    double H,
    String text,
    TextStyle style,
  ) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: W);
    final pos = Offset((W - tp.width) / 2, (H - tp.height) / 2);
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant GamePainter old) =>
      old.dinoY != dinoY ||
      old.runPhase != runPhase ||
      old.grounded != grounded ||
      old.obsX != obsX ||
      old.obsType != obsType ||
      old.score != score ||
      old.playing != playing ||
      old.over != over ||
      old.time != time ||
      old.speed != speed ||
      old.hp != hp ||
      old.boostActive != boostActive ||
      old.boostLeft != boostLeft ||
      old.jumpBoostLeft != jumpBoostLeft ||
      old.isFlying != isFlying ||
      old.flightLeft != flightLeft ||
      old.isForm3 != isForm3 ||
      old.form3Left != form3Left ||
      !_listEquals(old.speedItems, speedItems) ||
      !_listEquals(old.jumpItems, jumpItems) ||
      !_listEquals(old.healItems, healItems) ||
      !_listEquals(old.flyItems, flyItems) ||
      !_listEquals(old.form3Items, form3Items) ||
      !_listEquals(old.pteros, pteros);

  bool _listEquals(List<Offset> a, List<Offset> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
