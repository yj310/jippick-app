import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/components.dart';
import '../../data/providers.dart';
import '../../tokens/tokens.dart';

/// 화면의 틀. Top Bar와 Bottom CTA는 고정이고 그 사이의 Body만 스크롤해요.
///
/// Toast는 아래쪽 바(Bottom CTA 또는 Tab Bar) 바로 위 12에 떠요.
class ScreenFrame extends ConsumerWidget {
  const ScreenFrame({super.key, required this.topBar, required this.body, this.bottomCta, this.background});

  final TopBar topBar;
  final Widget body;
  final BottomCta? bottomCta;

  /// 기본은 bg/surface. 질문 노트는 bg/page.
  final Color? background;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final toast = (ModalRoute.of(context)?.isCurrent ?? true) ? ref.watch(toastProvider) : null;
    return ColoredBox(
      color: colors.bgSurface,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            topBar,
            Expanded(
              child: ColoredBox(
                color: background ?? colors.bgSurface,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    body,
                    Positioned(
                      left: JippickSize.layoutScreenMargin,
                      right: JippickSize.layoutScreenMargin,
                      bottom: JippickSize.space12,
                      child: AnimatedSwitcher(
                        duration: JippickMotion.motionDurationBase,
                        child: toast == null
                            ? const SizedBox.shrink()
                            : Toast(
                                key: ValueKey(toast.serial),
                                message: toast.text,
                                tone: switch (toast.kind) {
                                  ToastKind.neutral => ToastTone.neutral,
                                  ToastKind.success => ToastTone.success,
                                  ToastKind.danger => ToastTone.danger,
                                },
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ?bottomCta,
          ],
        ),
      ),
    );
  }
}

/// Body의 기본 스크롤. 좌우 여백은 16으로 고정이고 안쪽이 늘어나요.
class ScreenBody extends StatelessWidget {
  const ScreenBody({super.key, required this.children, this.gap = JippickSize.layoutSectionGap, this.controller});

  final List<Widget> children;

  /// 목록 끝에서 이어 불러올 때 스크롤 위치를 봐요.
  final ScrollController? controller;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: controller,
      padding: const EdgeInsets.all(JippickSize.layoutScreenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[if (i > 0) SizedBox(height: gap), child],
        ],
      ),
    );
  }
}
