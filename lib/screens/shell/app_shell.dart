import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../components/components.dart';

/// 네 탭을 감싸는 틀. Tab Bar는 고정이고 그 위의 화면만 바뀌어요.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final current = navigationShell.currentIndex;
    // 첫 탭이 아닌 곳에서 기기의 뒤로 가기를 누르면 앱이 닫히지 않고 매물 탐색으로 가요.
    return PopScope(
      canPop: current == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: Column(
        children: [
          Expanded(child: navigationShell),
          TabBar(
            active: current + 1,
            // 다른 탭으로 갈 때는 그 탭에서 보던 화면을 그대로 보여 주고,
            // 지금 탭을 다시 누르면 그 탭의 첫 화면으로 가요.
            onSelect: (tab) => navigationShell.goBranch(tab - 1, initialLocation: tab - 1 == current),
          ),
        ],
      ),
    );
  }
}
