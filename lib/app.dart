import 'package:material_ui/material_ui.dart';

import 'scene/epoch_styles.dart';
import 'scene/scene_style.dart';
import 'scene/style_picker.dart';
import 'timer/sun_timer_screen.dart';

class SunriseApp extends StatefulWidget {
  const SunriseApp({super.key});

  @override
  State<SunriseApp> createState() => _SunriseAppState();
}

class _SunriseAppState extends State<SunriseApp> {
  SceneStyle _style = EpochStyles.epoch;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sunrise',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            SunTimerScreen(style: _style),
            StylePicker(
              styles: EpochStyles.all,
              selected: _style,
              onSelected: (style) => setState(() => _style = style),
            ),
          ],
        ),
      ),
    );
  }
}
