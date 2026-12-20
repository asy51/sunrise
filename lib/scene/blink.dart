import 'package:flutter/widgets.dart';

/// Shows [child] and hides it again, repeating: hidden for the first half of
/// each [period] and shown for the second half.
class Blink extends StatefulWidget {
  const Blink({
    super.key,
    required this.child,
    this.period = const Duration(seconds: 1),
  });

  final Widget child;
  final Duration period;

  @override
  State<Blink> createState() => _BlinkState();
}

class _BlinkState extends State<Blink> with SingleTickerProviderStateMixin {
  late final AnimationController _cycle = AnimationController(
    vsync: this,
    duration: widget.period,
  )..repeat();

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _cycle,
      builder: (context, child) =>
          Visibility.maintain(visible: _cycle.value >= 0.5, child: child!),
      child: widget.child,
    );
  }
}
