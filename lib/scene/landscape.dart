import 'package:flutter/widgets.dart';

import 'epoch_styles.dart';
import 'scene_geometry.dart';
import 'scene_style.dart';

/// Draws the background bands, the sun at [sunElevation], and the mountain
/// in front of it, in the given [style].
///
/// This widget only paints. What drives the elevation (a countdown timer, a
/// sunrise alarm, a drag gesture) is up to the caller.
class Landscape extends StatelessWidget {
  const Landscape({
    super.key,
    required this.sunElevation,
    this.style = EpochStyles.epoch,
  });

  /// 0 hides the sun behind the mountain, 1 puts it at the top of its path.
  final double sunElevation;
  final SceneStyle style;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: LandscapePainter(sunElevation: sunElevation, style: style),
      size: Size.infinite,
    );
  }
}

class LandscapePainter extends CustomPainter {
  const LandscapePainter({required this.sunElevation, required this.style});

  final double sunElevation;
  final SceneStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final geometry = SceneGeometry(size, style);
    for (final (rect, color) in geometry.bandRects()) {
      canvas.drawRect(rect, Paint()..color = color);
    }
    canvas
      ..drawCircle(
        geometry.sunCenter(sunElevation),
        geometry.sunRadius,
        Paint()..color = style.sun,
      )
      ..drawPath(geometry.mountainPath(), Paint()..color = style.mountain);
  }

  @override
  bool shouldRepaint(LandscapePainter oldDelegate) =>
      oldDelegate.sunElevation != sunElevation || oldDelegate.style != style;
}
