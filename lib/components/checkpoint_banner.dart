import 'package:flutter/widgets.dart';

import '../assets/jippick_assets.dart';
import '../tokens/tokens.dart';
import 'line_icon.dart';
import 'pressable.dart';

/// Figma `Checkpoint Banner` — 홈 맨 위 배너.
///
/// 지금 볼 방의 확인할 항목 수를 한 문장으로 짚어요. 한 화면에 하나만 써요.
class CheckpointBanner extends StatelessWidget {
  const CheckpointBanner({
    super.key,
    required this.title,
    required this.action,
    required this.onTap,
  });

  /// "한빛빌 201호에서\n확인할 항목 2개".
  final String title;

  /// "융자금 · 관리비 보기".
  final String action;
  final VoidCallback? onTap;

  static const double minHeight = 136;

  /// Content와 Art의 폭 (Figma 176).
  static const double _contentWidth = 176;
  static const double _artWidth = 176;
  static const double _actionLabelMaxWidth = 110;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scale = MediaQuery.textScalerOf(context);
    return Pressable(
      onTap: onTap,
      builder: (context, pressed) => AnimatedContainer(
        duration: JippickMotion.motionDurationFast,
        constraints: const BoxConstraints(minHeight: minHeight),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: pressed ? colors.bgBrandPressed : colors.bgBrand,
          borderRadius: BorderRadius.circular(JippickSize.radiusXl),
        ),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            const Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: _artWidth,
              child: Center(
                child: SizedBox(
                  width: _artWidth,
                  height: minHeight,
                  child: Image(
                    image: AssetImage(JippickImages.illustCheckpointBanner),
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
            Container(
              width: _contentWidth,
              padding: const EdgeInsets.only(left: JippickSize.space16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: JippickText.titleM.copyWith(
                      color: colors.textOnBrand,
                    ),
                  ),
                  const SizedBox(height: JippickSize.space8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: JippickSize.space12,
                      vertical: JippickSize.space6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.bgOnBrand,
                      borderRadius: BorderRadius.circular(
                        JippickSize.radiusFull,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: scale.scale(_actionLabelMaxWidth),
                            ),
                            child: Text(
                              action,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: JippickText.labelSStrong.copyWith(
                                color: colors.textOnLight,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: JippickSize.space4),
                        LineIcon(
                          JippickIcons.arrowRight,
                          size: JippickSize.iconSize16,
                          color: colors.textOnLight,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
