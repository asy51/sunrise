import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../scene/blink.dart';
import '../scene/epoch_styles.dart';
import '../scene/landscape.dart';
import '../scene/scene_geometry.dart';
import '../scene/scene_style.dart';
import 'clock_text.dart';
import 'sun_timer_controller.dart';

/// The timer. Drag up or down to raise or lower the sun and set the time;
/// tap to start or pause; long-press to reset. While running, the sun sinks
/// behind the mountain and dragging is ignored: pause first, then drag to set
/// a new time.
///
/// The time left is shown on the mountain. It blinks while paused and when
/// time is up. While stopped, tapping the time lets you type the time a
/// full-height sun stands for; the sun then rises to the top, set to it.
class SunTimerScreen extends StatefulWidget {
  const SunTimerScreen({
    super.key,
    this.controller,
    this.style = EpochStyles.epoch,
  });

  /// Supply one to control or observe the timer from outside; otherwise the
  /// screen creates its own.
  final SunTimerController? controller;
  final SceneStyle style;

  @override
  State<SunTimerScreen> createState() => _SunTimerScreenState();
}

class _SunTimerScreenState extends State<SunTimerScreen>
    with SingleTickerProviderStateMixin {
  late final SunTimerController _controller =
      widget.controller ?? SunTimerController();
  late final Ticker _ticker = createTicker((_) => _controller.tick());

  /// The unsnapped elevation during a drag. The sun follows it so it tracks
  /// the finger exactly, while the controller holds the snapped duration.
  double? _dragElevation;

  /// Whether the time is being typed in.
  bool _entering = false;
  final _entry = TextEditingController();
  final _entryFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncTicker);
    _syncTicker();
    _entryFocus.addListener(() {
      // Closing the keyboard or tapping away abandons the entry.
      if (!_entryFocus.hasFocus) _endEntry();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_syncTicker);
    _ticker.dispose();
    _entry.dispose();
    _entryFocus.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _syncTicker() {
    if (_controller.isRunning && !_ticker.isActive) {
      _ticker.start();
    } else if (!_controller.isRunning && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _startEntry() {
    _entry.clear();
    setState(() => _entering = true);
  }

  void _submitEntry(String text) {
    final max = ClockDigits.parse(ClockDigitsFormatter.digitsOf(text));
    if (max != null) _controller.setMaxDuration(max);
    _endEntry();
  }

  void _endEntry() {
    if (!_entering) return;
    _entryFocus.unfocus();
    setState(() => _entering = false);
  }

  void _onTap() {
    // A tap away from the entry only dismisses it.
    if (_entering) return _endEntry();
    _controller.toggle();
  }

  void _onLongPress() {
    _endEntry();
    _controller.reset();
  }

  void _onDragStart(DragStartDetails _) {
    _endEntry();
    _dragElevation = _controller.elevation;
  }

  void _onDragUpdate(DragUpdateDetails details, SceneGeometry geometry) {
    final next = (_dragElevation! - details.delta.dy / geometry.sunTravel)
        .clamp(0.0, 1.0);
    // setState as well, since the controller only notifies when the snapped
    // duration changes and the sun should move on every pixel.
    setState(() => _dragElevation = next);
    _controller.setElevation(next);
  }

  void _onDragEnd() {
    setState(() => _dragElevation = null);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: widget.style.sky.computeLuminance() > 0.5
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final geometry = SceneGeometry(constraints.biggest, widget.style);
          return ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final canDrag = !_controller.isRunning;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _onTap,
                onLongPress: _onLongPress,
                onVerticalDragStart: canDrag ? _onDragStart : null,
                onVerticalDragUpdate: canDrag
                    ? (d) => _onDragUpdate(d, geometry)
                    : null,
                onVerticalDragEnd: canDrag ? (_) => _onDragEnd() : null,
                onVerticalDragCancel: canDrag ? _onDragEnd : null,
                child: Semantics(
                  label: _semanticLabel(),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Landscape(
                        sunElevation: _dragElevation ?? _controller.elevation,
                        style: widget.style,
                      ),
                      Positioned.fromRect(
                        rect: geometry.mountainFace,
                        child: Center(child: _readout()),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _readout() {
    final style = _timeStyle(widget.style.ink);
    if (_entering) {
      return _TimeEntry(
        controller: _entry,
        focusNode: _entryFocus,
        style: style,
        placeholder: formatClock(_controller.maxDuration),
        onSubmitted: _submitEntry,
      );
    }

    final status = _controller.status;
    Widget time = Text(formatClock(_controller.remaining), style: style);
    if (status == SunTimerStatus.paused || status == SunTimerStatus.finished) {
      time = Blink(child: time);
    }
    // Only a stopped timer takes a typed time; otherwise a tap on the time
    // falls through to the screen, which starts, pauses or resumes.
    if (status != SunTimerStatus.idle) return ExcludeSemantics(child: time);

    return Semantics(
      button: true,
      label: 'Type the longest time',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _startEntry,
        child: Padding(padding: const EdgeInsets.all(16), child: time),
      ),
    );
  }

  static TextStyle _timeStyle(Color color) => TextStyle(
    color: color,
    fontSize: 56,
    fontWeight: FontWeight.w200,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  String _semanticLabel() {
    final time = formatClock(_controller.remaining);
    return switch (_controller.status) {
      SunTimerStatus.idle =>
        'Timer set to $time. Drag to change, tap to start, or tap the time '
            'to type the longest time.',
      SunTimerStatus.running => '$time remaining. Tap to pause.',
      SunTimerStatus.paused => 'Paused, $time remaining. Tap to resume.',
      SunTimerStatus.finished => "Time's up. Tap to repeat.",
    };
  }
}

/// The time field shown while typing a new remaining time. Until a digit is
/// typed, the current time shows faintly in its place.
class _TimeEntry extends StatelessWidget {
  const _TimeEntry({
    required this.controller,
    required this.focusNode,
    required this.style,
    required this.placeholder,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final TextStyle style;
  final String placeholder;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Longest time',
      textField: true,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => Visibility.maintain(
              visible: value.text.isEmpty,
              child: Text(
                placeholder,
                style: style.copyWith(
                  color: style.color!.withValues(alpha: 0.3),
                ),
              ),
            ),
          ),
          EditableText(
            controller: controller,
            focusNode: focusNode,
            autofocus: true,
            style: style,
            textAlign: TextAlign.center,
            cursorColor: style.color!,
            backgroundCursorColor: const Color(0x00000000),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [ClockDigitsFormatter()],
            onSubmitted: onSubmitted,
          ),
        ],
      ),
    );
  }
}
