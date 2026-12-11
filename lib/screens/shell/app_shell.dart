import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../components/components.dart';

/// 네 탭을 감싸는 틀. Tab Bar는 고정이고 그 위의 화면만 바뀌어요.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: navigationShell),
        TabBar(
          active: navigationShell.currentIndex + 1,
          // 탭 바는 어느 화면에서나 그 탭의 첫 화면으로 가요.
          onSelect: (tab) =>
              navigationShell.goBranch(tab - 1, initialLocation: true),
        ),
      ],
    );
  }
}
