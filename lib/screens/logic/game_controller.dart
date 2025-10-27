// lib/screens/logic/game_controller.dart
import 'dart:math';
import 'dart:ui' show Rect, Offset;

import '../../core/constants.dart';
import '../../audio/audio_manager.dart';

class Ptero {
  double x;
  double y;
  Ptero({required this.x, required this.y});
}

class GameController {
  // ===== Dino =====
  double dinoY = C.groundY;
  double vy = 0;
  bool grounded = true;

  // ===== Ground obstacle =====
  double obsX = C.W + 20;
  int obsType = 0; // 0 = cactus A, 1 = cactus B
  bool passedThis = false;

  // ===== Game =====
  int score = 0;
  bool over = false;

  // ===== Time / anim / speed =====
  double worldTime = 0;
  double runPhase = 0;
  double baseSpeed = C.baseSpeed;

  double get currentSpeed =>
      baseSpeed * (boostLeft > 0 ? C.boostMultiplier : 1.0);

  // ===== RNG =====
  final Random _rand = Random();

  // ===== Items (positions) =====
  double? speedItemX;
  double? jumpItemX;
  double? healItemX;
  double? flyItemX;
  double? form3ItemX;

  // ===== Timers for spawns =====
  double speedSpawnTimer = 3;
  double jumpSpawnTimer = 5;
  double healSpawnTimer = 7;
  double flyCooldown = 10;
  double form3Cooldown = 14;

  // ===== Boosts / Fly / Form3 =====
  double boostLeft = 0;
  double jumpBoostLeft = 0;

  bool isFlying = false;
  double flightLeft = 0;

  bool isForm3 = false;
  double form3Left = 0;

  // ===== HP & i-frames =====
  int hp = C.maxHP;
  double hitCooldown = 0;

  // ===== Aerial enemies =====
  final List<Ptero> pteros = [];
  double pteroSpawnTimer = 0;

  // ===== Arrow control for flying =====
  bool arrowUpPressed = false;
  bool arrowDownPressed = false;

  // ========= Public API =========
  void reset() {
    over = false;
    score = 0;

    dinoY = C.groundY;
    vy = 0;
    grounded = true;

    obsX = C.W + 20;
    obsType = _rand.nextBool() ? 0 : 1;
    passedThis = false;

    worldTime = 0;
    runPhase = 0;
    baseSpeed = C.baseSpeed;

    speedItemX = null;
    jumpItemX = null;
    healItemX = null;
    flyItemX = null;
    form3ItemX = null;

    speedSpawnTimer = 3;
    jumpSpawnTimer = 5;
    healSpawnTimer = 7;
    flyCooldown = _randIn(C.flyCooldownMin, C.flyCooldownMax);
    form3Cooldown = _randIn(C.form3CooldownMin, C.form3CooldownMax);

    boostLeft = 0;
    jumpBoostLeft = 0;
    isFlying = false;
    flightLeft = 0;

    isForm3 = false;
    form3Left = 0;

    hp = C.maxHP;
    hitCooldown = 0;

    pteros.clear();
    pteroSpawnTimer = 0;

    arrowUpPressed = false;
    arrowDownPressed = false;

    // Bắt đầu nhạc nền (AudioManager.playBgm đã gọi ở view)
    AudioManager.playSfxPath('audio/start.mp3');
  }

  void onTapOrSpace() {
    if (over) {
      reset();
      return;
    }
    _jumpIfPossible();
  }

  // Mũi tên điều khiển bay
  void setArrowUp(bool pressed) => arrowUpPressed = pressed;
  void setArrowDown(bool pressed) => arrowDownPressed = pressed;

  // ========= Main Loop =========
  void update(double dt) {
    if (over) return;

    // Clamp dt nhẹ nhàng
    dt = dt.clamp(0.0, 1 / 30);

    // time & anim
    worldTime += dt;
    runPhase += dt * (0.9 + baseSpeed / 520.0);

    // speed growth
    baseSpeed *= (1 + C.speedGrowthPerSec * dt);

    // timers
    if (boostLeft > 0) boostLeft -= dt;
    if (jumpBoostLeft > 0) jumpBoostLeft -= dt;
    if (hitCooldown > 0) hitCooldown -= dt;

    if (isForm3) {
      form3Left -= dt;
      if (form3Left <= 0) {
        isForm3 = false;
      }
    }

    final v = currentSpeed;

    // ===== Move ground obstacle =====
    obsX -= v * dt;
    if (!passedThis && obsX + C.obsW < C.dinoX) {
      passedThis = true;
      score += 100; // mỗi chướng ngại vượt qua +100 điểm
    }
    if (obsX + C.obsW < -10) {
      obsX = C.W + 40 + _rand.nextDouble() * 220;
      obsType = _rand.nextBool() ? 0 : 1; // xen kẽ A/B
      passedThis = false;
    }

    // ===== Spawn items =====
    _updateItemSpawn(dt, v);

    // ===== Physics & controls =====
    if (isFlying) {
      // điều khiển bằng mũi tên khi bay
      const double flySpeed = 240.0;
      if (arrowUpPressed) dinoY -= flySpeed * dt;
      if (arrowDownPressed) dinoY += flySpeed * dt;

      // drag từ cảm ứng (đã xử lý ở view.onPanUpdate)
      if (dinoY < 70) dinoY = 70;
      if (dinoY > C.groundY) dinoY = C.groundY;

      grounded = dinoY >= C.groundY;
      vy = 0;

      flightLeft -= dt;
      if (flightLeft <= 0) {
        isFlying = false;
        grounded = dinoY >= C.groundY;
        // clear ptero khi hết bay
        pteros.clear();
        pteroSpawnTimer = 0;
      }
    } else {
      // nhảy/rơi
      vy += C.gravity * dt;
      dinoY += vy * dt;
      if (dinoY >= C.groundY) {
        dinoY = C.groundY;
        vy = 0;
        grounded = true;
      } else {
        grounded = false;
      }
    }

    // ===== Aerial obstacles (ptero) chỉ khi đang bay & không form3 =====
    _updatePteros(dt, v);

    // ===== Collisions =====
    _handleCollisions();
  }

  // ========= Internals =========

  void _jumpIfPossible() {
    if (over) return;
    if (isFlying) return;
    if (grounded) {
      final mul = (jumpBoostLeft > 0) ? C.jumpBoostMultiplier : 1.0;
      vy = C.jumpV * mul;
      grounded = false;
      AudioManager.playSfxPath('audio/nhay.mp3');
    }
  }

  void _updateItemSpawn(double dt, double v) {
    // Speed
    speedSpawnTimer -= dt;
    if (speedItemX == null && speedSpawnTimer <= 0) {
      final candidate = C.W + 20 + _rand.nextDouble() * 120;
      // tránh đè lên obstacle
      if (!_overlapX(candidate, C.itemW, obsX, C.obsW)) {
        speedItemX = candidate;
        speedSpawnTimer = _randIn(C.itemSpawnMin, C.itemSpawnMax);
      } else {
        speedSpawnTimer = 1.0; // thử lại sau
      }
    }
    if (speedItemX != null) {
      speedItemX = speedItemX! - v * dt;
      if (speedItemX! < -C.itemW) speedItemX = null;
    }

    // Jump
    jumpSpawnTimer -= dt;
    if (jumpItemX == null && jumpSpawnTimer <= 0) {
      final candidate = C.W + 20 + _rand.nextDouble() * 160;
      if (!_overlapX(candidate, C.itemW, obsX, C.obsW)) {
        // tránh đè lên obstacle, và các item khác:
        if (!_overlapAnyItem(candidate)) {
          jumpItemX = candidate;
          jumpSpawnTimer = _randIn(C.itemSpawnMin, C.itemSpawnMax);
        } else {
          jumpSpawnTimer = 1.0;
        }
      } else {
        jumpSpawnTimer = 1.0;
      }
    }
    if (jumpItemX != null) {
      jumpItemX = jumpItemX! - v * dt;
      if (jumpItemX! < -C.itemW) jumpItemX = null;
    }

    // Heal
    healSpawnTimer -= dt;
    if (healItemX == null && healSpawnTimer <= 0) {
      final candidate = C.W + 20 + _rand.nextDouble() * 200;
      if (!_overlapX(candidate, C.itemW, obsX, C.obsW) &&
          !_overlapAnyItem(candidate)) {
        healItemX = candidate;
        healSpawnTimer = _randIn(C.itemSpawnMin, C.itemSpawnMax);
      } else {
        healSpawnTimer = 1.0;
      }
    }
    if (healItemX != null) {
      healItemX = healItemX! - v * dt;
      if (healItemX! < -C.itemW) healItemX = null;
    }

    // Fly
    flyCooldown -= dt;
    if (!isFlying && flyItemX == null && flyCooldown <= 0) {
      if (_rand.nextDouble() < C.flyItemChance) {
        final candidate = C.W + 60 + _rand.nextDouble() * 260;
        if (!_overlapX(candidate, C.itemW, obsX, C.obsW) &&
            !_overlapAnyItem(candidate)) {
          flyItemX = candidate;
        }
      }
      flyCooldown = _randIn(C.flyCooldownMin, C.flyCooldownMax);
    }
    if (flyItemX != null) {
      flyItemX = flyItemX! - v * dt;
      if (flyItemX! < -C.itemW) flyItemX = null;
    }

    // Form3
    form3Cooldown -= dt;
    if (!isForm3 && form3ItemX == null && form3Cooldown <= 0) {
      if (_rand.nextDouble() < C.form3ItemChance) {
        final candidate = C.W + 60 + _rand.nextDouble() * 280;
        if (!_overlapX(candidate, C.itemW, obsX, C.obsW) &&
            !_overlapAnyItem(candidate)) {
          form3ItemX = candidate;
        }
      }
      form3Cooldown = _randIn(C.form3CooldownMin, C.form3CooldownMax);
    }
    if (form3ItemX != null) {
      form3ItemX = form3ItemX! - v * dt;
      if (form3ItemX! < -C.itemW) form3ItemX = null;
    }
  }

  void _updatePteros(double dt, double v) {
    if (isFlying && !isForm3) {
      pteroSpawnTimer -= dt;
      if (pteroSpawnTimer <= 0) {
        final y =
            (C.pteroMinY + _rand.nextDouble() * (C.pteroMaxY - C.pteroMinY))
                .clamp(70, C.groundY - 40)
                .toDouble();
        pteros.add(Ptero(x: C.W + 20, y: y));
        pteroSpawnTimer = 1.4 + _rand.nextDouble() * 1.6;
      }
      final pv = v * 1.05;
      for (final p in pteros) {
        p.x -= pv * dt;
      }
      pteros.removeWhere((p) => p.x < -C.pteroW - 12);
    } else {
      pteros.clear();
      pteroSpawnTimer = 0;
    }
  }

  void _handleCollisions() {
    final dinoRect = Rect.fromLTWH(C.dinoX, dinoY - C.dinoH, C.dinoW, C.dinoH);

    // ground obstacle
    final obsRect = Rect.fromLTWH(obsX, C.groundY - C.obsH, C.obsW, C.obsH);
    if (!isForm3 && dinoRect.overlaps(obsRect) && hitCooldown <= 0) {
      _takeHit();
    }

    // pteros
    if (isFlying && !isForm3) {
      for (final p in pteros) {
        final r = Rect.fromLTWH(p.x, p.y - C.pteroH / 2, C.pteroW, C.pteroH);
        if (dinoRect.overlaps(r) && hitCooldown <= 0) {
          _takeHit();
          break;
        }
      }
    }

    // pickups
    if (speedItemX != null) {
      final r = Rect.fromLTWH(
        speedItemX!,
        C.groundY - C.itemH,
        C.itemW,
        C.itemH,
      );
      if (dinoRect.overlaps(r)) {
        speedItemX = null; // MẤT item ngay khi ăn
        boostLeft = C.boostDuration;
        AudioManager.playSfxPath('audio/mau.mp3');
      }
    }
    if (jumpItemX != null) {
      final r = Rect.fromLTWH(
        jumpItemX!,
        C.groundY - C.itemH,
        C.itemW,
        C.itemH,
      );
      if (dinoRect.overlaps(r)) {
        jumpItemX = null;
        jumpBoostLeft = C.jumpBoostDuration;
        AudioManager.playSfxPath('audio/mau.mp3');
      }
    }
    if (healItemX != null) {
      final r = Rect.fromLTWH(
        healItemX!,
        C.groundY - C.itemH,
        C.itemW,
        C.itemH,
      );
      if (dinoRect.overlaps(r)) {
        healItemX = null;
        hp = (hp + C.healAmount).clamp(0, C.maxHP);
        AudioManager.playSfxPath('audio/mau.mp3');
      }
    }
    if (flyItemX != null) {
      final r = Rect.fromLTWH(flyItemX!, C.groundY - C.itemH, C.itemW, C.itemH);
      if (dinoRect.overlaps(r)) {
        flyItemX = null;
        isFlying = true;
        flightLeft = 30.0;
        if (dinoY >= C.groundY - 2) dinoY = C.groundY - 40;
        vy = 0;
        AudioManager.playSfxPath('audio/sh.mp3');
      }
    }
    if (form3ItemX != null) {
      final r = Rect.fromLTWH(
        form3ItemX!,
        C.groundY - C.itemH,
        C.itemW,
        C.itemH,
      );
      if (dinoRect.overlaps(r)) {
        form3ItemX = null;
        isForm3 = true;
        form3Left = C.form3Duration;
        // Khi bất tử → xóa ptero ngay
        pteros.clear();
        pteroSpawnTimer = 0;
        AudioManager.playSfxPath('audio/dino3.mp3');
      }
    }
  }

  void _takeHit() {
    hp -= C.hitDamage;
    hitCooldown = C.iframe;
    AudioManager.playSfxPath('audio/vacham1.mp3');
    if (hp <= 0) {
      over = true;
      AudioManager.playSfxPath('audio/vacham2.mp3');
      AudioManager.pauseBgm();
    }
  }

  // ========= utils =========
  double _randIn(double a, double b) => a + _rand.nextDouble() * (b - a);

  bool _overlapX(double x1, double w1, double x2, double w2) {
    return !(x1 + w1 < x2 || x2 + w2 < x1);
  }

  bool _overlapAnyItem(double candidateX) {
    final boxes = <Rect>[];
    if (speedItemX != null) {
      boxes.add(Rect.fromLTWH(speedItemX!, 0, C.itemW, C.itemH));
    }
    if (jumpItemX != null) {
      boxes.add(Rect.fromLTWH(jumpItemX!, 0, C.itemW, C.itemH));
    }
    if (healItemX != null) {
      boxes.add(Rect.fromLTWH(healItemX!, 0, C.itemW, C.itemH));
    }
    if (flyItemX != null) {
      boxes.add(Rect.fromLTWH(flyItemX!, 0, C.itemW, C.itemH));
    }
    if (form3ItemX != null) {
      boxes.add(Rect.fromLTWH(form3ItemX!, 0, C.itemW, C.itemH));
    }
    final me = Rect.fromLTWH(candidateX, 0, C.itemW, C.itemH);
    for (final r in boxes) {
      if (me.overlaps(r)) return true;
    }
    return false;
  }
}
