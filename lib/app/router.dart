import 'package:go_router/go_router.dart';

import '../components/components.dart';
import '../screens/home/home_screen.dart';
import '../screens/shell/app_shell.dart';
import '../screens/shell/pending_screen.dart';
import '../strings/ko.dart';
import 'routes.dart';

/// 화면 이동 규칙. Figma 프로토타입 연결을 옮긴 거예요 (Specs 1. 화면과 이동).
GoRouter buildRouter({String initialLocation = Routes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          // 1 매물 탐색
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'search',
                    builder: (context, state) =>
                        const PendingScreen(title: Ko.tabListings),
                  ),
                  GoRoute(
                    path: 'listing/:id',
                    builder: (context, state) =>
                        const PendingScreen(title: Ko.listingDetailTitle),
                  ),
                ],
              ),
            ],
          ),
          // 2 방문 후보
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.candidates,
                builder: (context, state) => const PendingScreen(
                  title: Ko.tabCandidates,
                  type: TopBarType.root,
                ),
                routes: [
                  GoRoute(
                    path: 'compare',
                    builder: (context, state) =>
                        const PendingScreen(title: Ko.quickCompare),
                  ),
                ],
              ),
            ],
          ),
          // 3 질문 노트
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.questions,
                builder: (context, state) => const PendingScreen(
                  title: Ko.tabQuestions,
                  type: TopBarType.root,
                ),
              ),
            ],
          ),
          // 4 용어 사전
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.glossary,
                builder: (context, state) => const PendingScreen(
                  title: Ko.tabGlossary,
                  type: TopBarType.root,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
