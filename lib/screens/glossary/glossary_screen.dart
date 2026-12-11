import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../assets/jippick_assets.dart';
import '../../components/components.dart';
import '../../data/models/term.dart';
import '../../data/providers.dart';
import '../../strings/ko.dart';
import '../../tokens/tokens.dart';
import '../common/screen_frame.dart';
import '../common/sheets.dart';

/// 22 용어 사전 (분류 30 권리 · 31 계약)
class GlossaryScreen extends ConsumerStatefulWidget {
  const GlossaryScreen({super.key});

  @override
  ConsumerState<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends ConsumerState<GlossaryScreen> {
  final _controller = TextEditingController();
  int _segment = 0;

  static const _categories = [TermCategory.money, TermCategory.rights, TermCategory.contract];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _open(Term term) async {
    // 용어 사전에는 집이 없어서, 가장 최근에 본 집(없으면 홈 배너의 집)에 질문을 담아요.
    final listingId = ref.read(lastViewedListingProvider) ?? (await ref.read(homeFeedProvider.future)).featured.id;
    if (!mounted) return;
    final before = ref.read(questionsProvider).length;
    await openTermSheet(context, ref, term: term, listingId: listingId);
    if (mounted && ref.read(questionsProvider).length > before) {
      ref.read(toastProvider.notifier).show(Ko.toastQuestionAdded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final terms = ref.watch(termsProvider);
    final query = _controller.text.trim();

    return ScreenFrame(
      topBar: const TopBar(type: TopBarType.root, title: Ko.tabGlossary, showMore: false),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(JippickSize.layoutScreenMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PageHeading(title: Ko.glossaryHeading, description: Ko.glossaryDescription),
                  const SizedBox(height: JippickSize.layoutSectionGap),
                  SearchField(
                    controller: _controller,
                    placeholder: Ko.glossaryPlaceholder,
                    clearLabel: Ko.searchClear,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: JippickSize.layoutSectionGap),
                  SegmentedControl(
                    segments: const [Ko.categoryMoney, Ko.categoryRights, Ko.categoryContract],
                    selected: _segment,
                    onSelect: (i) => setState(() => _segment = i),
                  ),
                ],
              ),
            ),
            ...switch (terms) {
              AsyncData(:final value) => () {
                // 찾는 중에는 분류와 상관없이 이름으로 찾아요.
                final shown = query.isEmpty
                    ? value.where((t) => t.category == _categories[_segment]).toList()
                    : value.where((t) => t.name.contains(query)).toList();
                if (shown.isEmpty) {
                  return const [
                    EmptyState(
                      illust: AssetImage(JippickImages.illustQuestion),
                      title: Ko.glossaryEmptyTitle,
                      description: Ko.glossaryEmptyDescription,
                    ),
                  ];
                }
                return [
                  for (final (i, term) in shown.indexed) ...[
                    if (i > 0) const Divider(type: DividerType.inset),
                    ListItem(label: term.name, description: term.summary, onTap: () => _open(term)),
                  ],
                ];
              }(),
              AsyncError() => [
                ErrorState(
                  title: Ko.glossaryErrorTitle,
                  description: Ko.networkErrorDescription,
                  action: Button(
                    label: Ko.retry,
                    icon: JippickIcons.refresh,
                    type: ButtonType.outline,
                    size: ButtonSize.medium,
                    onTap: () => ref.invalidate(termsProvider),
                  ),
                ),
              ],
              _ => [
                for (var i = 0; i < 4; i++)
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: JippickSize.layoutScreenMargin,
                      vertical: JippickSize.space12,
                    ),
                    child: Skeleton(type: SkeletonType.block, height: JippickSize.space40),
                  ),
              ],
            },
          ],
        ),
      ),
    );
  }
}
