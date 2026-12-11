import 'package:flutter/widgets.dart';

/// 누를 수 있는 영역. 눌린 동안 `pressed`가 참이에요.
///
/// Figma 컴포넌트의 State=Pressed를 그리는 데 쓰는 바탕 위젯이고,
/// Figma 컴포넌트에 대응하는 위젯은 아니에요.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.semanticLabel,
    this.selected,
    this.excludeSemantics = false,
  });

  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool pressed) builder;

  /// 화면 낭독이 읽는 이름. 없으면 안쪽 글자를 읽어요.
  final String? semanticLabel;
  final bool? selected;
  final bool excludeSemantics;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      selected: widget.selected,
      excludeSemantics: widget.excludeSemantics,
      onTap: widget.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        child: widget.builder(context, _pressed && enabled),
      ),
    );
  }
}
