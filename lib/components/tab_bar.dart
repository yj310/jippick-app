import 'package:flutter/widgets.dart';

import '../strings/ko.dart';
import '../tokens/tokens.dart';
import 'line_icon.dart';
import 'pressable.dart';

/// Figma `Tab Bar` — 하단 내비게이션(매물 탐색 · 방문 후보 · 질문 노트 · 용어 사전).
///
/// `active`는 Figma의 Active=1|2|3|4와 같아요. 탭을 5개 이상으로 늘리지 않아요.
class TabBar extends StatelessWidget {
  const TabBar({super.key, required this.active, required this.onSelect})
    : assert(active >= 1 && active <= 4);

  final int active;
  final ValueChanged<int> onSelect;

  static const _tabs = [
    (JippickIcons.home, Ko.tabListings),
    (JippickIcons.bookmark, Ko.tabCandidates),
    (JippickIcons.question, Ko.tabQuestions),
    (JippickIcons.book, Ko.tabGlossary),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.bgSurface,
        border: Border(
          top: BorderSide(
            color: colors.borderSubtle,
            width: JippickSize.borderWidth1,
          ),
        ),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: ConstrainedBox(
        // 위쪽 선(1)까지 합쳐 64예요.
        constraints: const BoxConstraints(
          minHeight: JippickSize.layoutBarTab - JippickSize.borderWidth1,
        ),
        child: Row(
          children: [
            for (var i = 0; i < _tabs.length; i++)
              Expanded(
                child: TabItem(
                  icon: _tabs[i].$1,
                  label: _tabs[i].$2,
                  active: active == i + 1,
                  semanticLabel: Ko.tabSemantics(
                    _tabs[i].$2,
                    selected: active == i + 1,
                    index: i + 1,
                    total: _tabs.length,
                  ),
                  onTap: () => onSelect(i + 1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Figma `Tab Item` — Tab Bar의 탭 하나. Tab Bar 안에서만 써요.
class TabItem extends StatelessWidget {
  const TabItem({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.semanticLabel,
    required this.onTap,
  });

  final JippickIcons icon;
  final String label;
  final bool active;
  final String semanticLabel;
  final VoidCallback? onTap;

  /// Pill 40 × 26, Tab Item 높이 56.
  static const double _pillHeight = 26;
  static const double _height = 56;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      selected: active,
      excludeSemantics: true,
      builder: (context, pressed) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _height),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: JippickMotion.motionDurationFast,
              width: JippickSize.space40,
              height: _pillHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: pressed ? colors.bgSubtle : null,
                borderRadius: BorderRadius.circular(JippickSize.radiusSm),
              ),
              child: LineIcon(
                icon,
                size: JippickSize.iconSize20,
                color: active ? colors.iconPrimary : colors.iconSecondary,
              ),
            ),
            const SizedBox(height: JippickSize.space4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: JippickText.labelXS.copyWith(
                color: active ? colors.textPrimary : colors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
