import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'line_icon.dart';
import 'pressable.dart';

/// Figma `Icon Button` — 아이콘만 있는 버튼. 히트 영역 44 × 44, 아이콘 24.
class IconButton extends StatelessWidget {
  const IconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final JippickIcons icon;

  /// 화면 낭독이 읽는 이름 ("뒤로", "공유", "더보기").
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, pressed) => AnimatedContainer(
        duration: JippickMotion.motionDurationFast,
        width: JippickSize.touchTargetMin,
        height: JippickSize.touchTargetMin,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pressed ? colors.bgSubtle : null,
          borderRadius: BorderRadius.circular(JippickSize.radiusFull),
        ),
        child: LineIcon(
          icon,
          size: JippickSize.iconSize24,
          color: colors.iconPrimary,
        ),
      ),
    );
  }
}
