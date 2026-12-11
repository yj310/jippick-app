import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../screens/candidates/candidates_screen.dart';
import '../screens/glossary/glossary_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/listing/listing_detail_screen.dart';
import '../screens/questions/questions_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/shell/app_shell.dart';
import '../tokens/tokens.dart';
import 'routes.dart';

/// 화면 이동 규칙. Figma 프로토타입 연결을 옮긴 거예요 (Specs 1. 화면과 이동).
///
/// 매물 상세와 후보 비교는 매물 탐색·방문 후보 두 탭 모두에 있어요. 연 탭 안에 쌓여서
/// 뒤로 가면 온 화면으로 돌아가요.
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
                  GoRoute(path: 'search', pageBuilder: (context, state) => _page(state, const SearchScreen())),
                  GoRoute(
                    path: 'listing/:id',
                    pageBuilder: (context, state) =>
                        _page(state, ListingDetailScreen(listingId: state.pathParameters['id']!)),
                  ),
                  GoRoute(path: 'compare', pageBuilder: (context, state) => _page(state, const CompareScreen())),
                ],
              ),
            ],
          ),
          // 2 방문 후보
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.candidates,
                builder: (context, state) => const CandidatesScreen(),
                routes: [
                  GoRoute(path: 'compare', pageBuilder: (context, state) => _page(state, const CompareScreen())),
                  GoRoute(
                    path: 'listing/:id',
                    pageBuilder: (context, state) =>
                        _page(state, ListingDetailScreen(listingId: state.pathParameters['id']!)),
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
                builder: (context, state) => const QuestionsScreen(),
                routes: [
                  GoRoute(path: 'visit', pageBuilder: (context, state) => _page(state, const VisitModeScreen())),
                ],
              ),
            ],
          ),
          // 4 용어 사전
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.glossary, builder: (context, state) => const GlossaryScreen())],
          ),
        ],
      ),
    ],
  );
}

/// 화면 전환은 200ms (Specs 5. 움직임과 고정되는 것).
CustomTransitionPage<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: JippickMotion.motionDurationBase,
    reverseTransitionDuration: JippickMotion.motionDurationBase,
    transitionsBuilder: (context, animation, _, child) => SlideTransition(
      position: Tween(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: JippickMotion.motionEasingStandard)),
      child: child,
    ),
  );
}
