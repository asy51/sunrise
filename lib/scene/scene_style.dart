import 'dart:ui';

/// A horizontal stripe of the background, from [top] down to the next band's
/// top (or the bottom of the canvas). [top] is a fraction of the artwork's
/// height; the first band also fills any sky above the artwork.
class SceneBand {
  const SceneBand(this.top, this.color);

  final double top;
  final Color color;

  static SceneBand lerp(SceneBand a, SceneBand b, double t) =>
      SceneBand(lerpDouble(a.top, b.top, t)!, Color.lerp(a.color, b.color, t)!);

  @override
  bool operator ==(Object other) =>
      other is SceneBand && other.top == top && other.color == color;

  @override
  int get hashCode => Object.hash(top, color);
}

/// Everything that makes one version of the artwork look the way it does:
/// colors and proportions. All positions are fractions of the square
/// artwork, measured from its top-left corner.
///
/// The drawing code reads only this, so new versions are plain data, and
/// [lerp] can blend between versions (for example, night to day for a
/// sunrise alarm).
class SceneStyle {
  const SceneStyle({
    required this.bands,
    required this.sun,
    required this.mountain,
    required this.ink,
    required this.dots,
    this.horizon = 703 / 1200,
    this.plateauLeft = 391 / 1200,
    this.plateauRight = 809 / 1200,
    this.sunRadius = 91 / 1200,
  });

  /// Background stripes, top to bottom; at least one, and the first starts
  /// at 0.
  final List<SceneBand> bands;
  final Color sun;
  final Color mountain;

  /// Color for text drawn on the mountain, such as the timer.
  final Color ink;

  /// Color of the dot mark in the corner.
  final Color dots;

  /// Height of the mountain's flat top.
  final double horizon;
  final double plateauLeft;
  final double plateauRight;
  final double sunRadius;

  /// The color at the top of the screen, behind the status bar.
  Color get sky => bands.first.color;

  /// Blends two styles. Bands blend one-to-one when both styles have the
  /// same number of bands; otherwise the band layout switches at the
  /// halfway point while the other properties still blend.
  static SceneStyle lerp(SceneStyle a, SceneStyle b, double t) {
    double d(double x, double y) => lerpDouble(x, y, t)!;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    final bands = a.bands.length == b.bands.length
        ? [
            for (var i = 0; i < a.bands.length; i++)
              SceneBand.lerp(a.bands[i], b.bands[i], t),
          ]
        : (t < 0.5 ? a.bands : b.bands);
    return SceneStyle(
      bands: bands,
      sun: c(a.sun, b.sun),
      mountain: c(a.mountain, b.mountain),
      ink: c(a.ink, b.ink),
      dots: c(a.dots, b.dots),
      horizon: d(a.horizon, b.horizon),
      plateauLeft: d(a.plateauLeft, b.plateauLeft),
      plateauRight: d(a.plateauRight, b.plateauRight),
      sunRadius: d(a.sunRadius, b.sunRadius),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SceneStyle &&
      _listEquals(other.bands, bands) &&
      other.sun == sun &&
      other.mountain == mountain &&
      other.ink == ink &&
      other.dots == dots &&
      other.horizon == horizon &&
      other.plateauLeft == plateauLeft &&
      other.plateauRight == plateauRight &&
      other.sunRadius == sunRadius;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(bands),
    sun,
    mountain,
    ink,
    dots,
    horizon,
    plateauLeft,
    plateauRight,
    sunRadius,
  );

  static bool _listEquals(List<SceneBand> a, List<SceneBand> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
