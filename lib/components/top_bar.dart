import 'package:flutter/widgets.dart';

import '../strings/ko.dart';
import '../tokens/tokens.dart';
import 'icon_button.dart';
import 'line_icon.dart';
import 'logo.dart';

/// Figma `Top Bar`의 Type.
enum TopBarType {
  /// 뒤로 + 제목 + (공유) + 더보기
  page,

  /// 로고 + 더보기
  home,

  /// 탭의 첫 화면. 뒤로 없음
  root,
}

/// Figma `Top Bar` — 화면 상단 바 (높이 52).
class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.type,
    this.title = '',
    this.showMore = true,
    this.showShare = false,
    this.onBack,
    this.onShare,
    this.onMore,
  });

  final TopBarType type;
  final String title;
  final bool showMore;
  final bool showShare;
  final VoidCallback? onBack;
  final VoidCallback? onShare;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isPage = type == TopBarType.page;
    final isHome = type == TopBarType.home;

    return Container(
      constraints: const BoxConstraints(minHeight: JippickSize.layoutBarTop),
      padding: EdgeInsets.only(
        left: isPage ? JippickSize.space6 : JippickSize.space16,
        right: JippickSize.space6,
      ),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        border: Border(
          bottom: BorderSide(
            color: colors.borderSubtle,
            width: JippickSize.borderWidth1,
          ),
        ),
      ),
      child: Row(
        children: [
          if (isPage)
            IconButton(
              icon: JippickIcons.arrowLeft,
              label: Ko.back,
              onTap: onBack,
            ),
          if (isHome) ...[
            const LogoHorizontal(semanticLabel: Ko.appName),
            const SizedBox(width: JippickSize.space12),
            const Spacer(),
          ] else
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: JippickText.labelL.copyWith(color: colors.textPrimary),
                ),
              ),
            ),
          if (!isHome && showShare)
            IconButton(
              icon: JippickIcons.share,
              label: Ko.share,
              onTap: onShare,
            ),
          if (showMore)
            IconButton(icon: JippickIcons.more, label: Ko.more, onTap: onMore),
        ],
      ),
    );
  }
}
