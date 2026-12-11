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
  int _segment = 0;

  static const _deals = <DealType?>[null, DealType.monthly, DealType.jeonse];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text.trim();
    final results = ref.watch(searchProvider((query: query, dealType: _deals[_segment])));
    final home = ref.watch(homeFeedProvider).value;

    return ScreenFrame(
      topBar: TopBar(type: TopBarType.page, title: Ko.searchTitle, onBack: () => context.pop()),
      body: ScreenBody(
        children: [
          SearchField(
            controller: _controller,
            placeholder: Ko.searchPlaceholder,
            clearLabel: Ko.searchClear,
            onChanged: (_) => setState(() {}),
          ),
          SegmentedControl(
            segments: const [Ko.dealAll, Ko.dealMonthly, Ko.dealJeonse],
            selected: _segment,
            onSelect: (i) => setState(() => _segment = i),
          ),
          ...switch (results) {
            AsyncData(:final value) when value.isEmpty => [
              const EmptyState(
                illust: AssetImage(JippickImages.illustListingSearch),
                title: Ko.searchEmptyTitle,
                description: Ko.searchEmptyDescription,
              ),
            ],
            AsyncData(:final value) => [
              SectionHeader(
                location: query.isEmpty ? (home?.location ?? '') : Ko.searchResultOf(query),
                title: Ko.roomCount(value.length),
                count: Ko.sortRentAsc,
              ),
              ListingGrid(listings: value),
            ],
            AsyncError() => [
              ErrorState(
                title: Ko.homeErrorTitle,
                description: Ko.networkErrorDescription,
                action: Button(
                  label: Ko.retry,
                  icon: JippickIcons.refresh,
                  type: ButtonType.outline,
                  size: ButtonSize.medium,
                  onTap: () => ref.invalidate(searchProvider),
                ),
              ),
            ],
            _ => [const ListingGridSkeleton()],
          },
        ],
      ),
    );
  }
}
