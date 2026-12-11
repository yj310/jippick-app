import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'line_icon.dart';

/// Figma `Section Header` — 목록 위의 위치 + 제목 + 개수.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.location,
    required this.title,
    required this.count,
  });

  final String location;
  final String title;
  final String count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            LineIcon(
              JippickIcons.pin,
              size: JippickSize.iconSize16,
              color: colors.iconSecondary,
            ),
            const SizedBox(width: JippickSize.space4),
            Expanded(
              child: Text(
                location,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: JippickText.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: JippickSize.space2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: JippickText.titleM.copyWith(color: colors.textPrimary),
                ),
              ),
            ),
            const SizedBox(width: JippickSize.space8),
            Text(
              count,
              style: JippickText.caption.copyWith(color: colors.textTertiary),
            ),
          ],
        ),
      ],
    );
  }
}
