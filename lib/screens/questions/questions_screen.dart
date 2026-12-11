import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../assets/jippick_assets.dart';
import '../../components/components.dart';
import '../../data/models/listing.dart';
import '../../data/models/question.dart';
import '../../data/providers.dart';
import '../../data/share_text.dart';
import '../../strings/ko.dart';
import '../../tokens/tokens.dart';
import '../common/screen_frame.dart';
import '../common/sheets.dart';
import 'question_views.dart';

/// 06 · 19 · 20 · 21 질문 노트 (빈 상태 08, 담은 뒤 24, 메모를 저장한 뒤 25)
class QuestionsScreen extends ConsumerStatefulWidget {
  const QuestionsScreen({super.key});

  @override
  ConsumerState<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends ConsumerState<QuestionsScreen> {
  /// 더보기 메뉴가 가리키는 질문. 마지막으로 만진 카드예요.
  String? _focusedId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final questions = ref.watch(questionsProvider);
    final listings = ref.watch(listingsProvider).value ?? const <Listing>[];
    final groups = groupByListing(questions, listings);
    final visible = [for (final (_, qs) in groups) ...qs];
    final done = visible.where((q) => q.asked).length;

    void share() => openShareSheet(context, ref, groups);
    void more(Question q) => openQuestionActions(context, ref, question: q, onShare: share);

    // 누르는 순간에 마지막으로 만진 질문을 찾아요. 없으면 첫 질문이에요.
    Question? focused() => visible.where((q) => q.id == _focusedId).firstOrNull ?? visible.firstOrNull;
    final topBar = TopBar(
      type: TopBarType.root,
      title: Ko.tabQuestions,
      showShare: true,
      onShare: visible.isEmpty ? null : share,
      onMore: visible.isEmpty ? null : () => more(focused()!),
    );

    if (visible.isEmpty) {
      return ScreenFrame(
        topBar: topBar,
        background: colors.bgPage,
        body: ScreenBody(
          gap: JippickSize.space12,
          children: [
            const PageHeading(title: Ko.tabQuestions),
            EmptyState(
              illust: const AssetImage(JippickImages.illustQuestion),
              title: Ko.questionsEmptyTitle,
              description: Ko.questionsEmptyDescription,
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

    // 아직 묻지도 적지도 않은 질문이 있으면 방문 모드로 이어져요 (19 · 24).
    final hasFresh = visible.any((q) => !q.asked && !q.hasAnswer);

    return ScreenFrame(
      topBar: topBar,
      background: colors.bgPage,
      body: ScreenBody(
        gap: JippickSize.space12,
        children: [
          const PageHeading(title: Ko.tabQuestions),
          ProgressCard(
            label: Ko.askedQuestions,
            done: done,
            total: visible.length,
            totalLabel: Ko.ofTotal(visible.length),
            semanticLabel: Ko.progressSemantics(done, visible.length),
          ),
          for (final (listing, qs) in groups) ...[
            Padding(
              padding: const EdgeInsets.only(top: JippickSize.space8),
              child: GroupHeader(name: listing.name, count: '${qs.length}'),
            ),
            for (final q in qs)
              Listener(
                onPointerDown: (_) => _focusedId = q.id,
                child: QuestionCardView(question: q, onLongPress: () => more(q)),
              ),
            Row(
              children: [
                Expanded(
                  child: Button(
                    label: Ko.addOwnQuestion,
                    icon: JippickIcons.plus,
                    type: ButtonType.outline,
                    size: ButtonSize.medium,
                    expand: true,
                    onTap: () => openAddQuestionSheet(context, ref, listing),
                  ),
                ),
                const SizedBox(width: JippickSize.space8),
                Expanded(
                  child: Button(
                    label: Ko.shareList,
                    icon: JippickIcons.share,
                    type: ButtonType.outline,
                    size: ButtonSize.medium,
                    expand: true,
                    onTap: share,
                  ),
                ),
              ],
            ),
          ],
          // Toast가 마지막 버튼을 가리지 않게 여유를 둬요.
          const SizedBox(height: JippickSize.space48),
        ],
      ),
      bottomCta: hasFresh
          ? BottomCta(
              primary: Button(label: Ko.startVisitMode, expand: true, onTap: () => context.push(Routes.visitMode)),
            )
          : null,
    );
  }
}

/// 23 방문 모드 — 질문을 하나씩 크게 보며 묻고 적어요.
class VisitModeScreen extends ConsumerStatefulWidget {
  const VisitModeScreen({super.key});

  @override
  ConsumerState<VisitModeScreen> createState() => _VisitModeScreenState();
}

class _VisitModeScreenState extends ConsumerState<VisitModeScreen> {
  /// 들어올 때 아직 묻지 않은 질문들. 순서와 개수는 그대로 둬요.
  late final List<String> _ids = _unasked();

  /// 질문 노트에 보이는 순서(집별)대로 물어요.
  List<String> _unasked() {
    final questions = ref.read(questionsProvider);
    final listings = ref.read(listingsProvider).value;
    final ordered = listings == null ? questions : [for (final (_, qs) in groupByListing(questions, listings)) ...qs];
    return [
      for (final q in ordered)
        if (!q.asked) q.id,
    ];
  }

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final questions = ref.watch(questionsProvider);
    final listings = ref.watch(listingsProvider).value ?? const <Listing>[];
    final current = _index < _ids.length ? questions.where((q) => q.id == _ids[_index]).firstOrNull : null;
    final topBar = TopBar(type: TopBarType.page, title: Ko.visitModeTitle, onBack: () => context.pop());

    if (current == null) {
      // 물어볼 질문이 없으면 질문 노트로 돌아가요.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && context.canPop()) context.pop();
      });
      return ScreenFrame(topBar: topBar, background: colors.bgPage, body: const SizedBox.shrink());
    }
    final listing = listings.where((l) => l.id == current.listingId).firstOrNull;
    final inHouse = questions.where((q) => q.listingId == current.listingId).length;

    return ScreenFrame(
      topBar: topBar,
      background: colors.bgPage,
      body: ScreenBody(
        gap: JippickSize.space12,
        children: [
          PageHeading(title: Ko.visitModeHeading, description: Ko.visitModeProgress(_index + 1, _ids.length)),
          if (listing != null)
            Padding(
              padding: const EdgeInsets.only(top: JippickSize.space8),
              child: GroupHeader(name: listing.name, count: '$inHouse'),
            ),
          // 다음 질문은 옆에서 밀려 들어와요.
          AnimatedSwitcher(
            duration: JippickMotion.motionDurationBase,
            switchInCurve: JippickMotion.motionEasingStandard,
            layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [?current]),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(begin: const Offset(0.12, 0), end: Offset.zero).animate(animation),
                child: child,
              ),
            ),
            child: QuestionCardView(key: ValueKey(current.id), question: current, size: QuestionCardSize.large),
          ),
          const SizedBox(height: JippickSize.space48),
        ],
      ),
      bottomCta: BottomCta(
        secondary: Button(
          label: Ko.writeAnswer,
          type: ButtonType.outline,
          onTap: () => openAnswerMemoSheet(context, ref, current),
        ),
        primary: Button(
          label: Ko.stateDone,
          expand: true,
          onTap: () {
            ref.read(questionsProvider.notifier).markAsked(current.id);
            if (_index + 1 < _ids.length) {
              setState(() => _index++);
            } else {
              // 마지막 질문이면 빈 화면을 거치지 않고 바로 질문 노트로 돌아가요.
              ref.read(toastProvider.notifier).show(Ko.toastAllAsked, kind: ToastKind.success);
              context.pop();
            }
          },
        ),
      ),
    );
  }
}
