import 'dart:ui';

import 'scene_style.dart';

/// Versions of the Epoch artwork and its alternate covers, from
/// https://blog.iso50.com/34853/epoch-artwork-lineage/. Colors and
/// proportions were sampled from the published images.
abstract final class EpochStyles {
  static const _red = Color(0xFFAD4232);
  static const _cream = Color(0xFFE0E3D2);
  static const _night = Color(0xFF211E27);
  static const _blue = Color(0xFF0091BE);

  /// Proportions shared by the alternate countdown covers, whose mountain
  /// sits a little higher than on the final cover.
  static const _coverHorizon = 0.557;
  static const _coverPlateauLeft = 0.335;
  static const _coverPlateauRight = 0.665;
  static const _coverSunRadius = 0.072;

  /// The final album cover.
  static const epoch = SceneStyle(
    bands: [SceneBand(0, _red)],
    sun: _cream,
    mountain: Color(0xFF212028),
    ink: _cream,
    dots: _cream,
  );

  static const horizon = SceneStyle(
    bands: [
      SceneBand(0, _night),
      SceneBand(0.479, Color(0xFFBA2C24)),
      SceneBand(0.515, _cream),
    ],
    sun: _blue,
    mountain: Color(0xFF787878),
    ink: _cream,
    dots: _cream,
  );

  static const receiver = SceneStyle(
    bands: [
      SceneBand(0, _cream),
      SceneBand(0.499, Color(0xFFB83F25)),
      SceneBand(0.711, _night),
    ],
    sun: _blue,
    mountain: _cream,
    ink: _night,
    dots: _blue,
    horizon: _coverHorizon,
    plateauLeft: _coverPlateauLeft,
    plateauRight: _coverPlateauRight,
    sunRadius: _coverSunRadius,
  );

  static const division = SceneStyle(
    bands: [
      SceneBand(0, Color(0xFFB83F25)),
      SceneBand(0.351, Color(0xFF0069A5)),
    ],
    sun: _cream,
    mountain: _cream,
    ink: Color(0xFF0069A5),
    dots: _cream,
    horizon: _coverHorizon,
    plateauLeft: _coverPlateauLeft,
    plateauRight: _coverPlateauRight,
    sunRadius: _coverSunRadius,
  );

  static const local = SceneStyle(
    bands: [
      SceneBand(0, Color(0xFF016EAD)),
      SceneBand(_coverHorizon, Color(0xFFB93F24)),
      SceneBand(0.644, Color(0xFFBD6714)),
      SceneBand(0.786, Color(0xFFB98D25)),
    ],
    sun: _cream,
    mountain: _cream,
    ink: Color(0xFF016EAD),
    dots: _cream,
    horizon: _coverHorizon,
    plateauLeft: _coverPlateauLeft,
    plateauRight: _coverPlateauRight,
    sunRadius: _coverSunRadius,
  );

  /// The Burning Man sunrise set cover.
  static const sunrise = SceneStyle(
    bands: [
      SceneBand(0, Color(0xFF221C28)),
      SceneBand(_coverHorizon, Color(0xFFBA3E26)),
      SceneBand(0.647, Color(0xFFBF6616)),
      SceneBand(0.780, Color(0xFFB98C25)),
    ],
    sun: _blue,
    mountain: _cream,
    ink: Color(0xFF221C28),
    dots: _cream,
    horizon: _coverHorizon,
    plateauLeft: _coverPlateauLeft,
    plateauRight: _coverPlateauRight,
    sunRadius: _coverSunRadius,
  );

  /// The color-exploration concept that led to the countdown covers.
  static const concept = SceneStyle(
    bands: [
      SceneBand(0, Color(0xFF787878)),
      SceneBand(0.409, Color(0xFF3F98F6)),
      SceneBand(0.563, Color(0xFFA43D30)),
    ],
    sun: _cream,
    mountain: Color(0xFF211F27),
    ink: _cream,
    dots: _cream,
    horizon: 0.563,
    plateauLeft: 0.299,
    plateauRight: 0.701,
    sunRadius: 0.0735,
  );

  static const all = [
    epoch,
    horizon,
    receiver,
    division,
    local,
    sunrise,
    concept,
  ];
}
