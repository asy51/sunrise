import 'dart:math' as math;
import 'dart:ui';

/// Converts a color temperature in kelvin to an approximate RGB color, using
/// Tanner Helland's curve fit. Input is clamped to 1000–40000 K.
///
/// Intended for the sunrise alarm, to warm the screen from dawn to daylight.
Color colorFromKelvin(double kelvin) {
  final t = kelvin.clamp(1000.0, 40000.0) / 100;

  final double red = t <= 66
      ? 255
      : 329.698727446 * math.pow(t - 60, -0.1332047592);

  final double green = t <= 66
      ? 99.4708025861 * math.log(t) - 161.1195681661
      : 288.1221695283 * math.pow(t - 60, -0.0755148492);

  final double blue;
  if (t >= 66) {
    blue = 255;
  } else if (t <= 19) {
    blue = 0;
  } else {
    blue = 138.5177312231 * math.log(t - 10) - 305.0447927307;
  }

  int channel(double v) => v.clamp(0, 255).round();
  return Color.fromARGB(255, channel(red), channel(green), channel(blue));
}

/// The color of light partway through a sunrise: [progress] 0 is dawn
/// ([dawnKelvin]) and 1 is full daylight ([daylightKelvin]).
Color sunriseColor(
  double progress, {
  double dawnKelvin = 1750,
  double daylightKelvin = 6000,
}) {
  final p = progress.clamp(0.0, 1.0);
  return colorFromKelvin(dawnKelvin + p * (daylightKelvin - dawnKelvin));
}
