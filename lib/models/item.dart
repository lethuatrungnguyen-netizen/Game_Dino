import '../core/constants.dart';
import '../core/types.dart';

class Item {
  double x;
  final ItemType type;
  Item({required this.x, required this.type});

  double get left => x;
  double get right => x + C.itemW;
  double get top => C.groundY - C.itemH;
  double get bottom => C.groundY;
}
