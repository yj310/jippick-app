import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'line_icon.dart';

/// Figma `Status Chip`의 Tone. 세 칩은 서로 다른 칩이라 합치지 않아요.
enum StatusChipTone {
  /// 기재
  neutral,

  /// 중개사 미기재 — 점선 테두리. 값이 비어 있음 ≠ 없음
  empty,

  /// 확인 필요 — 회색 면
  caution,
}

/// Figma `Status Chip` — 매물 항목의 기재 상태. 탭할 수 없는 표시용이에요.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.tone});

  final String label;
  final StatusChipTone tone;

  static const double _height = 22;
  static const List<double> _dash = [3, 2];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final caution = tone == StatusChipTone.caution;
    final content = Container(
      constraints: const BoxConstraints(minHeight: _height),
      padding: const EdgeInsets.symmetric(horizontal: JippickSize.space8),
      decoration: BoxDecoration(
        color: caution ? colors.bgMuted : colors.bgSubtle,
        borderRadius: BorderRadius.circular(JippickSize.radiusFull),
        border: tone == StatusChipTone.neutral
            ? Border.all(color: colors.borderDefault, width: JippickSize.borderWidth1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (caution) ...[
            LineIcon(JippickIcons.info, size: JippickSize.iconSize12, color: colors.iconBrand),
            const SizedBox(width: JippickSize.space4),
          ],
          Flexible(
            child: Text(
              label,
              style: JippickText.labelXS.copyWith(color: caution ? colors.textPrimary : colors.textSecondary),
            ),
          ),
        ],
      ),
    );
    if (tone != StatusChipTone.empty) return content;
    return CustomPaint(
      foregroundPainter: _DashedPillPainter(color: colors.borderDashed, dash: _dash),
      child: content,
    );
  }
}

class _DashedPillPainter extends CustomPainter {
  const _DashedPillPainter({required this.color, required this.dash});

  final Color color;
  final List<double> dash;

  @override
  void paint(Canvas canvas, Size size) {
    const w = JippickSize.borderWidth1;
    final rect = (Offset.zero & size).deflate(w / 2);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash[0]), paint);
        d += dash[0] + dash[1];
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPillPainter old) => old.color != color;
}

/// Figma `Count Badge`의 Shape.
enum CountBadgeShape {
  /// 제목 옆 체크포인트 수
  rounded,

  /// 질문 수 · 상태 라벨
  pill,
}

/// Figma `Count Badge` — 개수 표시. 알림 배지로 쓰지 않아요.
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.label, this.shape = CountBadgeShape.pill});

  final String label;
  final CountBadgeShape shape;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pill = shape == CountBadgeShape.pill;
    return Container(
      constraints: const BoxConstraints(minHeight: JippickSize.space20, minWidth: JippickSize.space20),
      padding: EdgeInsets.symmetric(horizontal: pill ? JippickSize.space8 : JippickSize.space4),
      decoration: BoxDecoration(
        color: colors.bgMuted,
        borderRadius: BorderRadius.circular(pill ? JippickSize.radiusFull : JippickSize.radiusXs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(label, style: JippickText.labelSStrong.copyWith(color: colors.textPrimary)),
          ),
        ],
      ),
    );
  }
}

/// Figma `Inline Notice`의 Tone.
enum InlineNoticeTone { info, brand }

/// Figma `Inline Notice` — 본문 안의 한두 줄 안내.
class InlineNotice extends StatelessWidget {
  const InlineNotice({super.key, required this.text, this.tone = InlineNoticeTone.info});

  final String text;
  final InlineNoticeTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brand = tone == InlineNoticeTone.brand;
    return Container(
      padding: const EdgeInsets.all(JippickSize.space12),
      decoration: BoxDecoration(
        color: brand ? colors.bgBrandSubtle : colors.bgSubtle,
        borderRadius: BorderRadius.circular(JippickSize.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            // 아이콘을 첫 줄 가운데에 맞춰요.
            padding: EdgeInsets.only(top: brand ? 0 : JippickSize.space2),
            child: LineIcon(
              brand ? JippickIcons.question : JippickIcons.info,
              size: JippickSize.iconSize16,
              color: brand ? colors.textCaution : colors.iconSecondary,
            ),
          ),
          const SizedBox(width: JippickSize.space8),
          Expanded(
            child: Text(
              text,
              style: brand
                  ? JippickText.labelSStrong.copyWith(color: colors.textCaution)
                  : JippickText.bodyS.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma `Toast`의 Tone.
enum ToastTone { neutral, success, danger }

/// Figma `Toast` — 잠깐 떴다 사라지는 알림. 나타날 때 한 번 읽고 초점은 옮기지 않아요.
class Toast extends StatelessWidget {
  const Toast({super.key, required this.message, this.tone = ToastTone.neutral});

  final String message;
  final ToastTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = switch (tone) {
      ToastTone.neutral => null,
      ToastTone.success => JippickIcons.check,
      ToastTone.danger => JippickIcons.alert,
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: JippickSize.space16, vertical: JippickSize.space12),
        decoration: BoxDecoration(
          color: colors.bgInverse,
          borderRadius: BorderRadius.circular(JippickSize.radiusMd),
          boxShadow: const [JippickShadow.shadowMd],
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              LineIcon(icon, size: JippickSize.iconSize20, color: colors.textInverse),
              const SizedBox(width: JippickSize.space8),
            ],
            Expanded(
              child: Text(message, style: JippickText.bodyMStrong.copyWith(color: colors.textInverse)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma `Skeleton`의 Type.
enum SkeletonType { line, block, card }

/// Figma `Skeleton` — 불러오는 동안의 자리 표시.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, required this.type, this.width, this.height});

  final SkeletonType type;
  final double? width;
  final double? height;

  static const double cardHeight = 196;
  static const double _cardPhotoHeight = 100;
  static const double _lineThin = 10;

  /// Card 안 줄의 폭 (Figma 64 · 110 · 88 · 130).
  static const List<(double, double)> _cardLines = [(64, _lineThin), (110, 16), (88, _lineThin), (130, _lineThin)];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (type != SkeletonType.card) {
      return Container(
        width: width,
        height: height ?? (type == SkeletonType.line ? JippickSize.space12 : null),
        decoration: BoxDecoration(
          color: colors.bgMuted,
          borderRadius: BorderRadius.circular(type == SkeletonType.line ? JippickSize.radiusXs : JippickSize.radiusMd),
        ),
      );
    }
    return Container(
      height: cardHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.bgElevated,
        borderRadius: BorderRadius.circular(JippickSize.radiusLg),
        border: Border.all(color: colors.borderDefault, width: JippickSize.borderWidth1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: _cardPhotoHeight, color: colors.bgMuted),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: JippickSize.space8, vertical: JippickSize.space12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, (w, h)) in _cardLines.indexed) ...[
                  if (i > 0) const SizedBox(height: JippickSize.space8),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: w),
                    child: Container(
                      height: h,
                      decoration: BoxDecoration(
                        color: colors.bgMuted,
                        borderRadius: BorderRadius.circular(JippickSize.radiusXs),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma `Progress Card` — 물어본 질문 수와 진행 막대. State는 `done`이 0이면 Empty.
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.label,
    required this.done,
    required this.total,
    required this.totalLabel,
    required this.semanticLabel,
  });

  /// "물어본 질문"
  final String label;
  final int done;
  final int total;

  /// "/ 1개"
  final String totalLabel;

  /// "물어본 질문 1개 중 1개"
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ratio = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(label, style: JippickText.bodyMStrong.copyWith(color: colors.textPrimary)),
              ),
              const SizedBox(width: JippickSize.space4),
              Text('$done', style: JippickText.titleS.copyWith(color: colors.textBrand)),
              const SizedBox(width: JippickSize.space4),
              Text(totalLabel, style: JippickText.caption.copyWith(color: colors.textTertiary)),
            ],
          ),
          const SizedBox(height: JippickSize.space10),
          ClipRRect(
            borderRadius: BorderRadius.circular(JippickSize.radiusFull),
            child: Container(
              height: JippickSize.space6,
              color: colors.bgMuted,
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: JippickMotion.motionDurationBase,
                curve: JippickMotion.motionEasingStandard,
                widthFactor: ratio,
                heightFactor: 1,
                child: ColoredBox(color: colors.bgBrand),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
