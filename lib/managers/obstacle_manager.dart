import 'dart:math';
import '../core/constants.dart';
import '../core/types.dart';
import '../models/obstacle.dart';
import '../models/player_state.dart';

class ObstacleManager {
  final _rand = Random();

  GroundObstacle ground = GroundObstacle(x: C.W + 40, kind: GroundKind.A);

  double baseSpeed = C.baseSpeed;

  final List<Ptero> pteros = [];
  double pteroSpawnTimer = 0;

  void reset() {
    baseSpeed = C.baseSpeed;
    ground = GroundObstacle(
      x: C.W + 40 + _rand.nextDouble() * 200,
      kind: _rand.nextBool() ? GroundKind.A : GroundKind.B,
    );
    pteros.clear();
    pteroSpawnTimer = 0;
  }

  void update(double dt) {
    baseSpeed *= (1 + C.speedGrowthPerSec * dt);
    final v = baseSpeed;

    ground.x -= v * dt;
    if (ground.right < -10) {
      ground = GroundObstacle(
        x: C.W + 40 + _rand.nextDouble() * 220,
        kind: _rand.nextBool() ? GroundKind.A : GroundKind.B,
      );
    }
  }

  void updatePteros(double dt, PlayerState player) {
    if (player.isFlying && !player.isForm3) {
      pteroSpawnTimer -= dt;
      if (pteroSpawnTimer <= 0) {
        final y =
            (C.pteroMinY + _rand.nextDouble() * (C.pteroMaxY - C.pteroMinY))
                .clamp(70, C.groundY - 40);
        pteros.add(Ptero(C.W + 20, y.toDouble()));
        pteroSpawnTimer = 1.4 + _rand.nextDouble() * 1.8;
      }
      final pv = baseSpeed * 1.05;
      for (final p in pteros) {
        p.x -= pv * dt;
      }
      pteros.removeWhere((p) => p.x < -C.pteroW - 10);
    } else {
      pteros.clear();
      pteroSpawnTimer = 0;
    }
  }
}
