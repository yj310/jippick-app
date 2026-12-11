import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jippick_app/assets/jippick_assets.dart';
import 'package:jippick_app/components/components.dart';
import 'package:jippick_app/tokens/tokens.dart';

import '../helpers/pump.dart';

void main() {
  const light = JippickColors.light;
  setUpAll(loadPretendard);

  BoxDecoration box(WidgetTester tester, Finder finder) {
    final w = tester.widget(finder.first);
    return (w is AnimatedContainer ? w.decoration : (w as Container).decoration)! as BoxDecoration;
  }

  group('Button', () {
    for (final (type, bg, fg) in [
      (ButtonType.primary, light.bgBrand, light.textOnBrand),
      (ButtonType.secondary, light.bgInverse, light.textInverse),
      (ButtonType.outline, light.bgElevated, light.textPrimary),
      (ButtonType.danger, light.bgElevated, light.textDanger),
    ]) {
      testWidgets('Type=$type', (tester) async {
        var taps = 0;
        await pumpComponent(
          tester,
          Center(
            child: Button(label: '질문 담기', type: type, onTap: () => taps++),
          ),
        );
        expect(box(tester, find.byType(AnimatedContainer)).color, bg);
        expect(tester.widget<Text>(find.text('질문 담기')).style!.color, fg);
        expect(tester.getSize(find.byType(Button)).height, 48);
        await tester.tap(find.byType(Button));
        expect(taps, 1);
      });
    }

    testWidgets('주황 버튼 위의 글자와 아이콘은 흰색', (tester) async {
      await pumpComponent(tester, Button(label: '방문 후보에 저장', icon: JippickIcons.bookmark, expand: true, onTap: () {}));
      expect(tester.widget<LineIcon>(find.byType(LineIcon)).color, const Color(0xFFFFFFFF));
      expect(tester.widget<Text>(find.text('방문 후보에 저장')).style!.color, const Color(0xFFFFFFFF));
      expect(tester.getSize(find.byType(Button)).width, 343);
    });

    testWidgets('State=Disabled — onTap이 없으면 회색 면', (tester) async {
      await pumpComponent(tester, const Center(child: Button(label: '두 집 비교하기', onTap: null)));
      expect(box(tester, find.byType(AnimatedContainer)).color, light.bgDisabled);
      expect(tester.widget<Text>(find.text('두 집 비교하기')).style!.color, light.textDisabled);
    });

    testWidgets('Size=Medium — 보이는 높이 40, 탭 영역 44', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        Center(
          child: Button(label: '취소', type: ButtonType.outline, size: ButtonSize.medium, onTap: () => taps++),
        ),
      );
      final rect = tester.getRect(find.byType(Button));
      expect(rect.height, 40);
      await tester.tapAt(rect.topCenter - const Offset(0, 1.5));
      await tester.tapAt(rect.bottomCenter + const Offset(0, 1.5));
      expect(taps, 2, reason: '보이는 곳 위아래 2pt도 눌려요');
      await tester.tapAt(rect.topCenter - const Offset(0, 4), buttons: 1);
      expect(taps, 2);
    });

    testWidgets('State=Loading', (tester) async {
      var taps = 0;
      // 돌아가는 아이콘은 멈추지 않으니 한 번만 그려요.
      await pumpComponent(
        tester,
        Center(
          child: Button(label: '메모 저장', loading: true, onTap: () => taps++),
        ),
        settle: false,
      );
      expect(find.byWidgetPredicate((w) => w is LineIcon && w.icon == JippickIcons.spinner), findsOneWidget);
      await tester.tap(find.byType(Button));
      expect(taps, 0);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('Bottom CTA — Buttons=2는 왼쪽에 Outline', (tester) async {
    await pumpComponent(
      tester,
      BottomCta(
        secondary: Button(label: '답 적기', type: ButtonType.outline, onTap: () {}),
        primary: Button(label: '물어봤어요', expand: true, onTap: () {}),
      ),
      width: 375,
    );
    expect(tester.getSize(find.byType(BottomCta)).height, 73);
    expect(tester.getTopLeft(find.text('답 적기')).dx, lessThan(tester.getTopLeft(find.text('물어봤어요')).dx));
    expect(
      tester.getSize(find.byType(Button).last).width,
      greaterThan(tester.getSize(find.byType(Button).first).width),
    );
  });

  testWidgets('Text Link — 44 이상, 읽어 줄 이름', (tester) async {
    var taps = 0;
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      Center(
        child: TextLink(label: '뜻 보기', semanticLabel: '융자금 뜻 보기', onTap: () => taps++),
      ),
    );
    expect(tester.getSize(find.byType(TextLink)).height, 44);
    expect(tester.widget<Text>(find.text('뜻 보기')).style!.color, light.textCaution);
    await tester.tap(find.bySemanticsLabel('융자금 뜻 보기'));
    expect(taps, 1);
    handle.dispose();
  });

  group('Status Chip — 세 칩은 서로 달라요', () {
    testWidgets('Tone=Neutral(기재) — 실선 테두리', (tester) async {
      await pumpComponent(
        tester,
        const Center(
          child: StatusChip(label: '기재', tone: StatusChipTone.neutral),
        ),
      );
      expect(box(tester, find.byType(Container)).border, isNotNull);
      expect(find.byType(LineIcon), findsNothing);
      expect(tester.getSize(find.byType(StatusChip)).height, 22);
    });

    testWidgets('Tone=Empty(중개사 미기재) — 점선 테두리', (tester) async {
      await pumpComponent(
        tester,
        const Center(
          child: StatusChip(label: '중개사 미기재', tone: StatusChipTone.empty),
        ),
      );
      expect(box(tester, find.byType(Container)).border, isNull);
      expect(find.descendant(of: find.byType(StatusChip), matching: find.byType(CustomPaint)), findsOneWidget);
      expect(box(tester, find.byType(Container)).color, light.bgSubtle);
    });

    testWidgets('Tone=Caution(확인 필요) — 회색 면, 빨간색이 아니에요', (tester) async {
      await pumpComponent(
        tester,
        const Center(
          child: StatusChip(label: '확인 필요', tone: StatusChipTone.caution),
        ),
      );
      expect(box(tester, find.byType(Container)).color, light.bgMuted);
      expect(tester.widget<LineIcon>(find.byType(LineIcon)).icon, JippickIcons.info);
      expect(tester.widget<Text>(find.text('확인 필요')).style!.color, light.textPrimary);
    });
  });

  testWidgets('Count Badge — Rounded · Pill', (tester) async {
    await pumpComponent(
      tester,
      const Row(
        children: [
          CountBadge(label: '2', shape: CountBadgeShape.rounded),
          CountBadge(label: '1개'),
        ],
      ),
    );
    expect(tester.getSize(find.byType(CountBadge).first), const Size(20, 20));
    expect(box(tester, find.byType(Container).first).borderRadius, BorderRadius.circular(4));
    expect(box(tester, find.byType(Container).last).borderRadius, BorderRadius.circular(999));
  });

  testWidgets('Inline Notice — Info · Brand', (tester) async {
    await pumpComponent(
      tester,
      const Column(
        children: [
          InlineNotice(text: '미기재는 매물에 입력값이 비어 있는 상태예요.'),
          InlineNotice(text: '이 집의 방문 질문 1개를 담았어요.', tone: InlineNoticeTone.brand),
        ],
      ),
    );
    expect(box(tester, find.byType(Container).first).color, light.bgSubtle);
    expect(box(tester, find.byType(Container).last).color, light.bgBrandSubtle);
    expect(tester.getSize(find.byType(InlineNotice).last).height, 40);
  });

  testWidgets('Toast — 먹색 면, 나타날 때 읽어요', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(tester, const Toast(message: '질문을 담았어요.'));
    expect(box(tester, find.byType(Container)).color, light.bgInverse);
    expect(tester.getSize(find.byType(Toast)), const Size(343, 46));
    expect(tester.getSemantics(find.byType(Toast)), matchesSemantics(isLiveRegion: true, label: '질문을 담았어요.'));
    handle.dispose();
  });

  testWidgets('Skeleton — Line · Block · Card', (tester) async {
    await pumpComponent(
      tester,
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton(type: SkeletonType.line, width: 140),
          Skeleton(type: SkeletonType.block, height: 136),
          SizedBox(width: 165.5, child: Skeleton(type: SkeletonType.card)),
        ],
      ),
    );
    final sizes = tester.widgetList(find.byType(Skeleton)).toList();
    expect(sizes.length, 3);
    expect(tester.getSize(find.byType(Skeleton).at(0)), const Size(140, 12));
    expect(tester.getSize(find.byType(Skeleton).at(1)), const Size(343, 136));
    expect(tester.getSize(find.byType(Skeleton).at(2)), const Size(165.5, 196));
  });

  testWidgets('Progress Card — 숫자와 막대가 같이 움직여요', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      const ProgressCard(label: '물어본 질문', done: 1, total: 2, totalLabel: '/ 2개', semanticLabel: '물어본 질문 2개 중 1개'),
    );
    expect(find.bySemanticsLabel('물어본 질문 2개 중 1개'), findsOneWidget);
    expect(tester.widget<Text>(find.text('1')).style!.color, light.textBrand);
    expect(tester.getSize(find.byType(ColoredBox).last).width, closeTo(343 / 2, 0.5));
    expect(tester.getSize(find.byType(ProgressCard)).height, 40);
    handle.dispose();
  });

  testWidgets('Page Heading · Section Title · Group Header', (tester) async {
    await pumpComponent(
      tester,
      const Column(
        children: [
          PageHeading(title: '하나씩 물어봐요', description: '질문 1 / 1'),
          SectionTitle(
            title: '이 방의 체크포인트',
            count: '2',
            status: StatusChip(label: '기재', tone: StatusChipTone.neutral),
          ),
          GroupHeader(name: '상도동 한빛빌 201호', count: '1'),
        ],
      ),
    );
    expect(tester.widget<Text>(find.text('하나씩 물어봐요')).style!.fontSize, 26);
    expect(tester.widget<Text>(find.text('이 방의 체크포인트')).style!.fontSize, 17);
    expect(
      tester.getTopRight(find.byType(StatusChip)).dx,
      closeTo(tester.getTopRight(find.byType(SectionTitle)).dx, 0.1),
    );
    expect(tester.widget<Text>(find.text('상도동 한빛빌 201호')).style!.fontSize, 16);
    expect(find.byType(CountBadge), findsNWidgets(2));
  });

  testWidgets('Checkpoint List · Checkpoint Item — 행 전체가 탭 영역', (tester) async {
    final tapped = <String>[];
    final handle = tester.ensureSemantics();
    CheckpointItem item(String n, String title, StatusChip chip, {bool divider = true}) => CheckpointItem(
      number: n,
      title: title,
      status: chip,
      description: '매물에 융자금이 입력되지 않았어요.',
      linkLabel: '뜻 보기',
      semanticLabel: '$title, ${chip.label}',
      linkSemanticLabel: '$title 뜻 보기',
      divider: divider,
      onTap: () => tapped.add(title),
    );
    await pumpComponent(
      tester,
      CheckpointList(
        items: [
          item('01', '융자금', const StatusChip(label: '중개사 미기재', tone: StatusChipTone.empty)),
          item('02', '관리비 포함 항목', const StatusChip(label: '확인 필요', tone: StatusChipTone.caution), divider: false),
        ],
      ),
    );
    expect(tester.getSize(find.byType(CheckpointItem).first).height, 77);
    expect(tester.getSize(find.byType(CheckpointItem).last).height, 76);
    expect(tester.widget<Text>(find.text('01')).style!.color, light.textBrand);
    expect(find.bySemanticsLabel(RegExp('^융자금, 중개사 미기재')), findsOneWidget);
    await tester.tap(find.text('매물에 융자금이 입력되지 않았어요.').first);
    await tester.tap(find.text('뜻 보기').last);
    expect(tapped, ['융자금', '관리비 포함 항목']);
    handle.dispose();
  });

  testWidgets('Cost Summary — 나눠서 보여 주고, 좁으면 통째로 다음 줄', (tester) async {
    const items = [('보증금', '1억 2,500만 원'), ('월세', '150만 원'), ('관리비', '12만 5,000원')];
    await pumpComponent(tester, const CostSummary(items: [('보증금', '1,000만 원'), ('월세', '50만 원'), ('관리비', '7만 원')]));
    expect(tester.getSize(find.byType(CostSummary)).height, 72);
    await pumpComponent(tester, const CostSummary(items: items), width: 288);
    expect(tester.takeException(), isNull);
    expect(tester.getTopLeft(find.text('관리비')).dy, greaterThan(tester.getTopLeft(find.text('보증금')).dy));
  });

  testWidgets('Suggested Question', (tester) async {
    await pumpComponent(tester, const SuggestedQuestion(source: '중개사에게 물어볼 질문', question: '이 집에 전입신고를 할 수 있나요?'));
    expect(tester.widget<Text>(find.text('중개사에게 물어볼 질문')).style!.color, light.textCaution);
    expect(tester.widget<Text>(find.text('이 집에 전입신고를 할 수 있나요?')).style!.fontSize, 17);
  });

  group('Question Card', () {
    Widget card({
      required QuestionCardState state,
      String? answer,
      QuestionCardSize size = QuestionCardSize.defaultSize,
      VoidCallback? onMemo,
      VoidCallback? onState,
    }) => QuestionCard(
      state: state,
      size: size,
      source: '융자금 · 추천 질문',
      question: '근저당권이 설정돼 있나요?',
      prepMemo: '등기사항증명서 같이 보기',
      answerMemo: answer,
      prepLabel: '준비 메모',
      answerLabel: '답변 메모',
      memoAction: answer == null ? '답변 메모' : '메모 수정',
      stateLabel: state == QuestionCardState.done ? '물어봤어요' : '질문 전',
      stateSemanticLabel: '질문 전, 누르면 물어봤어요로 바뀜',
      onMemoTap: onMemo,
      onStateTap: onState,
    );

    testWidgets('State=Open, Memo=Empty — 준비 메모를 보여 줘요', (tester) async {
      var memo = 0, toggled = 0;
      final handle = tester.ensureSemantics();
      await pumpComponent(tester, card(state: QuestionCardState.open, onMemo: () => memo++, onState: () => toggled++));
      expect(find.text('준비 메모'), findsOneWidget);
      expect(find.text('등기사항증명서 같이 보기'), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is LineIcon && w.icon == JippickIcons.circle), findsOneWidget);
      await tester.tap(find.text('답변 메모'));
      await tester.tap(find.bySemanticsLabel('질문 전, 누르면 물어봤어요로 바뀜'));
      expect((memo, toggled), (1, 1));
      expect(tester.getSize(find.bySemanticsLabel('질문 전, 누르면 물어봤어요로 바뀜')).height, 44);
      handle.dispose();
    });

    testWidgets('State=Open, Memo=Recorded — 답변 메모가 준비 메모 자리에 와요', (tester) async {
      await pumpComponent(tester, card(state: QuestionCardState.open, answer: '함께 확인함.'));
      expect(find.text('함께 확인함.'), findsOneWidget);
      expect(find.text('등기사항증명서 같이 보기'), findsNothing);
      expect(find.text('메모 수정'), findsOneWidget);
    });

    testWidgets('State=Done, Memo=Empty — 메모 없이 질문만', (tester) async {
      await pumpComponent(tester, card(state: QuestionCardState.done));
      expect(find.text('준비 메모'), findsNothing);
      expect(find.byWidgetPredicate((w) => w is LineIcon && w.icon == JippickIcons.checkCircleFill), findsOneWidget);
      expect(tester.widget<Text>(find.text('물어봤어요')).style!.color, light.textCaution);
    });

    testWidgets('Size=Large — 질문을 크게', (tester) async {
      await pumpComponent(tester, card(state: QuestionCardState.open, size: QuestionCardSize.large));
      expect(tester.widget<Text>(find.text('근저당권이 설정돼 있나요?')).style!.fontSize, 20);
    });
  });

  testWidgets('List Item · Divider', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      Column(
        children: [
          ListItem(label: '융자금', description: '집주인이 이 집을 담보로 빌린 돈', onTap: () => taps++),
          const Divider(type: DividerType.inset),
        ],
      ),
      width: 375,
    );
    expect(tester.getSize(find.byType(ListItem)).height, 64);
    expect(tester.getRect(find.byType(Divider)).height, 1);
    await tester.tap(find.byType(ListItem));
    expect(taps, 1);
  });

  testWidgets('Empty State · Error State — 빨간 경고색을 쓰지 않아요', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      Column(
        children: [
          EmptyState(
            illust: const AssetImage(JippickImages.illustQuestion),
            title: '아직 담은 질문이 없어요',
            description: '매물 상세에서 뜻 보기를 누르고 질문을 담아 보세요.',
            action: Button(label: '매물 보러 가기', type: ButtonType.outline, size: ButtonSize.medium, onTap: () => taps++),
          ),
          const ErrorState(title: '매물을 불러오지 못했어요', description: '네트워크 연결을 확인하고 다시 시도해 주세요.'),
        ],
      ),
    );
    await tester.tap(find.text('매물 보러 가기'));
    expect(taps, 1);
    expect(tester.widget<LineIcon>(find.byType(LineIcon)).color, light.iconSecondary);
    expect(tester.widget<Text>(find.text('매물을 불러오지 못했어요')).style!.color, light.textPrimary);
  });

  testWidgets('Compare Header · Compare Row — 두 칸의 폭이 같아요', (tester) async {
    await pumpComponent(
      tester,
      Builder(
        builder: (context) => Column(
          children: [
            const CompareHeader(
              label: '비교 항목',
              aPhoto: AssetImage(JippickImages.photoRoom),
              bPhoto: AssetImage(JippickImages.photoFloorPlan),
              aLabel: '한빛빌 201호',
              bLabel: '청운하우스 302호',
            ),
            CompareRow(label: '보증금', a: CompareRow.text(context, '1,000만 원'), b: CompareRow.text(context, '500만 원')),
            const CompareRow(
              label: '융자금',
              a: StatusChip(label: '중개사 미기재', tone: StatusChipTone.empty),
              b: StatusChip(label: '확인 필요', tone: StatusChipTone.caution),
            ),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byType(CompareRow).first).height, 44);
    final a = tester.getCenter(find.text('1,000만 원')).dx, b = tester.getCenter(find.text('500만 원')).dx;
    expect(a, closeTo(tester.getCenter(find.text('한빛빌 201호')).dx, 0.5));
    expect(b, closeTo(tester.getCenter(find.text('청운하우스 302호')).dx, 0.5));
    expect(tester.widget<Text>(find.text('1,000만 원')).style, tester.widget<Text>(find.text('500만 원')).style);
  });

  testWidgets('Text Area — 글자 수와 Error', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    Widget area({String? error}) => TextArea(
      controller: controller,
      label: '답변 메모',
      placeholder: '들은 답을 그대로 적어 주세요',
      helper: '방문 중에 들은 말을 그대로 적어요.',
      maxLength: 200,
      errorText: error,
    );
    await pumpComponent(tester, area());
    expect(find.text('0 / 200'), findsOneWidget);
    expect(find.text('들은 답을 그대로 적어 주세요'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '수도 포함이라고 함');
    await tester.pumpAndSettle();
    expect(find.text('10 / 200'), findsOneWidget);
    expect((box(tester, find.byType(Container)).border! as Border).top.color, light.borderStrong, reason: 'Focused');

    await pumpComponent(tester, area(error: '200자 이내로 줄여 주세요.'));
    expect((box(tester, find.byType(Container)).border! as Border).top.color, light.borderDanger);
    expect(tester.widget<Text>(find.text('200자 이내로 줄여 주세요.')).style!.color, light.textDanger);
  });

  testWidgets('Search Field — 값이 있으면 지우기 버튼', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final changes = <String>[];
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      SearchField(controller: controller, placeholder: '동네, 역, 학교로 찾기', clearLabel: '검색어 지우기', onChanged: changes.add),
    );
    expect(tester.getSize(find.byType(SearchField)).height, 44);
    expect(find.bySemanticsLabel('검색어 지우기'), findsNothing);
    await tester.enterText(find.byType(EditableText), '상도동');
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(SearchField)).height, 44, reason: '테두리가 생겨도 높이는 그대로');
    await tester.tap(find.bySemanticsLabel('검색어 지우기'));
    await tester.pumpAndSettle();
    expect(controller.text, '');
    expect(changes, ['상도동', '']);
    handle.dispose();
  });

  testWidgets('Segmented Control · Segment', (tester) async {
    var selected = 0;
    await pumpComponent(
      tester,
      StatefulBuilder(
        builder: (context, setState) => SegmentedControl(
          segments: const ['돈', '권리', '계약'],
          selected: selected,
          onSelect: (i) => setState(() => selected = i),
        ),
      ),
    );
    expect(tester.getSize(find.byType(SegmentedControl)).height, 44);
    expect(find.byType(Segment), findsNWidgets(3));
    expect(tester.widget<Segment>(find.byType(Segment).first).selected, isTrue);
    await tester.tap(find.text('계약'));
    await tester.pumpAndSettle();
    expect(selected, 2);
    expect(tester.widget<Text>(find.text('계약')).style!.color, light.textPrimary);
    expect(tester.widget<Text>(find.text('돈')).style!.color, light.textSecondary);
  });

  group('Overlay', () {
    testWidgets('Term Sheet — 제목을 먼저 읽고, 닫기는 "닫기"', (tester) async {
      var closed = 0, added = 0;
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        TermSheet(
          term: '융자금',
          meaningLabel: '무슨 뜻인가요?',
          meaning: '집주인이 이 집을 담보로 빌린 돈을 뜻해요.',
          reasonLabel: '왜 확인하나요?',
          reason: '보증금을 돌려받는 데 영향을 줄 수 있어요.',
          suggestedQuestion: const SuggestedQuestion(source: '중개사에게 물어볼 질문', question: '근저당권이 설정돼 있나요?'),
          action: Button(label: '질문 담기', icon: JippickIcons.plus, expand: true, onTap: () => added++),
          closeLabel: '닫기',
          onClose: () => closed++,
        ),
        width: 375,
      );
      final ys = [
        for (final t in ['융자금', '무슨 뜻인가요?', '왜 확인하나요?', '중개사에게 물어볼 질문', '질문 담기']) tester.getTopLeft(find.text(t)).dy,
      ];
      expect(ys, orderedEquals([...ys]..sort()), reason: '뜻 → 확인할 이유 → 물어볼 문장 순서');
      await tester.tap(find.bySemanticsLabel('닫기'));
      await tester.tap(find.text('질문 담기'));
      expect((closed, added), (1, 1));
      handle.dispose();
    });

    testWidgets('Share Sheet — 집 이름 아래 질문, 준비, 답변', (tester) async {
      await pumpComponent(
        tester,
        ShareSheet(
          title: '질문 노트 공유',
          description: '부모님이나 함께 집을 볼 사람에게 전달해요.',
          groups: const [
            SharePreviewGroup(
              house: '상도동 한빛빌 201호',
              items: [
                SharePreviewItem(status: '물어봤어요', question: '근저당권이 설정돼 있나요?', prep: '준비 · 같이 보기', answer: '답변 · 확인함'),
              ],
            ),
          ],
          action: Button(label: '내용 복사', icon: JippickIcons.copy, expand: true, onTap: () {}),
          logoLabel: '집픽',
          closeLabel: '닫기',
          onClose: () {},
        ),
        width: 375,
      );
      expect(find.byType(LogoHorizontal), findsOneWidget);
      expect(find.byType(CountBadge), findsOneWidget);
      expect(find.text('준비 · 같이 보기'), findsOneWidget);
      expect(find.text('답변 · 확인함'), findsOneWidget);
    });

    testWidgets('Bottom Sheet', (tester) async {
      var closed = 0;
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        BottomSheet(
          title: '답변 메모',
          content: const SizedBox(height: 164),
          action: Button(label: '메모 저장', expand: true, onTap: () {}),
          closeLabel: '닫기',
          onClose: () => closed++,
        ),
        width: 375,
      );
      expect(tester.getSize(find.byType(BottomSheet)).height, 328);
      await tester.tap(find.bySemanticsLabel('닫기'));
      expect(closed, 1);
      handle.dispose();
    });

    testWidgets('Action Sheet · Action Item — 지우기만 Danger', (tester) async {
      final tapped = <String>[];
      await pumpComponent(
        tester,
        ActionSheet(
          items: [
            ActionItem(icon: JippickIcons.share, label: '목록 공유', onTap: () => tapped.add('share')),
            ActionItem(
              icon: JippickIcons.close,
              label: '질문 지우기',
              tone: ActionItemTone.danger,
              onTap: () => tapped.add('remove'),
            ),
          ],
          cancel: Button(label: '닫기', type: ButtonType.outline, expand: true, onTap: () {}),
        ),
        width: 375,
      );
      expect(tester.getSize(find.byType(ActionItem).first).height, 52);
      expect(tester.widget<Text>(find.text('목록 공유')).style!.color, light.textPrimary);
      expect(tester.widget<Text>(find.text('질문 지우기')).style!.color, light.textDanger);
      await tester.tap(find.text('질문 지우기'));
      expect(tapped, ['remove']);
    });

    testWidgets('Dialog — 취소와 지우기', (tester) async {
      var cancelled = 0, removed = 0;
      await pumpComponent(
        tester,
        Dialog(
          title: '이 질문을 지울까요?',
          body: '지운 질문과 답변 메모는 되돌릴 수 없어요.',
          secondary: Button(
            label: '취소',
            type: ButtonType.outline,
            size: ButtonSize.medium,
            expand: true,
            onTap: () => cancelled++,
          ),
          primary: Button(
            label: '지우기',
            type: ButtonType.danger,
            size: ButtonSize.medium,
            expand: true,
            onTap: () => removed++,
          ),
        ),
        width: 311,
      );
      expect(tester.getSize(find.byType(Dialog)), const Size(311, 158));
      expect(tester.getSize(find.byType(Button).first).width, tester.getSize(find.byType(Button).last).width);
      await tester.tap(find.text('취소'));
      await tester.tap(find.text('지우기'));
      expect((cancelled, removed), (1, 1));
    });
  });
}
