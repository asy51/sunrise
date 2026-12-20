import 'package:flutter_test/flutter_test.dart';
import 'package:sunrise/timer/sun_timer_controller.dart';

void main() {
  late DateTime now;
  late SunTimerController timer;

  setUp(() {
    now = DateTime(2026);
    timer = SunTimerController(
      maxDuration: const Duration(minutes: 60),
      initialDuration: const Duration(minutes: 10),
      clock: () => now,
    );
  });

  test('elevation is the fraction of the maximum duration', () {
    expect(timer.elevation, closeTo(10 / 60, 1e-9));
  });

  test('setElevation snaps to whole seconds', () {
    // 0.5 of 60 min is 30:00; the extra is 12.4 s.
    timer.setElevation(0.5 + 12.4 / 3600);
    expect(timer.duration, const Duration(minutes: 30, seconds: 12));
    expect(timer.remaining, const Duration(minutes: 30, seconds: 12));
  });

  test('setElevation while paused stops and sets a new time', () {
    timer.start();
    now = now.add(const Duration(minutes: 1));
    timer.pause();
    timer.setElevation(0.25);
    expect(timer.status, SunTimerStatus.idle);
    expect(timer.remaining, const Duration(minutes: 15));
  });

  test('counts down from the clock and finishes at zero', () {
    timer.start();
    now = now.add(const Duration(minutes: 4));
    timer.tick();
    expect(timer.remaining, const Duration(minutes: 6));
    expect(timer.status, SunTimerStatus.running);

    now = now.add(const Duration(minutes: 7));
    timer.tick();
    expect(timer.remaining, Duration.zero);
    expect(timer.status, SunTimerStatus.finished);
    expect(timer.elevation, 0);
  });

  test('pause holds the remaining time', () {
    timer.start();
    now = now.add(const Duration(minutes: 3));
    timer.pause();
    now = now.add(const Duration(minutes: 30));
    timer.tick();
    expect(timer.remaining, const Duration(minutes: 7));

    timer.start();
    now = now.add(const Duration(minutes: 2));
    timer.tick();
    expect(timer.remaining, const Duration(minutes: 5));
  });

  test('toggle after finishing restores the last duration', () {
    timer.start();
    now = now.add(const Duration(hours: 1));
    timer.tick();
    timer.toggle();
    expect(timer.status, SunTimerStatus.idle);
    expect(timer.remaining, const Duration(minutes: 10));
  });

  test('a zero duration does not start', () {
    timer.setElevation(0);
    timer.start();
    expect(timer.status, SunTimerStatus.idle);
  });

  test('setMaxDuration rounds to a second and raises the sun to the top', () {
    timer.setMaxDuration(const Duration(minutes: 20, milliseconds: 600));
    expect(timer.maxDuration, const Duration(minutes: 20, seconds: 1));
    expect(timer.remaining, timer.maxDuration);
    expect(timer.duration, timer.maxDuration);
    expect(timer.elevation, 1);

    // Dragging now works on the new scale.
    timer.setElevation(0.5);
    expect(timer.remaining, const Duration(minutes: 10, seconds: 1));
  });

  test('setMaxDuration only applies while stopped', () {
    timer.start();
    timer.setMaxDuration(const Duration(minutes: 5));
    expect(timer.maxDuration, const Duration(minutes: 60));

    timer.pause();
    timer.setMaxDuration(const Duration(minutes: 5));
    expect(timer.maxDuration, const Duration(minutes: 60));
    expect(timer.remaining, const Duration(minutes: 10));
  });

  test('setMaxDuration ignores times that round to zero', () {
    timer.setMaxDuration(const Duration(milliseconds: 400));
    expect(timer.maxDuration, const Duration(minutes: 60));
  });
}
