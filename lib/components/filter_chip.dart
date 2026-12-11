import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'pressable.dart';

/// Figma `Filter Chip` — 목록 필터. Selected는 먹색.
///
/// 보이는 칩은 높이 32, 탭 영역은 44 × 44 이상이에요.
class FilterChip extends StatelessWidget {
  const FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      selected: selected,
      builder: (context, pressed) => ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: JippickSize.touchTargetMin,
          minHeight: JippickSize.touchTargetMin,
        ),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: AnimatedContainer(
            duration: JippickMotion.motionDurationFast,
            constraints: const BoxConstraints(minHeight: JippickSize.space32),
            padding: const EdgeInsets.symmetric(
              horizontal: JippickSize.space12,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? (pressed ? colors.bgInversePressed : colors.bgInverse)
                  : (pressed ? colors.bgSubtle : colors.bgSurface),
              borderRadius: BorderRadius.circular(JippickSize.radiusFull),
              border: selected
                  ? null
                  : Border.all(
                      color: colors.borderDefault,
                      width: JippickSize.borderWidth1,
                    ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: JippickText.labelS.copyWith(
                    color: selected ? colors.textInverse : colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
