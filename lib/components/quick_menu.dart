import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'pressable.dart';

/// Figma `Quick Menu` — 홈 바로가기 묶음. 항목은 4개 고정이에요.
class QuickMenu extends StatelessWidget {
  const QuickMenu({super.key, required this.items}) : assert(items.length == 4);

  final List<QuickMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final item in items) Expanded(child: item)],
    );
  }
}

/// Figma `Quick Menu Item` — 입체 일러스트 + 라벨. Quick Menu 안에서만 써요.
class QuickMenuItem extends StatelessWidget {
  const QuickMenuItem({
    super.key,
    required this.illust,
    required this.label,
    required this.onTap,
  });

  final ImageProvider illust;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      builder: (context, pressed) => AnimatedOpacity(
        duration: JippickMotion.motionDurationFast,
        opacity: pressed ? JippickSize.opacityDisabled / 100 : 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(JippickSize.radiusMd),
              child: Image(
                image: illust,
                width: JippickSize.space48,
                height: JippickSize.space48,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: JippickSize.space6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: JippickText.labelS.copyWith(color: colors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
