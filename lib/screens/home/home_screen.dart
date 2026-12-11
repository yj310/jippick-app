import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../assets/jippick_assets.dart';
import '../../components/components.dart';
import '../../data/models/listing.dart';
import '../../data/money.dart';
import '../../data/providers.dart';
import '../../strings/ko.dart';
import '../../tokens/tokens.dart';

enum _HomeFilter { all, rentUnder50 }

/// 01 홈 · 매물 탐색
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

    return ColoredBox(
      color: colors.bgSurface,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 홈의 더보기는 Figma에 연결된 동작이 없어요.
            const TopBar(type: TopBarType.home),
            Expanded(
              // TODO(2차): 09 로딩(Skeleton), 10 오류(Error State)를 읽고 채워요.
              child: switch (feed) {
                AsyncData(:final value) => _Body(
                  feed: value,
                  filter: _filter,
                  rentLimitWon: _rentLimitWon,
                  onFilter: (f) => setState(() => _filter = f),
                ),
                _ => const SizedBox.shrink(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.feed,
    required this.filter,
    required this.rentLimitWon,
    required this.onFilter,
  });

  final HomeFeed feed;
  final _HomeFilter filter;
  final int rentLimitWon;
  final ValueChanged<_HomeFilter> onFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final saved = ref.watch(savedListingsProvider);
    final featured = feed.featured;
    final listings = switch (filter) {
      _HomeFilter.all => feed.listings,
      _HomeFilter.rentUnder50 =>
        feed.listings.where((l) => l.rentWon <= rentLimitWon).toList(),
    };

    const gap = SizedBox(height: JippickSize.layoutSectionGap);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(JippickSize.layoutScreenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckpointBanner(
            title: Ko.bannerTitle(
              featured.building,
              featured.checkpoints.length,
            ),
            action: Ko.bannerAction(featured.checkpoints.map((c) => c.title)),
            onTap: () => context.push(Routes.listing(featured.id)),
          ),
          gap,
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
                onTap: () => context.go(Routes.compare),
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
          gap,
          Container(
            height: JippickSize.borderWidth1,
            color: colors.borderSubtle,
          ),
          gap,
          SectionHeader(
            location: feed.location,
            title: feed.title,
            count: Ko.listingCount(listings.length),
          ),
          gap,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: Ko.filterAll,
                  selected: filter == _HomeFilter.all,
                  onTap: () => onFilter(_HomeFilter.all),
                ),
                const SizedBox(width: JippickSize.space6),
                FilterChip(
                  label: Ko.filterRentUnder50,
                  selected: filter == _HomeFilter.rentUnder50,
                  onTap: () => onFilter(_HomeFilter.rentUnder50),
                ),
                const SizedBox(width: JippickSize.space6),
                // 저장한 후보는 필터가 아니라 방문 후보 탭으로 가요 (프로토타입 연결).
                FilterChip(
                  label: Ko.filterSaved,
                  selected: false,
                  onTap: () => context.go(Routes.candidates),
                ),
              ],
            ),
          ),
          gap,
          _ListingGrid(
            listings: listings,
            saved: saved,
            onOpen: (l) => context.push(Routes.listing(l.id)),
            onToggleSave: (l) =>
                ref.read(savedListingsProvider.notifier).toggle(l.id),
          ),
        ],
      ),
    );
  }
}

/// 매물 카드 2열. 폭이 달라져도 두 칸을 유지해요.
class _ListingGrid extends StatelessWidget {
  const _ListingGrid({
    required this.listings,
    required this.saved,
    required this.onOpen,
    required this.onToggleSave,
  });

  final List<Listing> listings;
  final Set<String> saved;
  final ValueChanged<Listing> onOpen;
  final ValueChanged<Listing> onToggleSave;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < listings.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: JippickSize.layoutSectionGap));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _card(listings[i])),
            const SizedBox(width: JippickSize.space12),
            Expanded(
              child: i + 1 < listings.length
                  ? _card(listings[i + 1])
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _card(Listing l) {
    final isSaved = saved.contains(l.id);
    return ListingCard(
      photo: AssetImage(l.photo),
      photoTag: switch (l.photoKind) {
        PhotoKind.interior => Ko.photoInterior,
        PhotoKind.floorPlan => Ko.photoFloorPlan,
      },
      checkpoint: Ko.checkpointCount(l.checkpoints.length),
      price: Ko.rent(formatWon(l.rentWon)),
      name: l.name,
      meta: Ko.listingMeta(
        deposit: formatWon(l.depositWon),
        maintenance: formatWon(l.maintenanceWon),
      ),
      walk: Ko.walk(l.school, l.walkMinutes),
      saved: isSaved,
      saveLabel: isSaved ? Ko.unsave : Ko.saveToCandidates,
      onTap: () => onOpen(l),
      onSaveTap: () => onToggleSave(l),
    );
  }
}
