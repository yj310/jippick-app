import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Figma `Eyebrow`의 Tone.
enum EyebrowTone {
  /// 화면·시트 제목 위
  defaultTone,

  /// 카드의 체크포인트 수
  accent,

  /// 주황 배너 위
  onBrand,
}

/// Figma `Eyebrow` — 주황 점 + 작은 라벨. 문장을 넣지 않아요.
class Eyebrow extends StatelessWidget {
  const Eyebrow({
    super.key,
    required this.label,
    this.tone = EyebrowTone.defaultTone,
  });

  final String label;
  final EyebrowTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (dot, text) = switch (tone) {
      EyebrowTone.defaultTone => (colors.bgBrand, colors.textSecondary),
      EyebrowTone.accent => (colors.bgBrand, colors.textCaution),
      EyebrowTone.onBrand => (colors.bgOnBrand, colors.textOnBrand),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: JippickSize.space6,
          height: JippickSize.space6,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: JippickSize.space4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: JippickText.labelSStrong.copyWith(color: text),
          ),
        ),
      ],
    );
  }
}
