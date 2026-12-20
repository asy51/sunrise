import 'package:flutter/widgets.dart';

/// The small grid of dots from the corner of the Epoch countdown covers:
/// two rows of seven, with a few left out.
class DotMark extends StatelessWidget {
  const DotMark({super.key, required this.color, this.pitch = 6});

  final Color color;

  /// Distance between neighbouring dot centres.
  final double pitch;

  static const _pattern = [
    [1, 1, 1, 1, 0, 1, 0],
    [1, 1, 0, 1, 1, 1, 1],
  ];

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(pitch * _pattern[0].length, pitch * _pattern.length),
      painter: _DotMarkPainter(color: color, pitch: pitch),
    );
  }
}

class _DotMarkPainter extends CustomPainter {
  const _DotMarkPainter({required this.color, required this.pitch});

  final Color color;
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final radius = pitch * 0.22;
    for (var row = 0; row < DotMark._pattern.length; row++) {
      for (var col = 0; col < DotMark._pattern[row].length; col++) {
        if (DotMark._pattern[row][col] == 0) continue;
        canvas.drawCircle(
          Offset((col + 0.5) * pitch, (row + 0.5) * pitch),
          radius,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DotMarkPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.pitch != pitch;
}
