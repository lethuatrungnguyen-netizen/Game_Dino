import 'dart:math';
import '../core/constants.dart';
import '../core/types.dart';
import '../models/item.dart';
import '../models/obstacle.dart';

class ItemManager {
  final _rand = Random();

  Item? speed, jump, heal, fly, form3;
  double speedTimer = 3, jumpTimer = 5, healTimer = 7;
  double flyCooldown = 10, form3Cooldown = 14;

  void reset() {
    speed = jump = heal = fly = form3 = null;
    speedTimer = 3;
    jumpTimer = 5;
    healTimer = 7;
    flyCooldown = _randIn(C.flyCooldownMin, C.flyCooldownMax);
    form3Cooldown = _randIn(C.form3CooldownMin, C.form3CooldownMax);
  }

  void update(double dt, GroundObstacle obs, double v) {
    // Speed
    speedTimer -= dt;
    if (speed == null && speedTimer <= 0) {
      final x = _spawnXAvoidingObs(obs, 120);
      speed = Item(x: x, type: ItemType.speed);
      speedTimer = _randIn(C.itemSpawnMin, C.itemSpawnMax);
    }
    speed = _advance(speed, dt, v);

    // Jump
    jumpTimer -= dt;
    if (jump == null && jumpTimer <= 0) {
      final x = _spawnXAvoidingObs(obs, 160);
      jump = Item(x: x, type: ItemType.jump);
      jumpTimer = _randIn(C.itemSpawnMin, C.itemSpawnMax);
    }
    jump = _advance(jump, dt, v);

    // Heal
    healTimer -= dt;
    if (heal == null && healTimer <= 0) {
      final x = _spawnXAvoidingObs(obs, 200);
      heal = Item(x: x, type: ItemType.heal);
      healTimer = _randIn(C.itemSpawnMin, C.itemSpawnMax);
    }
    heal = _advance(heal, dt, v);

    // Fly (hiếm)
    flyCooldown -= dt;
    if (fly == null && flyCooldown <= 0) {
      if (_rand.nextDouble() < C.flyItemChance) {
        final x = _spawnXAvoidingObs(obs, 240);
        fly = Item(x: x, type: ItemType.fly);
      }
      flyCooldown = _randIn(C.flyCooldownMin, C.flyCooldownMax);
    }
    fly = _advance(fly, dt, v);

    form3Cooldown -= dt;
    if (form3 == null && form3Cooldown <= 0) {
      if (_rand.nextDouble() < C.form3ItemChance) {
        final x = _spawnXAvoidingObs(obs, 280);
        form3 = Item(x: x, type: ItemType.form3);
      }
      form3Cooldown = _randIn(C.form3CooldownMin, C.form3CooldownMax);
    }
    form3 = _advance(form3, dt, v);
  }

  Item? _advance(Item? it, double dt, double v) {
    if (it == null) return null;
    it.x -= v * dt;
    if (it.right < -C.itemW) return null;
    return it;
  }

  double _spawnXAvoidingObs(GroundObstacle obs, double extra) {
    final minX = obs.right + extra;
    return minX + _rand.nextDouble() * 260;
  }

  double _randIn(double a, double b) => a + _rand.nextDouble() * (b - a);
}
