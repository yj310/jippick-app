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
import '../common/listing_views.dart';
import '../common/screen_frame.dart';
import '../common/sheets.dart';

/// 02 · 18 매물 상세 (질문을 담은 뒤 04, 로딩 26, 오류 27, 긴 텍스트 11)
class ListingDetailScreen extends ConsumerStatefulWidget {
  const ListingDetailScreen({super.key, required this.listingId});

  final String listingId;

  @override
  ConsumerState<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends ConsumerState<ListingDetailScreen> {
  static const double _heroHeight = 134;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(lastViewedListingProvider.notifier).set(widget.listingId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final listing = ref.watch(listingProvider(widget.listingId));
    final questionCount = ref.watch(questionsProvider).where((q) => q.listingId == widget.listingId).length;
    final saved = ref.watch(savedListingsProvider).contains(widget.listingId);
    final topBar = TopBar(type: TopBarType.page, title: Ko.listingDetailTitle, onBack: () => context.pop());

    return switch (listing) {
      AsyncData(:final value) => ScreenFrame(
        topBar: topBar,
        body: _Body(listing: value, questionCount: questionCount, heroHeight: _heroHeight),
        bottomCta: BottomCta(
          // 담아 둔 집이거나 질문을 담은 뒤에는 비교로 이어져요 (04).
          primary: saved || questionCount > 0
              ? Button(
                  label: Ko.goCompare,
                  icon: JippickIcons.compare,
                  expand: true,
                  onTap: () {
                    ref.read(savedListingsProvider.notifier).save(value.id);
                    ref.read(comparePairProvider.notifier).include(value.id);
                    // 비교는 지금 탭 안에서 열어서, 뒤로 가면 이 집으로 돌아와요.
                    if (ref.read(savedListingsProvider).length >= 2) {
                      context.push(Routes.compareFrom(GoRouterState.of(context).uri.path));
                    } else {
                      context.go(Routes.candidates);
                    }
                  },
                )
              : Button(
                  label: Ko.saveToCandidates,
                  icon: JippickIcons.bookmark,
                  expand: true,
                  // 저장한 뒤에도 이 화면에 머물러요. 버튼이 "후보 비교하기"로 바뀌어요.
                  onTap: () {
                    ref.read(savedListingsProvider.notifier).save(value.id);
                    ref.read(toastProvider.notifier).show(Ko.toastSaved, kind: ToastKind.success);
                  },
                ),
        ),
      ),
      AsyncError() => ScreenFrame(
        topBar: topBar,
        body: ScreenBody(
          children: [
            ErrorState(
              title: Ko.detailErrorTitle,
              description: Ko.networkErrorDescription,
              action: Button(
                label: Ko.retry,
                icon: JippickIcons.refresh,
                type: ButtonType.outline,
                size: ButtonSize.medium,
                onTap: () => ref.invalidate(listingProvider(widget.listingId)),
              ),
            ),
          ],
        ),
      ),
      _ => ScreenFrame(
        topBar: topBar,
        body: const _Loading(heroHeight: _heroHeight),
        bottomCta: const BottomCta(
          primary: Button(label: Ko.saveToCandidates, icon: JippickIcons.bookmark, expand: true, onTap: null),
        ),
      ),
    };
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.listing, required this.questionCount, required this.heroHeight});

  final Listing listing;
  final int questionCount;
  final double heroHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final terms = ref.watch(termsProvider).value ?? const [];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: heroHeight,
            color: colors.bgMuted,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image(image: AssetImage(listing.heroPhoto), fit: BoxFit.cover, excludeFromSemantics: true),
                Positioned(
                  left: JippickSize.layoutScreenMargin,
                  bottom: JippickSize.space8,
                  child: PhotoTag(label: photoTagLabel(listing.photoKind)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(JippickSize.layoutScreenMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: JippickSize.space4,
                  runSpacing: JippickSize.space2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _Meta(icon: JippickIcons.pin, text: listing.address),
                    Text('·', style: JippickText.caption.copyWith(color: colors.textTertiary)),
                    _Meta(icon: JippickIcons.walk, text: Ko.walk(listing.school, listing.walkMinutes)),
                  ],
                ),
                const SizedBox(height: JippickSize.space4),
                Semantics(
                  header: true,
                  child: Text(listing.name, style: JippickText.titleXL.copyWith(color: colors.textPrimary)),
                ),
                const SizedBox(height: JippickSize.space12),
                SectionTitle(title: Ko.checkpointsTitle, count: '${listing.checkpoints.length}'),
                const SizedBox(height: JippickSize.space12),
                CheckpointList(
                  items: [
                    for (final (i, c) in listing.checkpoints.indexed)
                      CheckpointItem(
                        number: '${i + 1}'.padLeft(2, '0'),
                        title: c.title,
                        status: statusChipFor(c.status),
                        description: c.description,
                        linkLabel: Ko.seeMeaning,
                        semanticLabel: '${c.title}, ${statusLabel(c.status)}',
                        linkSemanticLabel: Ko.seeMeaningOf(c.title),
                        divider: i < listing.checkpoints.length - 1,
                        onTap: () {
                          final term = terms.where((t) => t.id == c.termId).firstOrNull;
                          if (term != null) openTermSheet(context, ref, term: term, listingId: listing.id);
                        },
                      ),
                  ],
                ),
                if (questionCount > 0) ...[
                  const SizedBox(height: JippickSize.space12),
                  InlineNotice(text: Ko.questionsAddedNotice(questionCount), tone: InlineNoticeTone.brand),
                ],
                const SizedBox(height: JippickSize.space12),
                const Padding(
                  padding: EdgeInsets.only(top: JippickSize.space8),
                  child: SectionTitle(
                    title: Ko.costTitle,
                    status: StatusChip(label: Ko.statusListed, tone: StatusChipTone.neutral),
                  ),
                ),
                const SizedBox(height: JippickSize.space12),
                CostSummary(
                  items: [
                    (Ko.deposit, formatWon(listing.depositWon)),
                    // 전세는 월세가 없어요. 0을 적지 않고 칸을 빼요.
                    if (!listing.isJeonse) (Ko.monthlyRent, formatWon(listing.rentWon)),
                    (Ko.maintenance, formatWon(listing.maintenanceWon)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final JippickIcons icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LineIcon(icon, size: JippickSize.iconSize16, color: colors.iconSecondary),
        const SizedBox(width: JippickSize.space4),
        Flexible(
          child: Text(text, style: JippickText.caption.copyWith(color: colors.textSecondary)),
        ),
      ],
    );
  }
}

/// 26 로딩 · 매물 상세
class _Loading extends StatelessWidget {
  const _Loading({required this.heroHeight});

  final double heroHeight;

  /// 줄의 폭과 높이 (Figma 140×12, 230×24, 120×12).
  static const double _metaWidth = 140;
  static const double _titleWidth = 230;
  static const double _sectionWidth = 120;
  static const double _checkpointsHeight = 150;
  static const double _costHeight = 72;

  @override
  Widget build(BuildContext context) {
    Widget line(double width, [double? height]) => Align(
      alignment: Alignment.centerLeft,
      child: Skeleton(type: SkeletonType.line, width: width, height: height),
    );
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: heroHeight, color: context.colors.bgMuted),
          Padding(
            padding: const EdgeInsets.all(JippickSize.layoutScreenMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                line(_metaWidth),
                const SizedBox(height: JippickSize.space12),
                line(_titleWidth, JippickSize.space24),
                const SizedBox(height: JippickSize.space12),
                line(_sectionWidth),
                const SizedBox(height: JippickSize.space12),
                const Skeleton(type: SkeletonType.block, height: _checkpointsHeight),
                const SizedBox(height: JippickSize.space12),
                line(_sectionWidth),
                const SizedBox(height: JippickSize.space12),
                const Skeleton(type: SkeletonType.block, height: _costHeight),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
