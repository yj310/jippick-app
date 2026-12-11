import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'button.dart';
import 'line_icon.dart';
import 'pressable.dart';
import 'status.dart';

/// Figma `Page Heading` — 화면 맨 위의 큰 제목과 한 줄 설명.
class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, this.description});

  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: JippickText.titleXL.copyWith(color: colors.textPrimary)),
        ),
        if (description != null) ...[
          const SizedBox(height: JippickSize.space4),
          Text(description!, style: JippickText.bodyS.copyWith(color: colors.textSecondary)),
        ],
      ],
    );
  }
}

/// Figma `Section Title` — 본문 안에서 한 영역을 시작하는 제목.
///
/// 제목 + 선택적 개수 배지 + 오른쪽 상태 칩.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.count, this.status});

  final String title;
  final String? count;
  final StatusChip? status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(title, style: JippickText.titleS.copyWith(color: colors.textPrimary)),
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: JippickSize.space6),
                CountBadge(label: count!, shape: CountBadgeShape.rounded),
              ],
            ],
          ),
        ),
        if (status != null) ...[const SizedBox(width: JippickSize.space6), status!],
      ],
    );
  }
}

/// Figma `Checkpoint List` — 매물 상세의 "이 방의 체크포인트".
///
/// 이미 기재된 금액은 넣지 않고 더 물어볼 항목만 넣어요.
class CheckpointList extends StatelessWidget {
  const CheckpointList({super.key, required this.items});

  final List<CheckpointItem> items;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: items);
}

/// Figma `Checkpoint Item` — 번호 + 항목 + 상태 칩 + 뜻 보기. 행 전체가 탭 영역이에요.
class CheckpointItem extends StatelessWidget {
  const CheckpointItem({
    super.key,
    required this.number,
    required this.title,
    required this.status,
    required this.description,
    required this.linkLabel,
    required this.semanticLabel,
    required this.linkSemanticLabel,
    required this.onTap,
    this.divider = true,
  });

  /// "01"
  final String number;
  final String title;
  final StatusChip status;
  final String description;

  /// "뜻 보기"
  final String linkLabel;

  /// "융자금, 중개사 미기재"
  final String semanticLabel;

  /// "융자금 뜻 보기"
  final String linkSemanticLabel;
  final VoidCallback? onTap;
  final bool divider;

  /// 번호 칸의 폭 (Figma 18).
  static const double _numberWidth = 18;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scale = MediaQuery.textScalerOf(context);
    final numberWidth = scale.scale(_numberWidth);
    return Pressable(
      onTap: onTap,
      semanticLabel: '$semanticLabel. $description $linkSemanticLabel',
      excludeSemantics: true,
      builder: (context, pressed) => AnimatedContainer(
        duration: JippickMotion.motionDurationFast,
        padding: const EdgeInsets.symmetric(vertical: JippickSize.space16),
        decoration: BoxDecoration(
          color: pressed ? colors.bgSubtle : null,
          border: divider
              ? Border(
                  bottom: BorderSide(color: colors.borderSubtle, width: JippickSize.borderWidth1),
                )
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: JippickSize.space6,
                    runSpacing: JippickSize.space4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: numberWidth,
                            child: Text(number, style: JippickText.labelSStrong.copyWith(color: colors.textBrand)),
                          ),
                          const SizedBox(width: JippickSize.space6),
                          Flexible(
                            child: Text(title, style: JippickText.bodyMStrong.copyWith(color: colors.textPrimary)),
                          ),
                        ],
                      ),
                      status,
                    ],
                  ),
                  const SizedBox(height: JippickSize.space2),
                  Padding(
                    padding: EdgeInsets.only(left: numberWidth + JippickSize.space6),
                    child: Text(description, style: JippickText.caption.copyWith(color: colors.textSecondary)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: JippickSize.space8),
            TextLink(label: linkLabel, onTap: onTap),
          ],
        ),
      ),
    );
  }
}

/// Figma `Cost Summary` — 매물에 기재된 보증금 · 월세 · 관리비 요약.
///
/// 합계를 내지 않아요. 폭이 모자라면 항목이 통째로 다음 줄로 넘어가요.
class CostSummary extends StatelessWidget {
  const CostSummary({super.key, required this.items});

  /// (이름, 금액) — ("보증금", "1,000만 원")
  final List<(String, String)> items;

  /// 항목 하나의 최소 폭 (Figma 87).
  static const double _itemMinWidth = 87;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(JippickSize.space16),
      decoration: BoxDecoration(color: colors.bgSubtle, borderRadius: BorderRadius.circular(JippickSize.radiusLg)),
      child: Wrap(
        spacing: JippickSize.space24,
        runSpacing: JippickSize.space16,
        children: [
          for (final (label, value) in items)
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: _itemMinWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: JippickText.captionS.copyWith(color: colors.textSecondary)),
                  const SizedBox(height: JippickSize.space2),
                  Text(value, style: JippickText.titleS.copyWith(color: colors.textPrimary)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Figma `Group Header` — 질문 묶음 위의 집 이름 + 질문 수.
class GroupHeader extends StatelessWidget {
  const GroupHeader({super.key, required this.name, required this.count});

  final String name;
  final String count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        LineIcon(JippickIcons.pin, size: JippickSize.iconSize16, color: colors.iconPrimary),
        const SizedBox(width: JippickSize.space6),
        Flexible(
          child: Semantics(
            header: true,
            child: Text(name, style: JippickText.labelL.copyWith(color: colors.textPrimary)),
          ),
        ),
        const SizedBox(width: JippickSize.space6),
        CountBadge(label: count),
      ],
    );
  }
}

/// Figma `Suggested Question` — 용어 풀이 바로 아래의, 담을 수 있는 질문.
class SuggestedQuestion extends StatelessWidget {
  const SuggestedQuestion({super.key, required this.source, required this.question});

  /// "중개사에게 물어볼 질문"
  final String source;
  final String question;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(JippickSize.space16),
      decoration: BoxDecoration(color: colors.bgSubtle, borderRadius: BorderRadius.circular(JippickSize.radiusLg)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LineIcon(JippickIcons.question, size: JippickSize.iconSize16, color: colors.textCaution),
              const SizedBox(width: JippickSize.space4),
              Flexible(
                child: Text(source, style: JippickText.labelSStrong.copyWith(color: colors.textCaution)),
              ),
            ],
          ),
          const SizedBox(height: JippickSize.space6),
          Text(question, style: JippickText.titleS.copyWith(color: colors.textPrimary)),
        ],
      ),
    );
  }
}

/// Figma `Question Card`의 State.
enum QuestionCardState {
  /// 질문 전
  open,

  /// 물어봤어요
  done,
}

/// Figma `Question Card`의 Size. Large는 방문 모드에서 질문을 크게 보여 줘요.
enum QuestionCardSize { defaultSize, large }

/// Figma `Question Card` — 담아 둔 질문 하나.
///
/// 속성은 Figma와 같아요: State(open · done), Memo(답변 메모가 있으면 Recorded),
/// Size(default · large), Show prep memo.
/// 답변 메모가 없고 질문 전일 때만 준비 메모를 보여 줘요.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.state,
    required this.source,
    required this.question,
    required this.prepLabel,
    required this.answerLabel,
    required this.memoAction,
    required this.stateLabel,
    required this.stateSemanticLabel,
    this.size = QuestionCardSize.defaultSize,
    this.prepMemo,
    this.answerMemo,
    this.showPrepMemo = true,
    this.onMemoTap,
    this.onStateTap,
    this.onPrepTap,
    this.onLongPress,
  });

  final QuestionCardState state;
  final QuestionCardSize size;

  /// "융자금 · 추천 질문" / "직접 추가한 질문"
  final String source;
  final String question;
  final String? prepMemo;
  final String? answerMemo;
  final bool showPrepMemo;

  /// "준비 메모" · "답변 메모"
  final String prepLabel;
  final String answerLabel;

  /// "답변 메모" / "메모 수정"
  final String memoAction;

  /// "질문 전" / "물어봤어요"
  final String stateLabel;

  /// "질문 전, 누르면 물어봤어요로 바뀜"
  final String stateSemanticLabel;
  final VoidCallback? onMemoTap;
  final VoidCallback? onStateTap;
  final VoidCallback? onPrepTap;
  final VoidCallback? onLongPress;

  bool get _recorded => answerMemo != null && answerMemo!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final done = state == QuestionCardState.done;
    final showPrep = showPrepMemo && !_recorded && !done && prepMemo != null && prepMemo!.isNotEmpty;

    return GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          color: colors.bgElevated,
          borderRadius: BorderRadius.circular(JippickSize.radiusLg),
          border: Border.all(color: colors.borderDefault, width: JippickSize.borderWidth1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(JippickSize.space16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LineIcon(JippickIcons.question, size: JippickSize.iconSize16, color: colors.textCaution),
                      const SizedBox(width: JippickSize.space4),
                      Flexible(
                        child: Text(source, style: JippickText.labelSStrong.copyWith(color: colors.textCaution)),
                      ),
                    ],
                  ),
                  const SizedBox(height: JippickSize.space8),
                  Text(
                    question,
                    style: (size == QuestionCardSize.large ? JippickText.titleM : JippickText.titleS).copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  if (_recorded) ...[
                    const SizedBox(height: JippickSize.space8),
                    _Memo(icon: JippickIcons.check, label: answerLabel, text: answerMemo!),
                  ] else if (showPrep) ...[
                    const SizedBox(height: JippickSize.space8),
                    _Memo(icon: JippickIcons.note, label: prepLabel, text: prepMemo!, onTap: onPrepTap),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: JippickSize.space16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: colors.borderSubtle, width: JippickSize.borderWidth1),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: JippickSize.space6,
                children: [
                  _FooterButton(
                    icon: LineIcon(JippickIcons.note, size: JippickSize.iconSize16, color: colors.textSecondary),
                    label: memoAction,
                    color: colors.textSecondary,
                    onTap: onMemoTap,
                  ),
                  _FooterButton(
                    icon: done
                        ? const LineIcon(JippickIcons.checkCircleFill, size: JippickSize.iconSize20)
                        : LineIcon(JippickIcons.circle, size: JippickSize.iconSize20, color: colors.textSecondary),
                    label: stateLabel,
                    color: done ? colors.textCaution : colors.textSecondary,
                    semanticLabel: stateSemanticLabel,
                    onTap: onStateTap,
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

class _Memo extends StatelessWidget {
  const _Memo({required this.icon, required this.label, required this.text, this.onTap});

  final JippickIcons icon;
  final String label;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final box = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: JippickSize.space12, vertical: JippickSize.space10),
      decoration: BoxDecoration(color: colors.bgSubtle, borderRadius: BorderRadius.circular(JippickSize.radiusMd)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LineIcon(icon, size: JippickSize.iconSize12, color: colors.textSecondary),
              const SizedBox(width: JippickSize.space4),
              Text(label, style: JippickText.labelXS.copyWith(color: colors.textSecondary)),
            ],
          ),
          const SizedBox(height: JippickSize.space4),
          Text(text, style: JippickText.bodyS.copyWith(color: colors.textPrimary)),
        ],
      ),
    );
    if (onTap == null) return box;
    return Pressable(onTap: onTap, builder: (context, pressed) => box);
  }
}

class _FooterButton extends StatelessWidget {
  const _FooterButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.semanticLabel,
  });

  final Widget icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      excludeSemantics: semanticLabel != null,
      builder: (context, pressed) => AnimatedOpacity(
        duration: JippickMotion.motionDurationFast,
        opacity: pressed ? JippickSize.opacityDisabled / 100 : 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: JippickSize.touchTargetMin),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: JippickSize.space6),
              Text(label, style: JippickText.labelM.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma `List Item` — 한 줄 목록(용어 사전의 용어). 줄 전체가 탭 영역이에요.
class ListItem extends StatelessWidget {
  const ListItem({super.key, required this.label, this.description, required this.onTap});

  final String label;
  final String? description;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      builder: (context, pressed) => AnimatedContainer(
        duration: JippickMotion.motionDurationFast,
        color: pressed ? colors.bgSubtle : colors.bgSurface,
        padding: const EdgeInsets.symmetric(horizontal: JippickSize.space16, vertical: JippickSize.space12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: JippickText.bodyM.copyWith(color: colors.textPrimary)),
                  if (description != null) ...[
                    const SizedBox(height: JippickSize.space2),
                    Text(description!, style: JippickText.caption.copyWith(color: colors.textSecondary)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: JippickSize.space12),
            LineIcon(JippickIcons.chevronRight, size: JippickSize.iconSize20, color: colors.iconSecondary),
          ],
        ),
      ),
    );
  }
}

/// Figma `Divider`의 Type.
enum DividerType { full, inset }

/// Figma `Divider` — 목록 사이의 얇은 선. Inset은 왼쪽을 16 띄워요.
class Divider extends StatelessWidget {
  const Divider({super.key, this.type = DividerType.full});

  final DividerType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: type == DividerType.inset ? JippickSize.space16 : 0),
      height: JippickSize.borderWidth1,
      color: context.colors.borderSubtle,
    );
  }
}

/// Figma `Empty State` — 아직 내용이 없을 때.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.illust, required this.title, required this.description, this.action});

  final ImageProvider illust;
  final String title;
  final String description;
  final Button? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _StateBox(
      leading: Container(
        width: JippickSize.space48,
        height: JippickSize.space48,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: colors.bgSubtle, borderRadius: BorderRadius.circular(JippickSize.radiusMd)),
        child: Image(image: illust, fit: BoxFit.contain, excludeFromSemantics: true),
      ),
      title: title,
      description: description,
      action: action,
    );
  }
}

/// Figma `Error State` — 불러오지 못했을 때. 빨간 경고색을 쓰지 않아요.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.title, required this.description, this.action});

  final String title;
  final String description;
  final Button? action;

  @override
  Widget build(BuildContext context) {
    return _StateBox(
      leading: LineIcon(JippickIcons.alert, size: JippickSize.iconSize24, color: context.colors.iconSecondary),
      title: title,
      description: description,
      action: action,
    );
  }
}

class _StateBox extends StatelessWidget {
  const _StateBox({required this.leading, required this.title, required this.description, this.action});

  final Widget leading;
  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: JippickSize.space24, vertical: JippickSize.space40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(height: JippickSize.space12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: JippickText.titleS.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: JippickSize.space4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: JippickText.bodyS.copyWith(color: colors.textSecondary),
          ),
          if (action != null) ...[const SizedBox(height: JippickSize.space20), action!],
        ],
      ),
    );
  }
}

/// Figma `Compare Header` — 비교표 머리. 두 집의 사진과 이름. 어느 쪽도 강조하지 않아요.
class CompareHeader extends StatelessWidget {
  const CompareHeader({
    super.key,
    required this.label,
    required this.aPhoto,
    required this.bPhoto,
    required this.aLabel,
    required this.bLabel,
  });

  /// "비교 항목"
  final String label;
  final ImageProvider aPhoto;
  final ImageProvider bPhoto;
  final String aLabel;
  final String bLabel;

  static const double labelWidth = 72;
  static const double _photoHeight = 60;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget photo(ImageProvider image) => Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(JippickSize.radiusSm),
        child: Image(image: image, height: _photoHeight, fit: BoxFit.cover, excludeFromSemantics: true),
      ),
    );
    Widget name(String text) => Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: JippickText.bodyMStrong.copyWith(color: colors.textPrimary),
      ),
    );
    return Container(
      padding: const EdgeInsets.only(bottom: JippickSize.space10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.borderStrong, width: JippickSize.borderWidth15),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const SizedBox(width: labelWidth),
              const SizedBox(width: JippickSize.space8),
              photo(aPhoto),
              const SizedBox(width: JippickSize.space8),
              photo(bPhoto),
            ],
          ),
          const SizedBox(height: JippickSize.space8),
          Row(
            children: [
              SizedBox(
                width: labelWidth,
                child: Text(label, style: JippickText.caption.copyWith(color: colors.textSecondary)),
              ),
              const SizedBox(width: JippickSize.space8),
              name(aLabel),
              const SizedBox(width: JippickSize.space8),
              name(bLabel),
            ],
          ),
        ],
      ),
    );
  }
}

/// Figma `Compare Row` — 비교표 한 줄.
///
/// Type(Text · Status · Status+Text · Count)은 칸에 넣는 위젯으로 정해져요:
/// 값이 있으면 [CompareRow.text], 없으면 [StatusChip], 개수는 [CountBadge].
class CompareRow extends StatelessWidget {
  const CompareRow({super.key, required this.label, required this.a, required this.b});

  final String label;
  final Widget a;
  final Widget b;

  /// 칸에 넣는 글자 값.
  static Widget text(BuildContext context, String value) => Text(
    value,
    textAlign: TextAlign.center,
    style: JippickText.bodyMStrong.copyWith(color: context.colors.textPrimary),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      // 선까지 합쳐 44예요.
      constraints: const BoxConstraints(minHeight: JippickSize.touchTargetMin),
      padding: const EdgeInsets.symmetric(vertical: JippickSize.space10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.borderSubtle, width: JippickSize.borderWidth1),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: CompareHeader.labelWidth,
            child: Text(label, style: JippickText.bodyS.copyWith(color: colors.textSecondary)),
          ),
          const SizedBox(width: JippickSize.space8),
          Expanded(child: Center(child: a)),
          const SizedBox(width: JippickSize.space8),
          Expanded(child: Center(child: b)),
        ],
      ),
    );
  }
}
