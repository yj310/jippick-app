import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'line_icon.dart';
import 'pressable.dart';

/// Figma `Button`의 Type.
enum ButtonType { primary, secondary, outline, text, danger }

/// Figma `Button`의 Size. Large는 높이 48, Medium은 보이는 높이 40에 탭 영역 44.
enum ButtonSize { large, medium }

/// Figma `Button` — 화면의 행동 버튼.
///
/// Primary(주황)는 화면당 하나. State는 `onTap`이 없으면 Disabled, 누르는 동안 Pressed,
/// `loading`이면 Loading이에요.
class Button extends StatelessWidget {
  const Button({
    super.key,
    required this.label,
    required this.onTap,
    this.type = ButtonType.primary,
    this.size = ButtonSize.large,
    this.icon,
    this.loading = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onTap;
  final ButtonType type;
  final ButtonSize size;
  final JippickIcons? icon;
  final bool loading;

  /// 가로를 채워요 (Figma에서 인스턴스 너비를 Fill로 둔 것).
  final bool expand;

  static const double _heightLarge = JippickSize.space48;
  static const double _heightMedium = JippickSize.space40;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final disabled = onTap == null && !loading;
    final large = size == ButtonSize.large;

    return Pressable(
      onTap: loading ? null : onTap,
      builder: (context, pressed) {
        final (Color? bg, Color? border, Color fg) = switch (type) {
          ButtonType.primary => (
            disabled ? colors.bgDisabled : (pressed ? colors.bgBrandPressed : colors.bgBrand),
            null,
            disabled ? colors.textDisabled : colors.textOnBrand,
          ),
          ButtonType.secondary => (
            disabled ? colors.bgDisabled : (pressed ? colors.bgInversePressed : colors.bgInverse),
            null,
            disabled ? colors.textDisabled : colors.textInverse,
          ),
          ButtonType.outline => (
            pressed ? colors.bgSubtle : colors.bgElevated,
            disabled ? colors.borderSubtle : colors.borderDefault,
            disabled ? colors.textDisabled : colors.textPrimary,
          ),
          ButtonType.text => (
            pressed ? colors.bgSubtle : null,
            null,
            disabled ? colors.textDisabled : colors.textPrimary,
          ),
          ButtonType.danger => (
            pressed ? colors.bgDanger : colors.bgElevated,
            disabled ? colors.borderSubtle : colors.borderDanger,
            disabled ? colors.textDisabled : colors.textDanger,
          ),
        };
        final iconSize = large ? JippickSize.iconSize20 : JippickSize.iconSize16;

        final visible = AnimatedContainer(
          duration: JippickMotion.motionDurationFast,
          constraints: BoxConstraints(minHeight: large ? _heightLarge : _heightMedium),
          padding: EdgeInsets.symmetric(horizontal: large ? JippickSize.space20 : JippickSize.space16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(JippickSize.radiusMd),
            border: border == null ? null : Border.all(color: border, width: JippickSize.borderWidth1),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading) ...[
                _Spinner(size: iconSize, color: fg),
                const SizedBox(width: JippickSize.space6),
              ] else if (icon != null) ...[
                LineIcon(icon!, size: iconSize, color: fg),
                const SizedBox(width: JippickSize.space6),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: (large ? JippickText.labelL : JippickText.labelM).copyWith(color: fg),
                ),
              ),
            ],
          ),
        );
        // Medium은 보이는 높이 40, 탭 영역 44.
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: JippickSize.touchTargetMin),
          child: Align(widthFactor: expand ? null : 1, heightFactor: 1, child: visible),
        );
      },
    );
  }
}

class _Spinner extends StatefulWidget {
  const _Spinner({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _c,
      child: LineIcon(JippickIcons.spinner, size: widget.size, color: widget.color),
    );
  }
}

/// Figma `Bottom CTA` — 화면 아래에 고정되는 주 행동 영역. 주황 버튼은 하나만.
///
/// 보조 행동이 있으면(Buttons=2) 왼쪽에 Outline 버튼을 둬요.
class BottomCta extends StatelessWidget {
  const BottomCta({super.key, required this.primary, this.secondary});

  final Button primary;
  final Button? secondary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: JippickSize.space16, vertical: JippickSize.space12),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        border: Border(
          top: BorderSide(color: colors.borderSubtle, width: JippickSize.borderWidth1),
        ),
      ),
      child: Row(
        children: [
          if (secondary != null) ...[secondary!, const SizedBox(width: JippickSize.space8)],
          Expanded(child: primary),
        ],
      ),
    );
  }
}

/// Figma `Text Link` — 줄 안에서 다음 화면·시트로 가는 링크 ("뜻 보기"). 탭 영역 44 × 44 이상.
class TextLink extends StatelessWidget {
  const TextLink({super.key, required this.label, required this.onTap, this.semanticLabel});

  final String label;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = onTap == null ? colors.textDisabled : colors.textCaution;
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      excludeSemantics: semanticLabel != null,
      builder: (context, pressed) => AnimatedContainer(
        duration: JippickMotion.motionDurationFast,
        constraints: const BoxConstraints(minWidth: JippickSize.touchTargetMin, minHeight: JippickSize.touchTargetMin),
        decoration: BoxDecoration(
          color: pressed ? colors.bgBrandSoft : null,
          borderRadius: BorderRadius.circular(JippickSize.radiusSm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: JippickText.labelSStrong.copyWith(color: fg)),
            const SizedBox(width: JippickSize.space2),
            LineIcon(JippickIcons.chevronRight, size: JippickSize.iconSize16, color: fg),
          ],
        ),
      ),
    );
  }
}
