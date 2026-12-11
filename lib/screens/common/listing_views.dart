import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../components/components.dart';
import '../../data/models/listing.dart';
import '../../data/money.dart';
import '../../data/providers.dart';
import '../../strings/ko.dart';
import '../../tokens/tokens.dart';

/// 기재 상태에 맞는 칩. 세 칩은 서로 다른 칩이에요.
StatusChip statusChipFor(ListedStatus status) => switch (status) {
  ListedStatus.listed => const StatusChip(label: Ko.statusListed, tone: StatusChipTone.neutral),
  ListedStatus.notListed => const StatusChip(label: Ko.statusNotListed, tone: StatusChipTone.empty),
  ListedStatus.needsCheck => const StatusChip(label: Ko.statusNeedsCheck, tone: StatusChipTone.caution),
};

String statusLabel(ListedStatus status) => switch (status) {
  ListedStatus.listed => Ko.statusListed,
  ListedStatus.notListed => Ko.statusNotListed,
  ListedStatus.needsCheck => Ko.statusNeedsCheck,
};

String photoTagLabel(PhotoKind kind) => switch (kind) {
  PhotoKind.interior => Ko.photoInterior,
  PhotoKind.floorPlan => Ko.photoFloorPlan,
};

/// 카드의 큰 글씨. 월세는 월세, 전세는 보증금을 적어요.
String listingPrice(Listing l) => l.isJeonse ? Ko.jeonse(formatWon(l.depositWon)) : Ko.rent(formatWon(l.rentWon));

/// 매물 카드 2열. 폭이 달라져도 두 칸을 유지해요.
class ListingGrid extends ConsumerWidget {
  const ListingGrid({super.key, required this.listings});

  final List<Listing> listings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedListingsProvider);

    Widget card(Listing l) {
      final isSaved = saved.contains(l.id);
      return ListingCard(
        photo: AssetImage(l.photo),
        photoTag: photoTagLabel(l.photoKind),
        checkpoint: Ko.checkpointCount(l.checkpoints.length),
        price: listingPrice(l),
        name: l.name,
        meta: l.isJeonse
            ? Ko.listingMetaJeonse(maintenance: formatWon(l.maintenanceWon))
            : Ko.listingMeta(deposit: formatWon(l.depositWon), maintenance: formatWon(l.maintenanceWon)),
        walk: Ko.walk(l.school, l.walkMinutes),
        saved: isSaved,
        saveLabel: isSaved ? Ko.unsave : Ko.saveToCandidates,
        // 지금 탭 안에서 열어요.
        onTap: () => context.push(Routes.listingFrom(GoRouterState.of(context).uri.path, l.id)),
        onSaveTap: () => ref.read(savedListingsProvider.notifier).toggle(l.id),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < listings.length; i += 2) ...[
          if (i > 0) const SizedBox(height: JippickSize.layoutSectionGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: card(listings[i])),
              const SizedBox(width: JippickSize.space12),
              Expanded(child: i + 1 < listings.length ? card(listings[i + 1]) : const SizedBox.shrink()),
            ],
          ),
        ],
      ],
    );
  }
}

/// 불러오는 동안의 매물 카드 두 칸.
class ListingGridSkeleton extends StatelessWidget {
  const ListingGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Skeleton(type: SkeletonType.card)),
        SizedBox(width: JippickSize.space12),
        Expanded(child: Skeleton(type: SkeletonType.card)),
      ],
    );
  }
}
