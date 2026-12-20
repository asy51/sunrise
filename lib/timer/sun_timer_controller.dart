import 'package:flutter/foundation.dart';

enum SunTimerStatus { idle, running, paused, finished }

/// Countdown state for the sun timer, independent of any widget.
///
/// Time remaining is computed from the clock rather than counted in ticks,
/// so the countdown stays accurate if frames are dropped or the app is
/// backgrounded. Call [tick] whenever the display should catch up.
class SunTimerController extends ChangeNotifier {
  SunTimerController({
    Duration maxDuration = const Duration(minutes: 5),
    this.step = const Duration(seconds: 1),
    Duration initialDuration = const Duration(minutes: 1),
    DateTime Function()? clock,
  }) : _maxDuration = maxDuration,
       _clock = clock ?? DateTime.now,
       _duration = initialDuration,
       _remaining = initialDuration;

  /// The duration set when the sun is at the top of its path. Changed by
  /// [setMaxDuration].
  Duration get maxDuration => _maxDuration;
  Duration _maxDuration;

  /// Durations chosen by dragging snap to multiples of this.
  final Duration step;

  final DateTime Function() _clock;

  Duration _duration;
  Duration _remaining;
  DateTime? _endsAt;
  SunTimerStatus _status = SunTimerStatus.idle;

  /// The length the timer was last set to.
  Duration get duration => _duration;
  Duration get remaining => _remaining;
  SunTimerStatus get status => _status;
  bool get isRunning => _status == SunTimerStatus.running;

  /// The sun's height for the time remaining: 1 at [maxDuration], 0 at zero.
  double get elevation =>
      (_remaining.inMicroseconds / _maxDuration.inMicroseconds).clamp(0.0, 1.0);

  /// Sets the duration from a sun height, snapped to [step]. Stops the timer.
  void setElevation(double elevation) {
    final raw = _maxDuration * elevation.clamp(0.0, 1.0);
    final steps = (raw.inMicroseconds / step.inMicroseconds).round();
    final snapped = step * steps;
    if (snapped == _duration && _status == SunTimerStatus.idle) return;
    _duration = snapped;
    _remaining = snapped;
    _endsAt = null;
    _status = SunTimerStatus.idle;
    notifyListeners();
  }

  /// Sets the time a full-height sun stands for, rounded to the nearest
  /// second, and raises the sun to the top so the timer is set to it.
  ///
  /// Only while stopped ([SunTimerStatus.idle]): a running or paused timer
  /// keeps its scale. Does nothing if the rounded time is zero.
  void setMaxDuration(Duration max) {
    if (_status != SunTimerStatus.idle) return;
    final rounded = Duration(seconds: (max.inMilliseconds / 1000).round());
    if (rounded <= Duration.zero) return;
    _maxDuration = rounded;
    _duration = rounded;
    _remaining = rounded;
    notifyListeners();
  }

  void start() {
    if (isRunning || _remaining == Duration.zero) return;
    _endsAt = _clock().add(_remaining);
    _status = SunTimerStatus.running;
    notifyListeners();
  }

  void pause() {
    if (!isRunning) return;
    _remaining = _timeLeft();
    _endsAt = null;
    _status = SunTimerStatus.paused;
    notifyListeners();
  }

  /// Restores the last set duration without starting.
  void reset() {
    _remaining = _duration;
    _endsAt = null;
    _status = SunTimerStatus.idle;
    notifyListeners();
  }

  /// Starts, pauses, or after finishing resets, depending on the status.
  void toggle() {
    switch (_status) {
      case SunTimerStatus.running:
        pause();
      case SunTimerStatus.finished:
        reset();
      case SunTimerStatus.idle:
      case SunTimerStatus.paused:
        start();
    }
  }

  /// Updates [remaining] from the clock and finishes when it reaches zero.
  void tick() {
    if (!isRunning) return;
    _remaining = _timeLeft();
    if (_remaining == Duration.zero) {
      _endsAt = null;
      _status = SunTimerStatus.finished;
    }
    notifyListeners();
  }

  Duration _timeLeft() {
    final left = _endsAt!.difference(_clock());
    return left.isNegative ? Duration.zero : left;
  }
}
