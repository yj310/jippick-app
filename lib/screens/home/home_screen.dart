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

enum _HomeFilter { all, rentUnder50, saved }

/// 01 홈 · 매물 탐색 (로딩 09, 오류 10)
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  _HomeFilter _filter = _HomeFilter.all;

  static const _rentLimitWon = 500000;

  /// 홈에는 여기까지만 보여 주고, 나머지는 매물 찾기에서 이어 봐요.
  static const _previewCount = 6;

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
    final all = value?.listings ?? const <Listing>[];
    final listings = switch (_filter) {
      _HomeFilter.all => all,
      _HomeFilter.rentUnder50 => all.where((l) => !l.isJeonse && l.rentWon <= _rentLimitWon).toList(),
      _HomeFilter.saved => all.where((l) => saved.contains(l.id)).toList(),
    };
    final preview = listings.take(_previewCount).toList();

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
                onTap: () => saved.length >= 2 ? context.push(Routes.homeCompare) : context.go(Routes.candidates),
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
                // 탭을 옮기지 않고 이 목록에서 바로 걸러요.
                FilterChip(
                  label: Ko.filterSaved,
                  selected: _filter == _HomeFilter.saved,
                  onTap: () => setState(() => _filter = _HomeFilter.saved),
                ),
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
          else if (listings.isEmpty && _filter == _HomeFilter.saved)
            const EmptyState(
              illust: AssetImage(JippickImages.illustQuestion),
              title: Ko.candidatesEmptyTitle,
              description: Ko.candidatesEmptyDescription,
            )
          else ...[
            ListingGrid(listings: preview),
            if (listings.length > preview.length)
              Button(
                label: Ko.seeMoreListings,
                type: ButtonType.outline,
                size: ButtonSize.medium,
                expand: true,
                onTap: () => context.push(Routes.search),
              ),
          ],
        ],
      ),
    );
  }

  /// 불러오기 전에도 제목 자리는 채워 둬요 (09 · 10).
  static const _fallbackLocation = '서울 동작구 상도동';
  static const _fallbackTitle = '숭실대 근처 원룸';
}
