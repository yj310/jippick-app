import 'package:flutter/rendering.dart';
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

/// Figma의 `Tap area` 레이어. 보이는 크기는 그대로 두고 탭 영역만 위아래로 넓혀요.
///
/// Button의 Medium처럼 보이는 높이는 40인데 탭 영역은 44여야 할 때 써요.
/// 넓어진 만큼은 자리를 차지하지 않아서 주변 간격이 Figma와 같아요.
class TapArea extends SingleChildRenderObjectWidget {
  const TapArea({super.key, required this.minExtent, required super.child});

  /// 탭 영역의 최소 높이.
  final double minExtent;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTapArea(minExtent);

  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) {
    (renderObject as _RenderTapArea).minExtent = minExtent;
  }
}

class _RenderTapArea extends RenderProxyBox {
  _RenderTapArea(this.minExtent);

  double minExtent;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final extra = ((minExtent - size.height) / 2).clamp(0.0, double.infinity);
    if (position.dx < 0 || position.dx >= size.width) return false;
    if (position.dy < -extra || position.dy >= size.height + extra) return false;
    // 넓어진 곳을 눌러도 안쪽 위젯이 받도록 위치를 안으로 당겨요.
    final inside = Offset(position.dx, position.dy.clamp(0.0, size.height - 0.001));
    if (child?.hitTest(result, position: inside) ?? false) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}
