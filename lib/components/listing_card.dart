import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'eyebrow.dart';
import 'line_icon.dart';
import 'photo_tag.dart';
import 'pressable.dart';

/// Figma `Listing Card`의 State. Pressed는 누르는 동안 위젯이 스스로 그려요.
enum ListingCardState { defaultState, disabled }

/// Figma `Listing Card` — 홈 2열 그리드의 매물 카드.
///
/// 사진 → 체크포인트 수 → 금액 → 이름 → 조건 순서를 바꾸지 않아요.
/// 저장 버튼은 보이는 크기 24, 탭 영역은 44 × 44예요.
class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.photo,
    required this.photoTag,
    required this.checkpoint,
    required this.price,
    required this.name,
    required this.meta,
    required this.walk,
    required this.saved,
    required this.saveLabel,
    this.state = ListingCardState.defaultState,
    this.onTap,
    this.onSaveTap,
  });

  final ImageProvider photo;

  /// 사진 종류 ("실내", "평면도").
  final String photoTag;

  /// "체크포인트 2개".
  final String checkpoint;

  /// "월세 50만 원".
  final String price;

  /// "상도동 한빛빌 201호".
  final String name;

  /// "보증금 1,000만 원 · 관리비 7만 원".
  final String meta;

  /// "숭실대 도보 8분".
  final String walk;
  final bool saved;

  /// 저장 버튼을 화면 낭독이 읽는 이름 ("방문 후보에 저장" / "저장 취소").
  final String saveLabel;
  final ListingCardState state;
  final VoidCallback? onTap;
  final VoidCallback? onSaveTap;

  /// 사진 높이. 폭이 달라져도 높이는 고정이고 가운데를 기준으로 잘려요.
  static const double photoHeight = 100;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final disabled = state == ListingCardState.disabled;

    final card = Stack(
      children: [
        Pressable(
          onTap: disabled ? null : onTap,
          semanticLabel: '$name, $price, $checkpoint',
          excludeSemantics: true,
          builder: (context, pressed) => AnimatedContainer(
            duration: JippickMotion.motionDurationFast,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: pressed ? colors.bgSubtle : null,
              borderRadius: BorderRadius.circular(JippickSize.radiusMd),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Photo(photo: photo, photoTag: photoTag, saved: saved),
                Padding(
                  padding: const EdgeInsets.only(top: JippickSize.space10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(label: checkpoint, tone: EyebrowTone.accent),
                      const SizedBox(height: JippickSize.space2),
                      Text(
                        price,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: JippickText.titleS.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: JippickSize.space2),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: JippickText.bodyS.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: JippickSize.space2),
                      Text(
                        meta,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: JippickText.captionS.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: JippickSize.space6),
                        child: _Walk(label: walk),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Save tap area — 사진 오른쪽 위 44 × 44.
        Positioned(
          top: 0,
          right: 0,
          child: Pressable(
            onTap: disabled ? null : onSaveTap,
            semanticLabel: saveLabel,
            builder: (context, pressed) =>
                const SizedBox.square(dimension: JippickSize.touchTargetMin),
          ),
        ),
      ],
    );

    if (!disabled) return card;
    return Opacity(opacity: JippickSize.opacityDisabled / 100, child: card);
  }
}

class _Photo extends StatelessWidget {
  const _Photo({
    required this.photo,
    required this.photoTag,
    required this.saved,
  });

  final ImageProvider photo;
  final String photoTag;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: ListingCard.photoHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.bgMuted,
        borderRadius: BorderRadius.circular(JippickSize.radiusMd),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(image: photo, fit: BoxFit.cover, excludeFromSemantics: true),
          Positioned(
            left: JippickSize.space8,
            bottom: JippickSize.space8,
            child: PhotoTag(label: photoTag),
          ),
          if (saved)
            Positioned(
              top: JippickSize.space8,
              right: JippickSize.space6,
              child: Container(
                width: JippickSize.iconSize24,
                height: JippickSize.iconSize24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.bgOnBrand,
                  shape: BoxShape.circle,
                ),
                child: LineIcon(
                  JippickIcons.bookmark,
                  size: JippickSize.iconSize16,
                  color: colors.iconBrand,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Walk extends StatelessWidget {
  const _Walk({required this.label});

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
        color: colors.bgSubtle,
        borderRadius: BorderRadius.circular(JippickSize.radiusXs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LineIcon(
            JippickIcons.walk,
            size: JippickSize.iconSize12,
            color: colors.iconSecondary,
          ),
          const SizedBox(width: JippickSize.space4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: JippickText.captionS.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
