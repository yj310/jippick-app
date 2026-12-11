import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Figma `Photo Tag` — 사진 왼쪽 아래의 종류 표시(실내·평면도).
class PhotoTag extends StatelessWidget {
  const PhotoTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: JippickSize.space6,
        vertical: JippickSize.space4,
      ),
      decoration: BoxDecoration(
        color: colors.bgTag,
        borderRadius: BorderRadius.circular(JippickSize.radiusXs),
      ),
      // Figma에서 이 글자는 원시 색 gray/0에 직접 연결돼 있어요.
      child: Text(
        label,
        style: JippickText.labelXS.copyWith(color: JippickPrimitive.gray0),
      ),
    );
  }
}
