import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../assets/jippick_assets.dart';
import '../../components/components.dart';
import '../../data/models/listing.dart';
import '../../data/providers.dart';
import '../../strings/ko.dart';
import '../common/listing_views.dart';
import '../common/screen_frame.dart';

/// 13 검색 · 매물 찾기 (결과 없음 29)
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  static const _deals = <DealType?>[null, DealType.monthly, DealType.jeonse];

  /// 끝에서 이만큼 남으면 다음 쪽을 미리 불러요.
  static const double _loadAhead = 480;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.extentAfter < _loadAhead) ref.read(listingSearchProvider.notifier).loadMore();
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(listingSearchProvider);
    final notifier = ref.read(listingSearchProvider.notifier);
    final home = ref.watch(homeFeedProvider).value;

    // 한 쪽이 화면을 다 채우지 못하면 스크롤할 수 없으니 바로 이어 불러요.
    ref.listen(listingSearchProvider, (_, next) {
      if (next.hasMore && !next.loading && !next.loadingMore && !next.failed) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _maybeLoadMore();
        });
      }
    });

    Button retryButton() => Button(
      label: Ko.retry,
      icon: JippickIcons.refresh,
      type: ButtonType.outline,
      size: ButtonSize.medium,
      onTap: notifier.retry,
    );

    return ScreenFrame(
      topBar: TopBar(type: TopBarType.page, title: Ko.searchTitle, onBack: () => context.pop()),
      body: ScreenBody(
        controller: _scroll,
        children: [
          SearchField(
            controller: _controller,
            placeholder: Ko.searchPlaceholder,
            clearLabel: Ko.searchClear,
            onChanged: (_) => notifier.setQuery(_controller.text),
          ),
          SegmentedControl(
            segments: const [Ko.dealAll, Ko.dealMonthly, Ko.dealJeonse],
            selected: _deals.indexOf(search.dealType),
            onSelect: (i) {
              notifier.setDealType(_deals[i]);
              if (_scroll.hasClients) _scroll.jumpTo(0);
            },
          ),
          if (search.items.isEmpty && search.loading)
            const ListingGridSkeleton()
          else if (search.items.isEmpty && search.failed)
            ErrorState(title: Ko.homeErrorTitle, description: Ko.networkErrorDescription, action: retryButton())
          else if (search.items.isEmpty)
            const EmptyState(
              illust: AssetImage(JippickImages.illustQuestion),
              title: Ko.searchEmptyTitle,
              description: Ko.searchEmptyDescription,
            )
          else ...[
            SectionHeader(
              location: search.query.isEmpty ? (home?.location ?? '') : Ko.searchResultOf(search.query),
              title: Ko.roomCount(search.total),
              count: search.dealType == DealType.jeonse ? Ko.sortDepositAsc : Ko.sortRentAsc,
            ),
            ListingGrid(listings: search.items),
            if (search.loadingMore)
              const ListingGridSkeleton()
            else if (search.failed)
              ErrorState(title: Ko.loadMoreErrorTitle, description: Ko.networkErrorDescription, action: retryButton()),
          ],
        ],
      ),
    );
  }
}
