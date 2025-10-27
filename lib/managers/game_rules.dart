import '../core/constants.dart';
import '../core/types.dart';
import '../models/player_state.dart';
import '../models/obstacle.dart';
import '../models/item.dart';

class GameRules {
  static void applyPhysics(PlayerState p, double dt) {
    if (p.isFlying) {
    } else {
      p.vy += C.gravity * dt;
      p.y += p.vy * dt;
      if (p.y >= C.groundY) {
        p.y = C.groundY;
        p.vy = 0;
        p.grounded = true;
      } else {
        p.grounded = false;
      }
    }
    if (p.hitCooldown > 0) p.hitCooldown -= dt;
    if (p.isForm3 && p.form3Left > 0) p.form3Left -= dt;
    if (p.isForm3 && p.form3Left <= 0) p.isForm3 = false;
  }

  static void groundScoring(
    PlayerState p,
    GroundObstacle obs,
    bool passedFlag,
  ) {
    // tăng điểm khi dino vượt qua
    if (!passedFlag && (obs.x + C.obsW < C.dinoX)) {
      p.score += 1;
    }
  }

  static bool collideRect(
    double ax,
    double ay,
    double aw,
    double ah,
    double bx,
    double by,
    double bw,
    double bh,
  ) {
    return ax < bx + bw && ax + aw > bx && ay < by + bh && ay + ah > by;
  }

  static void checkCollisions({
    required PlayerState p,
    required GroundObstacle ground,
    required List<Ptero> pteros,
  }) {
    final dx = C.dinoX, dy = p.y - C.dinoH;
    // ground
    if (!p.isForm3) {
      if (collideRect(
        dx,
        dy,
        C.dinoW,
        C.dinoH,
        ground.x,
        C.groundY - C.obsH,
        C.obsW,
        C.obsH,
      )) {
        if (p.hitCooldown <= 0) {
          p.hp -= C.hitDamage;
          p.hitCooldown = C.iframe;
        }
      }
    }
    // ptero
    if (p.isFlying && !p.isForm3) {
      for (final t in pteros) {
        if (collideRect(
          dx,
          dy,
          C.dinoW,
          C.dinoH,
          t.x,
          t.y - C.pteroH / 2,
          C.pteroW,
          C.pteroH,
        )) {
          if (p.hitCooldown <= 0) {
            p.hp -= C.hitDamage;
            p.hitCooldown = C.iframe;
          }
        }
      }
    }
  }

  static void checkPickups({
    required PlayerState p,
    required ItemManagerSnapshot items,
  }) {
    final dx = C.dinoX, dy = p.y - C.dinoH;

    void take(Item? it, void Function() onHit) {
      if (it == null) return;
      final hit = collideRect(
        dx,
        dy,
        C.dinoW,
        C.dinoH,
        it.x,
        C.groundY - C.itemH,
        C.itemW,
        C.itemH,
      );
      if (hit) onHit();
    }

    take(items.speed, () => items.consume(ItemType.speed));
    take(items.jump, () => items.consume(ItemType.jump));
    take(items.heal, () => items.consume(ItemType.heal));

    if (!p.isForm3) take(items.fly, () => items.consume(ItemType.fly));
    if (!p.isForm3 && !p.isFlying)
      take(items.form3, () => items.consume(ItemType.form3));
  }
}

class ItemManagerSnapshot {
  final Item? speed, jump, heal, fly, form3;
  final void Function(ItemType type) consume;
  ItemManagerSnapshot({
    required this.speed,
    required this.jump,
    required this.heal,
    required this.fly,
    required this.form3,
    required this.consume,
  });
}
