import 'package:flutter/widgets.dart';

import 'dot_mark.dart';
import 'landscape.dart';
import 'scene_style.dart';

/// A dot-mark button in the top-left corner that opens a column of small
/// previews, one per style. Tapping a preview selects it; tapping anywhere
/// else closes the column.
///
/// Fills its parent, so place it above the scene in a [Stack]. While closed,
/// only the button takes touches, and everything else passes through to the
/// widgets beneath.
class StylePicker extends StatefulWidget {
  const StylePicker({
    super.key,
    required this.styles,
    required this.selected,
    required this.onSelected,
  });

  final List<SceneStyle> styles;
  final SceneStyle selected;
  final ValueChanged<SceneStyle> onSelected;

  @override
  State<StylePicker> createState() => _StylePickerState();
}

class _StylePickerState extends State<StylePicker> {
  static const double _touchTarget = 48;
  static const double _previewSize = 44;
  static const double _gap = 8;

  /// Shows the sun at about the height it has on the covers.
  static const double _previewElevation = 0.68;

  bool _open = false;

  void _setOpen(bool open) => setState(() => _open = open);

  void _select(SceneStyle style) {
    widget.onSelected(style);
    _setOpen(false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (_open)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _setOpen(false),
            ),
          ),
        Positioned(
          left: 8,
          top: 0,
          bottom: 0,
          child: SafeArea(
            right: false,
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Semantics(
                  button: true,
                  label: _open ? 'Close artwork picker' : 'Choose artwork',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _setOpen(!_open),
                    child: SizedBox(
                      width: _touchTarget * 1.25,
                      height: _touchTarget,
                      child: Center(
                        child: DotMark(color: widget.selected.dots),
                      ),
                    ),
                  ),
                ),
                if (_open)
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: _gap),
                      child: Column(
                        children: [
                          for (final (i, style) in widget.styles.indexed)
                            Padding(
                              padding: const EdgeInsets.only(bottom: _gap),
                              child: _Preview(
                                style: style,
                                index: i,
                                selected: style == widget.selected,
                                outline: widget.selected.dots,
                                onTap: () => _select(style),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.style,
    required this.index,
    required this.selected,
    required this.outline,
    required this.onTap,
  });

  final SceneStyle style;
  final int index;
  final bool selected;
  final Color outline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const size = _StylePickerState._previewSize;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Artwork ${index + 1}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? outline : const Color(0x00000000),
              width: 1.5,
            ),
          ),
          child: Landscape(
            sunElevation: _StylePickerState._previewElevation,
            style: style,
          ),
        ),
      ),
    );
  }
}
