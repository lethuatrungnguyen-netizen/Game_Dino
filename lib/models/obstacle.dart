import '../core/constants.dart';
import '../core/types.dart';

class GroundObstacle {
  double x;
  final GroundKind kind;
  GroundObstacle({required this.x, required this.kind});

  double get left => x;
  double get right => x + C.obsW;
  double get top => C.groundY - C.obsH;
  double get bottom => C.groundY;
}

class Ptero {
  double x, y;
  Ptero(this.x, this.y);
}
