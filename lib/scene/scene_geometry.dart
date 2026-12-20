import 'dart:math' as math;
import 'dart:ui';

import 'scene_style.dart';

/// Lays out the landscape for a given canvas [size] and [style].
///
/// The square artwork is drawn into a [stage] as wide as the canvas's
/// shorter side, centred horizontally and resting on the bottom edge; it is
/// never stretched. The background bands span the full canvas width, and the
/// first one fills the sky above the stage, where the sun may rise.
///
/// The sun's position is described by an *elevation*: 0 means fully hidden
/// behind the mountain, 1 means at the top of its path.
class SceneGeometry {
  SceneGeometry(this.size, this.style) : stage = _stageFor(size);

  final Size size;
  final SceneStyle style;

  /// The square the artwork is drawn into.
  final Rect stage;

  static Rect _stageFor(Size size) {
    final side = size.shortestSide;
    return Rect.fromLTWH(
      (size.width - side) / 2,
      size.height - side,
      side,
      side,
    );
  }

  /// Where the sun's centre sits at elevation 1, as a fraction of the
  /// canvas height.
  static const double _zenithFraction = 0.16;

  /// Converts a fraction of the artwork's height to a canvas y coordinate.
  double stageY(double fraction) => stage.top + fraction * stage.height;

  double _stageX(double fraction) => stage.left + fraction * stage.width;

  /// The y coordinate of the mountain's flat top.
  double get horizonY => stageY(style.horizon);

  double get sunRadius => stage.width * style.sunRadius;

  /// The sun's centre when it has just disappeared behind the mountain.
  double get _hiddenY => horizonY + sunRadius;

  double get _zenithY =>
      math.max(size.height * _zenithFraction, sunRadius * 1.5);

  /// How many pixels the sun travels from elevation 0 to elevation 1.
  double get sunTravel => _hiddenY - _zenithY;

  Offset sunCenter(double elevation) {
    final e = elevation.clamp(0.0, 1.0);
    return Offset(stage.center.dx, _hiddenY - e * sunTravel);
  }

  /// The background stripes as canvas rectangles, top to bottom.
  Iterable<(Rect, Color)> bandRects() sync* {
    final bands = style.bands;
    for (var i = 0; i < bands.length; i++) {
      final top = i == 0 ? 0.0 : stageY(bands[i].top);
      final bottom = i + 1 < bands.length
          ? stageY(bands[i + 1].top)
          : size.height;
      yield (Rect.fromLTRB(0, top, size.width, bottom), bands[i].color);
    }
  }

  /// The trapezoid that runs from the plateau down to the stage's bottom
  /// corners.
  Path mountainPath() {
    return Path()
      ..moveTo(_stageX(style.plateauLeft), horizonY)
      ..lineTo(_stageX(style.plateauRight), horizonY)
      ..lineTo(stage.right, stage.bottom)
      ..lineTo(stage.left, stage.bottom)
      ..close();
  }

  /// The band of the stage below the horizon, for placing things on the
  /// mountain.
  Rect get mountainFace =>
      Rect.fromLTRB(stage.left, horizonY, stage.right, stage.bottom);
}
