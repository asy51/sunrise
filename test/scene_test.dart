import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunrise/app.dart';
import 'package:sunrise/scene/color_temperature.dart';
import 'package:sunrise/scene/epoch_styles.dart';
import 'package:sunrise/scene/landscape.dart';
import 'package:sunrise/scene/scene_style.dart';
import 'package:sunrise/scene/scene_geometry.dart';
import 'package:sunrise/timer/sun_timer_controller.dart';
import 'package:sunrise/timer/sun_timer_screen.dart';

void main() {
  group('SceneGeometry', () {
    final square = SceneGeometry(const Size(1200, 1200), EpochStyles.epoch);

    test('matches the source artwork at 1200×1200', () {
      expect(square.stage, const Rect.fromLTWH(0, 0, 1200, 1200));
      expect(square.horizonY, 703);
      expect(square.sunRadius, 91);
    });

    test('elevation 0 hides the sun exactly behind the plateau', () {
      final c = square.sunCenter(0);
      expect(c.dy - square.sunRadius, square.horizonY);
    });

    test('portrait screens keep the art square and on the bottom edge', () {
      final tall = SceneGeometry(const Size(400, 900), EpochStyles.epoch);
      expect(tall.stage, const Rect.fromLTWH(0, 500, 400, 400));
      expect(tall.horizonY, closeTo(500 + 400 * 703 / 1200, 1e-9));
      expect(
        tall.mountainPath().getBounds(),
        rectMoreOrLessEquals(tall.mountainFace, epsilon: 1e-3),
      );
    });

    test('landscape screens centre the square horizontally', () {
      final wide = SceneGeometry(const Size(900, 400), EpochStyles.epoch);
      expect(wide.stage, const Rect.fromLTWH(250, 0, 400, 400));
      expect(wide.sunCenter(0.5).dx, 450);
    });

    test('bands tile the canvas top to bottom across its full width', () {
      final tall = SceneGeometry(const Size(400, 900), EpochStyles.local);
      final rects = tall.bandRects().map((b) => b.$1).toList();
      expect(rects.first.top, 0);
      expect(rects.last.bottom, 900);
      for (var i = 1; i < rects.length; i++) {
        expect(rects[i].top, rects[i - 1].bottom);
      }
      expect(rects.every((r) => r.width == 400), isTrue);
    });
  });

  group('EpochStyles', () {
    test('every style is well formed', () {
      for (final style in EpochStyles.all) {
        expect(style.bands.first.top, 0);
        for (var i = 1; i < style.bands.length; i++) {
          expect(style.bands[i].top, greaterThan(style.bands[i - 1].top));
        }
        expect(style.plateauLeft, lessThan(style.plateauRight));
        // The plateau must be wide enough to hide the sun behind it.
        expect(
          style.plateauRight - style.plateauLeft,
          greaterThan(style.sunRadius * 2),
        );
      }
    });

    test('lerp blends matching bands and ends on each style', () {
      const a = EpochStyles.horizon, b = EpochStyles.receiver;
      expect(SceneStyle.lerp(a, b, 0), a);
      expect(SceneStyle.lerp(a, b, 1), b);
      final mid = SceneStyle.lerp(a, b, 0.5);
      expect(mid.bands[1].top, closeTo((0.479 + 0.499) / 2, 1e-9));
    });
  });

  test('colorFromKelvin gives warm dawn and near-white daylight', () {
    final dawn = colorFromKelvin(1750);
    final day = colorFromKelvin(6500);
    expect(dawn.r, 1.0);
    expect(dawn.b, lessThan(0.2));
    expect(day.b, greaterThan(0.9));
  });

  group('SunTimerScreen', () {
    late DateTime now;
    late SunTimerController timer;

    Future<void> pumpScreen(WidgetTester tester) async {
      now = DateTime(2026);
      timer = SunTimerController(clock: () => now);
      addTearDown(timer.dispose);
      await tester.pumpWidget(
        MaterialApp(home: SunTimerScreen(controller: timer)),
      );
    }

    Finder screen() => find.byType(SunTimerScreen);

    testWidgets('tapping starts the countdown shown on screen', (tester) async {
      await pumpScreen(tester);
      expect(find.byType(Text), findsOneWidget);
      expect(find.text('1:00'), findsOneWidget);

      await tester.tap(screen());
      now = now.add(const Duration(seconds: 3));
      await tester.pump();
      expect(timer.isRunning, isTrue);
      expect(find.text('0:57'), findsOneWidget);
    });

    testWidgets('dragging sets the time to the second', (tester) async {
      await pumpScreen(tester);
      await tester.drag(screen(), const Offset(0, 1000));
      expect(timer.remaining, Duration.zero);

      await tester.drag(screen(), const Offset(0, -37));
      expect(timer.remaining, greaterThan(Duration.zero));
      expect(timer.remaining.inMicroseconds % 1000000, 0);
    });

    testWidgets('dragging is ignored while running, works once paused', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(screen());
      await tester.pump();
      final before = timer.remaining;

      await tester.drag(screen(), const Offset(0, -100));
      expect(timer.isRunning, isTrue);
      expect(timer.remaining, before);

      await tester.tap(screen());
      await tester.pump();
      await tester.drag(screen(), const Offset(0, -100));
      expect(timer.status, SunTimerStatus.idle);
      expect(timer.remaining, greaterThan(before));
    });

    testWidgets('0:00 blinks half a second off, half a second on', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(screen());
      now = now.add(const Duration(hours: 1));
      await tester.pump();
      await tester.pump();
      expect(timer.status, SunTimerStatus.finished);

      bool shown() => tester
          .widget<Visibility>(
            find.ancestor(
              of: find.text('0:00'),
              matching: find.byType(Visibility),
            ),
          )
          .visible;

      await tester.pump(const Duration(milliseconds: 250));
      expect(shown(), isFalse);
      await tester.pump(const Duration(milliseconds: 500));
      expect(shown(), isTrue);
      await tester.pump(const Duration(milliseconds: 500));
      expect(shown(), isFalse);

      await tester.tap(screen());
      await tester.pump();
      expect(find.text('0:00'), findsNothing);
    });

    bool blinking(WidgetTester tester, String text) => find
        .ancestor(of: find.text(text), matching: find.byType(Visibility))
        .evaluate()
        .isNotEmpty;

    Future<void> pause(WidgetTester tester) async {
      await tester.tap(screen());
      now = now.add(const Duration(seconds: 30));
      await tester.pump();
      await tester.tap(screen());
      await tester.pump();
      expect(timer.status, SunTimerStatus.paused);
    }

    testWidgets('the time blinks while paused, not while running', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(screen());
      await tester.pump();
      expect(blinking(tester, '1:00'), isFalse);

      await tester.tap(screen());
      await tester.pump();
      expect(blinking(tester, '1:00'), isTrue);
    });

    testWidgets('typing a time while stopped sets the longest time', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(find.text('1:00'));
      await tester.pump();
      expect(find.byType(EditableText), findsOneWidget);
      // The current longest time shows faintly until a digit is typed.
      expect(find.text('5:00'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), '2000');
      await tester.pump();
      expect(find.text('20:00'), findsWidgets);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(find.byType(EditableText), findsNothing);
      expect(timer.maxDuration, const Duration(minutes: 20));
      expect(timer.remaining, const Duration(minutes: 20));
      expect(timer.elevation, 1);
      expect(timer.status, SunTimerStatus.idle);
    });

    testWidgets('tapping away cancels the entry without starting', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(find.text('1:00'));
      await tester.pump();
      await tester.enterText(find.byType(EditableText), '2000');

      await tester.tapAt(const Offset(20, 20));
      await tester.pump();
      expect(find.byType(EditableText), findsNothing);
      expect(timer.maxDuration, const Duration(minutes: 5));
      expect(timer.status, SunTimerStatus.idle);
    });

    testWidgets('tapping the time while paused resumes', (tester) async {
      await pumpScreen(tester);
      await pause(tester);
      await tester.tap(find.text('0:30'));
      await tester.pump();
      expect(timer.status, SunTimerStatus.running);
      expect(find.byType(EditableText), findsNothing);
    });

    testWidgets('tapping the time while running pauses', (tester) async {
      await pumpScreen(tester);
      await tester.tap(screen());
      await tester.pump();
      await tester.tap(find.text('1:00'));
      await tester.pump();
      expect(timer.status, SunTimerStatus.paused);
      expect(find.byType(EditableText), findsNothing);
    });
  });

  group('StylePicker', () {
    Color skyAt(WidgetTester tester) => tester
        .widget<Landscape>(
          find.descendant(
            of: find.byType(SunTimerScreen),
            matching: find.byType(Landscape),
          ),
        )
        .style
        .sky;

    testWidgets('the dots open previews and a preview changes the artwork', (
      tester,
    ) async {
      await tester.pumpWidget(const SunriseApp());
      expect(find.byType(Landscape), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Choose artwork'));
      await tester.pump();
      expect(find.byType(Landscape), findsNWidgets(1 + EpochStyles.all.length));

      await tester.tap(find.bySemanticsLabel('Artwork 3'));
      await tester.pump();
      expect(find.byType(Landscape), findsOneWidget);
      expect(skyAt(tester), EpochStyles.receiver.sky);
    });

    testWidgets('opening and dismissing the picker never starts the timer', (
      tester,
    ) async {
      await tester.pumpWidget(const SunriseApp());
      await tester.tap(find.bySemanticsLabel('Choose artwork'));
      await tester.pump();
      await tester.tapAt(const Offset(400, 300));
      await tester.pump();
      expect(find.byType(Landscape), findsOneWidget);
      expect(find.text('1:00'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      expect(find.text('1:00'), findsOneWidget);
    });
  });
}
