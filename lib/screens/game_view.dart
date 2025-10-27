// lib/screens/game_view.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';

import '../core/constants.dart';
import '../assets/assets_loader.dart' show GameAssets;
import '../audio/audio_manager.dart';
import '../render/game_painter.dart';
import 'logic/game_controller.dart';
import 'widgets/parallax_bg.dart';
import 'widgets/game_over_overlay.dart';
import 'widgets/sound_toggle.dart';

class DinoGameView extends StatefulWidget {
  const DinoGameView({super.key});
  @override
  State<DinoGameView> createState() => _DinoGameViewState();
}

class _DinoGameViewState extends State<DinoGameView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _lastTs = 0;

  final controller = GameController();
  final _focus = FocusNode();

  bool soundOn = true;

  @override
  void initState() {
    super.initState();

    // === AUDIO ===
    AudioManager.init();
    AudioManager.setMuted(false);
    AudioManager.playBgm(path: C.bgmAsset); // nhạc nền xuyên suốt

    // === ASSETS ===
    GameAssets.load().then((_) {
      if (mounted) setState(() {});
    });

    // === GAME ===
    controller.reset();

    // === LOOP ===
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focus.dispose();
    AudioManager.dispose();
    super.dispose();
  }

  void _onTick(Duration ts) {
    final t = ts.inMicroseconds / 1e6;
    var dt = _lastTs == 0 ? 0.0 : (t - _lastTs);
    _lastTs = t;
    if (dt <= 0 || dt > 1 / 15) dt = 1 / 60; // clamp nhẹ

    controller.update(dt);
    if (mounted) setState(() {});
  }

  void _onRawKey(RawKeyEvent e) {
    final key = e.logicalKey;
    final isDown = e is RawKeyDownEvent;

    if (isDown &&
        (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter)) {
      controller.onTapOrSpace();
    }

    // BẬT điều khiển mũi tên khi bay:
    if (key == LogicalKeyboardKey.arrowUp) {
      controller.setArrowUp(isDown);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      controller.setArrowDown(isDown);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: RawKeyboardListener(
        focusNode: _focus,
        autofocus: true,
        onKey: _onRawKey,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: controller.onTapOrSpace,
          onPanUpdate: (details) {
            if (!controller.over && controller.isFlying) {
              controller.dinoY -= details.delta.dy * 0.9;
              if (controller.dinoY < 70) controller.dinoY = 70;
              if (controller.dinoY > C.groundY) controller.dinoY = C.groundY;
              setState(() {});
            }
          },
          child: LayoutBuilder(
            builder: (context, c) {
              return Stack(
                children: [
                  // ===== Parallax full-screen =====
                  Positioned.fill(
                    child: ParallaxBg(
                      worldTime: controller.worldTime,
                      layers: const [
                        ParallaxLayer(
                          assetPath: 'assets/images/bgr4.png',
                          speed: 0.02,
                          opacity: 0.75,
                        ),
                        ParallaxLayer(
                          assetPath: 'assets/images/bgr4.png',
                          speed: 0.06,
                          opacity: 0.95,
                        ),
                      ],
                      overlayColor: Colors.black.withOpacity(0.06),
                    ),
                  ),

                  // ===== Game (fill) =====
                  Positioned.fill(
                    child: CustomPaint(
                      painter: GamePainter(
                        // dino & state
                        dinoY: controller.dinoY,
                        runPhase: controller.runPhase,
                        grounded: controller.grounded,
                        // obstacle
                        obsX: controller.obsX,
                        obsType: controller.obsType,
                        // game
                        score: controller.score,
                        playing: !controller.over,
                        over: controller.over,
                        // time/speed
                        time: controller.worldTime,
                        speed: controller.currentSpeed,
                        // items
                        speedItems: [
                          if (controller.speedItemX != null)
                            Offset(
                              controller.speedItemX!,
                              C.groundY.toDouble(),
                            ),
                        ],
                        jumpItems: [
                          if (controller.jumpItemX != null)
                            Offset(controller.jumpItemX!, C.groundY.toDouble()),
                        ],
                        healItems: [
                          if (controller.healItemX != null)
                            Offset(controller.healItemX!, C.groundY.toDouble()),
                        ],
                        flyItems: [
                          if (controller.flyItemX != null)
                            Offset(controller.flyItemX!, C.groundY.toDouble()),
                        ],
                        form3Items: [
                          if (controller.form3ItemX != null)
                            Offset(
                              controller.form3ItemX!,
                              C.groundY.toDouble(),
                            ),
                        ],
                        // boosts / fly / form3
                        boostActive: controller.boostLeft > 0,
                        boostLeft: controller.boostLeft,
                        jumpBoostLeft: controller.jumpBoostLeft,
                        isFlying: controller.isFlying,
                        flightLeft: controller.flightLeft,
                        isForm3: controller.isForm3,
                        form3Left: controller.form3Left,
                        // hp
                        hp: controller.hp,
                        // external bg
                        useExternalBg: true,
                        // aerial enemies
                        pteros: controller.pteros
                            .map((p) => Offset(p.x, p.y))
                            .toList(),
                      ),
                    ),
                  ),

                  // ===== Game Over =====
                  if (controller.over)
                    Positioned.fill(
                      child: GameOverOverlay(
                        score: controller.score,
                        onPlayAgain: controller.reset,
                      ),
                    ),

                  // ===== Sound toggle (góc trái trên) =====
                  Positioned(
                    left: 8,
                    top: 8,
                    child: SoundToggle(
                      soundOn: soundOn,
                      onTap: () {
                        setState(() {
                          soundOn = !soundOn;
                          AudioManager.setMuted(!soundOn);
                          if (soundOn) {
                            AudioManager.resumeBgm();
                          } else {
                            AudioManager.pauseBgm();
                          }
                        });
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
