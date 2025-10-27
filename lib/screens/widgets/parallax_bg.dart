import 'package:flutter/widgets.dart';

/// Một lớp nền cuộn nhiều lớp đơn giản (tiled) theo worldTime.
class ParallaxBg extends StatelessWidget {
  const ParallaxBg({
    super.key,
    required this.worldTime,
    required this.layers,
    this.overlayColor,
  });

  /// Thời gian thế giới (tăng dần theo game), dùng để dịch nền.
  final double worldTime;

  /// Danh sách lớp nền. speed là số vòng dịch theo giây (1.0 = 1 chiều rộng/giây).
  final List<ParallaxLayer> layers;

  /// Màu phủ lên toàn nền (để làm foreground nổi hơn), có thể null.
  final Color? overlayColor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;

        return Stack(
          fit: StackFit.expand,
          children: [
            for (final l in layers)
              _TiledScrollImage(
                imagePath: l.assetPath,
                dx: -(worldTime * l.speed % 1) * w,
                opacity: l.opacity,
              ),
            if (overlayColor != null) ColoredBox(color: overlayColor!),
          ],
        );
      },
    );
  }
}

class ParallaxLayer {
  final String assetPath;
  final double speed; // đơn vị: phần chiều rộng/giây
  final double opacity; // 0..1
  const ParallaxLayer({
    required this.assetPath,
    required this.speed,
    this.opacity = 1.0,
  });
}

class _TiledScrollImage extends StatelessWidget {
  const _TiledScrollImage({
    required this.imagePath,
    required this.dx,
    required this.opacity,
  });

  final String imagePath;
  final double dx;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;

        final img = Opacity(
          opacity: opacity,
          child: Image.asset(imagePath, fit: BoxFit.cover, width: w, height: h),
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            Transform.translate(offset: Offset(dx, 0), child: img),
            Transform.translate(offset: Offset(dx + w, 0), child: img),
          ],
        );
      },
    );
  }
}
