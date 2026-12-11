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
import '../common/listing_views.dart';
import '../common/screen_frame.dart';

/// 방문 후보에 담은 집. 저장한 순서가 아니라 매물 목록 순서예요.
List<Listing> savedListingsOf(List<Listing> all, Set<String> saved) => [
  for (final l in all)
    if (saved.contains(l.id)) l,
];

/// 14 방문 후보 (빈 상태 28)
class CandidatesScreen extends ConsumerWidget {
  const CandidatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(listingsProvider);
    final saved = ref.watch(savedListingsProvider);
    const topBar = TopBar(type: TopBarType.root, title: Ko.tabCandidates, showMore: false);

    return switch (all) {
      AsyncData(:final value) => () {
        final listings = savedListingsOf(value, saved);
        if (listings.isEmpty) {
          return ScreenFrame(
            topBar: topBar,
            body: ScreenBody(
              children: [
                const PageHeading(title: Ko.tabCandidates),
                EmptyState(
                  illust: const AssetImage(JippickImages.illustQuestion),
                  title: Ko.candidatesEmptyTitle,
                  description: Ko.candidatesEmptyDescription,
                  action: Button(
                    label: Ko.goToListings,
                    type: ButtonType.outline,
                    size: ButtonSize.medium,
                    onTap: () => context.go(Routes.home),
                  ),
                ),
              ],
            ),
          );
        }
        final canCompare = listings.length >= 2;
        return ScreenFrame(
          topBar: topBar,
          body: ScreenBody(
            children: [
              PageHeading(
                title: Ko.candidatesTitle(listings.length),
                description: canCompare ? Ko.candidatesDescription : Ko.candidatesOneDescription,
              ),
              ListingGrid(listings: listings),
            ],
          ),
          bottomCta: BottomCta(
            primary: Button(
              label: Ko.compareTwo,
              icon: JippickIcons.compare,
              expand: true,
              onTap: canCompare ? () => context.go(Routes.compare) : null,
            ),
          ),
        );
      }(),
      AsyncError() => ScreenFrame(
        topBar: topBar,
        body: ScreenBody(
          children: [
            ErrorState(
              title: Ko.homeErrorTitle,
              description: Ko.networkErrorDescription,
              action: Button(
                label: Ko.retry,
                icon: JippickIcons.refresh,
                type: ButtonType.outline,
                size: ButtonSize.medium,
                onTap: () => ref.invalidate(listingsProvider),
              ),
            ),
          ],
        ),
      ),
      _ => const ScreenFrame(
        topBar: topBar,
        body: ScreenBody(children: [ListingGridSkeleton()]),
      ),
    };
  }
}

/// 05 후보 비교
class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(listingsProvider).value ?? const <Listing>[];
    final listings = savedListingsOf(all, ref.watch(savedListingsProvider));
    final pair = comparePairOf(listings, ref.watch(comparePairProvider));
    final questions = ref.watch(questionsProvider);
    final topBar = TopBar(
      type: TopBarType.page,
      title: Ko.compareTitle,
      // 온 화면으로 돌아가요. 바로 이 화면으로 들어왔으면 방문 후보로 가요.
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.candidates),
    );

    if (listings.length < 2) {
      // 비교할 두 집이 없으면 방문 후보로 돌아가요.
      return ScreenFrame(
        topBar: topBar,
        body: const ScreenBody(
          children: [PageHeading(title: Ko.compareHeading, description: Ko.candidatesOneDescription)],
        ),
      );
    }
    final a = pair[0], b = pair[1];

    Widget cell(ListedValue v) => v.text != null ? CompareRow.text(context, v.text!) : statusChipFor(v.status!);
    Widget money(int won) => CompareRow.text(context, formatWon(won));
    // 전세는 월세가 없어요. 0을 적지 않아요.
    Widget rent(Listing l) => l.isJeonse ? CompareRow.text(context, Ko.dealJeonse) : money(l.rentWon);
    Widget count(Listing l) => CountBadge(label: Ko.count(questions.where((q) => q.listingId == l.id).length));

    return ScreenFrame(
      topBar: topBar,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(JippickSize.layoutScreenMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: JippickSize.space16),
              child: PageHeading(title: Ko.compareHeading, description: Ko.compareDescription),
            ),
            // 후보가 셋 이상이면 나란히 볼 두 집을 골라요.
            if (listings.length > 2)
              Padding(
                padding: const EdgeInsets.only(bottom: JippickSize.space16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (i, l) in listings.indexed) ...[
                        if (i > 0) const SizedBox(width: JippickSize.space6),
                        FilterChip(
                          label: l.building,
                          selected: pair.contains(l),
                          onTap: () {
                            final notifier = ref.read(comparePairProvider.notifier);
                            // 지금 보이는 두 집을 먼저 기억해 두고, 새로 고른 집을 넣어요.
                            for (final p in pair) {
                              notifier.include(p.id);
                            }
                            notifier.include(l.id);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            CompareHeader(
              label: Ko.compareItem,
              aPhoto: AssetImage(a.photo),
              bPhoto: AssetImage(b.photo),
              aLabel: a.building,
              bLabel: b.building,
            ),
            CompareRow(label: Ko.deposit, a: money(a.depositWon), b: money(b.depositWon)),
            CompareRow(label: Ko.monthlyRent, a: rent(a), b: rent(b)),
            CompareRow(label: Ko.maintenance, a: money(a.maintenanceWon), b: money(b.maintenanceWon)),
            CompareRow(label: Ko.included, a: cell(a.included), b: cell(b.included)),
            CompareRow(label: Ko.loan, a: cell(a.loan), b: cell(b.loan)),
            CompareRow(label: Ko.visitQuestions, a: count(a), b: count(b)),
            const Padding(
              padding: EdgeInsets.only(top: JippickSize.space16),
              child: InlineNotice(text: Ko.compareNotice),
            ),
          ],
        ),
      ),
      bottomCta: BottomCta(
        primary: Button(
          label: Ko.openQuestions,
          icon: JippickIcons.question,
          expand: true,
          onTap: () => context.go(Routes.questions),
        ),
      ),
    );
  }
}
