import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../assets/jippick_assets.dart';
import '../../components/components.dart';
import '../../data/models/listing.dart';
import '../../data/providers.dart';
import '../../strings/ko.dart';
import '../../tokens/tokens.dart';
import '../common/listing_views.dart';
import '../common/screen_frame.dart';

enum _HomeFilter { all, rentUnder50 }

/// 01 홈 · 매물 탐색 (로딩 09, 오류 10)
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  _HomeFilter _filter = _HomeFilter.all;

  static const _rentLimitWon = 500000;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final feed = ref.watch(homeFeedProvider);
    final saved = ref.watch(savedListingsProvider);

    ref.listen(homeFeedProvider, (_, next) {
      // 홈이 맨 위에 보일 때만 알려요.
      if (next.hasError && !next.isLoading && (ModalRoute.of(context)?.isCurrent ?? true)) {
        ref.read(toastProvider.notifier).show(Ko.toastDisconnected, kind: ToastKind.danger);
      }
    });

    final value = feed.value;
    final loading = feed.isLoading;
    final failed = feed.hasError && !loading;
    final listings = switch (_filter) {
      _HomeFilter.all => value?.listings ?? const <Listing>[],
      _HomeFilter.rentUnder50 =>
        (value?.listings ?? const <Listing>[]).where((l) => l.rentWon <= _rentLimitWon).toList(),
    };

    return ScreenFrame(
      // 홈의 더보기는 Figma에 연결된 동작이 없어요.
      topBar: const TopBar(type: TopBarType.home),
      body: ScreenBody(
        children: [
          if (loading)
            const Skeleton(type: SkeletonType.block, height: CheckpointBanner.minHeight)
          else if (value != null)
            CheckpointBanner(
              title: Ko.bannerTitle(value.featured.building, value.featured.checkpoints.length),
              action: Ko.bannerAction({for (final c in value.featured.checkpoints) c.termName}),
              onTap: () => context.push(Routes.listing(value.featured.id)),
            ),
          QuickMenu(
            items: [
              QuickMenuItem(
                illust: const AssetImage(JippickImages.illustListingSearch),
                label: Ko.quickListings,
                onTap: () => context.push(Routes.search),
              ),
              QuickMenuItem(
                illust: const AssetImage(JippickImages.illustCompare),
                label: Ko.quickCompare,
                // 비교할 두 집이 없으면 방문 후보에서 먼저 골라요.
                onTap: () => context.go(saved.length >= 2 ? Routes.compare : Routes.candidates),
              ),
              QuickMenuItem(
                illust: const AssetImage(JippickImages.illustQuestion),
                label: Ko.quickQuestions,
                onTap: () => context.go(Routes.questions),
              ),
              // 방문 기록은 Figma에 연결된 화면이 없어요.
              const QuickMenuItem(
                illust: AssetImage(JippickImages.illustVisitLog),
                label: Ko.quickVisitLog,
                onTap: null,
              ),
            ],
          ),
          Container(height: JippickSize.borderWidth1, color: colors.borderSubtle),
          SectionHeader(
            location: value?.location ?? _fallbackLocation,
            title: value?.title ?? _fallbackTitle,
            count: loading ? Ko.loadingCount : (failed ? '' : Ko.listingCount(listings.length)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: Ko.filterAll,
                  selected: _filter == _HomeFilter.all,
                  onTap: () => setState(() => _filter = _HomeFilter.all),
                ),
                const SizedBox(width: JippickSize.space6),
                FilterChip(
                  label: Ko.filterRentUnder50,
                  selected: _filter == _HomeFilter.rentUnder50,
                  onTap: () => setState(() => _filter = _HomeFilter.rentUnder50),
                ),
                const SizedBox(width: JippickSize.space6),
                // 저장한 후보는 필터가 아니라 방문 후보 탭으로 가요 (프로토타입 연결).
                FilterChip(label: Ko.filterSaved, selected: false, onTap: () => context.go(Routes.candidates)),
              ],
            ),
          ),
          if (loading)
            const ListingGridSkeleton()
          else if (failed)
            ErrorState(
              title: Ko.homeErrorTitle,
              description: Ko.networkErrorDescription,
              action: Button(
                label: Ko.retry,
                icon: JippickIcons.refresh,
                type: ButtonType.outline,
                size: ButtonSize.medium,
                onTap: () => ref.invalidate(homeFeedProvider),
              ),
            )
          else
            ListingGrid(listings: listings),
        ],
      ),
    );
  }

  /// 불러오기 전에도 제목 자리는 채워 둬요 (09 · 10).
  static const _fallbackLocation = '서울 동작구 상도동';
  static const _fallbackTitle = '숭실대 근처 원룸';
}
