import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'button.dart';
import 'icon_button.dart';
import 'line_icon.dart';
import 'logo.dart';
import 'pressable.dart';
import 'status.dart';

/// 시트를 아래에서 올려요. 320ms · motion/easing/enter. 가림막을 누르면 닫혀요.
/// 루트 내비게이터에 띄워서 Tab Bar가 가려져요.
Future<T?> showSheet<T>(BuildContext context, {required String barrierLabel, required WidgetBuilder builder}) {
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    barrierColor: context.colors.bgScrim,
    transitionDuration: JippickMotion.motionDurationSlow,
    pageBuilder: (context, _, _) => Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: builder(context),
      ),
    ),
    transitionBuilder: (context, animation, _, child) => SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
        CurvedAnimation(
          parent: animation,
          curve: JippickMotion.motionEasingEnter,
          reverseCurve: JippickMotion.motionEasingExit.flipped,
        ),
      ),
      child: child,
    ),
  );
}

/// Dialog를 띄워요. 200ms 페이드.
Future<T?> showDialogOverlay<T>(BuildContext context, {required String barrierLabel, required WidgetBuilder builder}) {
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    barrierColor: context.colors.bgScrim,
    transitionDuration: JippickMotion.motionDurationBase,
    pageBuilder: (context, _, _) => SafeArea(
      child: Center(
        child: Padding(padding: const EdgeInsets.all(JippickSize.space32), child: builder(context)),
      ),
    ),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: JippickMotion.motionEasingStandard),
      child: child,
    ),
  );
}

/// 시트의 바탕: 위쪽 모서리, 그림자, 손잡이.
class _SheetSurface extends StatelessWidget {
  const _SheetSurface({
    required this.children,
    this.horizontal = JippickSize.layoutSheetMargin,
    this.gap = JippickSize.space12,
    this.bottom = JippickSize.space24,
  });

  final List<Widget> children;
  final double horizontal;
  final double gap;
  final double bottom;

  static const double _handleWidth = 36;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final media = MediaQuery.of(context);
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxHeight: media.size.height - media.padding.top - JippickSize.space24),
        decoration: BoxDecoration(
          color: colors.bgElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(JippickSize.radiusXl)),
          boxShadow: const [JippickShadow.shadowSheet],
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.only(top: JippickSize.space8, bottom: bottom + media.padding.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: _handleWidth,
                  height: JippickSize.space4,
                  decoration: BoxDecoration(
                    color: colors.borderDefault,
                    borderRadius: BorderRadius.circular(JippickSize.radiusFull),
                  ),
                ),
              ),
              for (final child in children) ...[
                SizedBox(height: gap),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  child: child,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Term Sheet · Share Sheet의 닫기: 보이는 크기 32, 탭 영역 44.
class _RoundClose extends StatelessWidget {
  const _RoundClose({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Align(
      alignment: Alignment.centerRight,
      child: Pressable(
        onTap: onTap,
        semanticLabel: label,
        builder: (context, pressed) => SizedBox(
          width: JippickSize.touchTargetMin,
          height: JippickSize.space32,
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: JippickSize.space32,
              height: JippickSize.space32,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: pressed ? colors.bgMuted : colors.bgSubtle, shape: BoxShape.circle),
              child: LineIcon(JippickIcons.close, size: JippickSize.iconSize16, color: colors.iconPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `Term Sheet` — 뜻, 확인할 이유, 물어볼 문장 순서로 용어를 풀어요.
class TermSheet extends StatelessWidget {
  const TermSheet({
    super.key,
    required this.term,
    required this.meaningLabel,
    required this.meaning,
    required this.reasonLabel,
    required this.reason,
    required this.suggestedQuestion,
    required this.action,
    required this.closeLabel,
    required this.onClose,
  });

  final String term;

  /// "무슨 뜻인가요?"
  final String meaningLabel;
  final String meaning;

  /// "왜 확인하나요?"
  final String reasonLabel;
  final String reason;
  final Widget suggestedQuestion;
  final Button action;
  final String closeLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget block(String label, String text) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: JippickText.labelSStrong.copyWith(color: colors.textSecondary)),
        const SizedBox(height: JippickSize.space2),
        Text(text, style: JippickText.bodyM.copyWith(color: colors.textPrimary)),
      ],
    );
    return _SheetSurface(
      children: [
        _RoundClose(label: closeLabel, onTap: onClose),
        Semantics(
          header: true,
          child: Text(term, style: JippickText.titleXL.copyWith(color: colors.textPrimary)),
        ),
        block(meaningLabel, meaning),
        block(reasonLabel, reason),
        suggestedQuestion,
        action,
      ],
    );
  }
}

/// Share Sheet 미리보기의 질문 하나.
class SharePreviewItem {
  const SharePreviewItem({required this.status, required this.question, this.prep, this.answer});

  /// "질문 전" / "물어봤어요"
  final String status;
  final String question;

  /// "준비 · …"
  final String? prep;

  /// "답변 · …"
  final String? answer;
}

/// Share Sheet 미리보기의 집 하나.
class SharePreviewGroup {
  const SharePreviewGroup({required this.house, required this.items});

  final String house;
  final List<SharePreviewItem> items;
}

/// Figma `Share Sheet` — 담아 둔 질문과 답을 글로 보내기 전에 미리 봐요.
class ShareSheet extends StatelessWidget {
  const ShareSheet({
    super.key,
    required this.title,
    required this.description,
    required this.groups,
    required this.action,
    required this.logoLabel,
    required this.closeLabel,
    required this.onClose,
  });

  final String title;
  final String description;
  final List<SharePreviewGroup> groups;
  final Button action;
  final String logoLabel;
  final String closeLabel;
  final VoidCallback onClose;

  /// 미리보기 안 로고의 높이 (Figma 24).
  static const double _logoHeight = JippickSize.iconSize24;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const gap = SizedBox(height: JippickSize.space8);
    return _SheetSurface(
      children: [
        _RoundClose(label: closeLabel, onTap: onClose),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: JippickText.titleXL.copyWith(color: colors.textPrimary)),
            ),
            const SizedBox(height: JippickSize.space4),
            Text(description, style: JippickText.bodyS.copyWith(color: colors.textSecondary)),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(JippickSize.space16),
          decoration: BoxDecoration(
            color: colors.bgSubtle,
            borderRadius: BorderRadius.circular(JippickSize.radiusLg),
            border: Border.all(color: colors.borderDefault, width: JippickSize.borderWidth1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LogoHorizontal(semanticLabel: logoLabel, height: _logoHeight),
              gap,
              Container(height: JippickSize.borderWidth1, color: colors.borderDefault),
              for (final group in groups) ...[
                gap,
                Text(group.house, style: JippickText.bodyMStrong.copyWith(color: colors.textPrimary)),
                for (final item in group.items) ...[
                  gap,
                  CountBadge(label: item.status),
                  gap,
                  Text(item.question, style: JippickText.bodyMStrong.copyWith(color: colors.textPrimary)),
                  if (item.prep != null) ...[
                    gap,
                    Text(item.prep!, style: JippickText.caption.copyWith(color: colors.textSecondary)),
                  ],
                  if (item.answer != null) ...[
                    gap,
                    Text(item.answer!, style: JippickText.caption.copyWith(color: colors.textSecondary)),
                  ],
                ],
              ],
            ],
          ),
        ),
        action,
      ],
    );
  }
}

/// Figma `Bottom Sheet` — 제목 + 내용 + 주 행동 하나. 답변 메모, 질문 직접 추가에 써요.
class BottomSheet extends StatelessWidget {
  const BottomSheet({
    super.key,
    required this.title,
    required this.content,
    required this.action,
    required this.closeLabel,
    required this.onClose,
  });

  final String title;
  final Widget content;
  final Button action;
  final String closeLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _SheetSurface(
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: JippickText.titleM.copyWith(color: colors.textPrimary)),
              ),
            ),
            const SizedBox(width: JippickSize.space8),
            IconButton(icon: JippickIcons.close, label: closeLabel, onTap: onClose),
          ],
        ),
        content,
        action,
      ],
    );
  }
}

/// Figma `Action Item`의 Tone.
enum ActionItemTone { defaultTone, danger }

/// Figma `Action Item` — Action Sheet의 한 줄.
class ActionItem extends StatelessWidget {
  const ActionItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.tone = ActionItemTone.defaultTone,
  });

  final JippickIcons icon;
  final String label;
  final VoidCallback? onTap;
  final ActionItemTone tone;

  static const double _height = 52;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = tone == ActionItemTone.danger ? colors.textDanger : colors.textPrimary;
    return Pressable(
      onTap: onTap,
      builder: (context, pressed) => AnimatedContainer(
        duration: JippickMotion.motionDurationFast,
        constraints: const BoxConstraints(minHeight: _height),
        padding: const EdgeInsets.symmetric(horizontal: JippickSize.layoutSheetMargin),
        color: pressed ? colors.bgSubtle : null,
        child: Row(
          children: [
            LineIcon(icon, size: JippickSize.iconSize20, color: fg),
            const SizedBox(width: JippickSize.space12),
            Expanded(
              child: Text(label, style: JippickText.bodyM.copyWith(color: fg)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma `Action Sheet` — 더보기 메뉴. 공유, 메모, 지우기.
class ActionSheet extends StatelessWidget {
  const ActionSheet({super.key, required this.items, required this.cancel});

  final List<ActionItem> items;
  final Button cancel;

  @override
  Widget build(BuildContext context) {
    return _SheetSurface(
      horizontal: 0,
      gap: 0,
      bottom: JippickSize.space16,
      children: [
        const SizedBox(height: JippickSize.space8),
        ...items,
        Padding(
          padding: const EdgeInsets.fromLTRB(
            JippickSize.layoutSheetMargin,
            JippickSize.space8,
            JippickSize.layoutSheetMargin,
            0,
          ),
          child: cancel,
        ),
      ],
    );
  }
}

/// Figma `Dialog` — 되돌릴 수 없는 행동을 한 번 더 묻는 창.
class Dialog extends StatelessWidget {
  const Dialog({super.key, required this.title, required this.body, required this.secondary, required this.primary});

  final String title;
  final String body;
  final Button secondary;
  final Button primary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          JippickSize.space20,
          JippickSize.space24,
          JippickSize.space20,
          JippickSize.space20,
        ),
        decoration: BoxDecoration(
          color: colors.bgElevated,
          borderRadius: BorderRadius.circular(JippickSize.radiusXl),
          boxShadow: const [JippickShadow.shadowMd],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: JippickText.titleS.copyWith(color: colors.textPrimary)),
            ),
            const SizedBox(height: JippickSize.space8),
            Text(body, style: JippickText.bodyM.copyWith(color: colors.textSecondary)),
            const SizedBox(height: JippickSize.space20),
            Row(
              children: [
                Expanded(child: secondary),
                const SizedBox(width: JippickSize.space8),
                Expanded(child: primary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
