import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jippick_app/assets/jippick_assets.dart';
import 'package:jippick_app/components/components.dart';
import 'package:jippick_app/tokens/tokens.dart';

import '../helpers/pump.dart';

void main() {
  const light = JippickColors.light;
  setUpAll(loadPretendard);

  group('Eyebrow', () {
    for (final (tone, dot, text) in [
      (EyebrowTone.defaultTone, light.bgBrand, light.textSecondary),
      (EyebrowTone.accent, light.bgBrand, light.textCaution),
      (EyebrowTone.onBrand, light.bgOnBrand, light.textOnBrand),
    ]) {
      testWidgets('Tone=$tone', (tester) async {
        await pumpComponent(tester, Eyebrow(label: '체크포인트 2개', tone: tone));
        expect(tester.widget<Text>(find.text('체크포인트 2개')).style!.color, text);
        expect(decorationColor(tester, find.byType(Container)), dot);
        expect(tester.getSize(find.byType(Container)), const Size(6, 6));
      });
    }
  });

  testWidgets('Photo Tag', (tester) async {
    await pumpComponent(tester, const Center(child: PhotoTag(label: '평면도')));
    expect(find.text('평면도'), findsOneWidget);
    expect(decorationColor(tester, find.byType(Container)), light.bgTag);
  });

  group('Filter Chip', () {
    testWidgets('Selected는 먹색, 탭 영역은 44 이상, 보이는 칩은 32', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        Center(
          child: FilterChip(label: '전체', selected: true, onTap: () => taps++),
        ),
      );
      expect(
        decorationColor(tester, find.byType(AnimatedContainer)),
        light.bgInverse,
      );
      expect(
        tester.widget<Text>(find.text('전체')).style!.color,
        light.textInverse,
      );
      expect(tester.getSize(find.byType(FilterChip)).height, 44);
      expect(
        tester.getSize(find.byType(FilterChip)).width,
        greaterThanOrEqualTo(44),
      );
      expect(tester.getSize(find.byType(AnimatedContainer)).height, 32);
      await tester.tap(find.byType(FilterChip));
      expect(taps, 1);
    });

    testWidgets('선택 안 됨은 흰 면에 테두리', (tester) async {
      await pumpComponent(
        tester,
        Center(
          child: FilterChip(label: '저장한 후보', selected: false, onTap: () {}),
        ),
      );
      final box =
          tester
                  .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                  .decoration!
              as BoxDecoration;
      expect(box.color, light.bgSurface);
      expect((box.border! as Border).top.color, light.borderDefault);
      expect(
        tester.widget<Text>(find.text('저장한 후보')).style!.color,
        light.textSecondary,
      );
    });
  });

  testWidgets('Icon Button — 44 × 44, 읽어 줄 이름', (tester) async {
    var taps = 0;
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      Center(
        child: IconButton(
          icon: JippickIcons.more,
          label: '더보기',
          onTap: () => taps++,
        ),
      ),
    );
    expect(tester.getSize(find.byType(IconButton)), const Size(44, 44));
    expect(tester.getSize(find.byType(LineIcon)), const Size(24, 24));
    await tester.tap(find.bySemanticsLabel('더보기'));
    expect(taps, 1);
    handle.dispose();
  });

  group('Line Icon', () {
    for (final icon in JippickIcons.values) {
      testWidgets('${icon.name} 에셋이 있어요', (tester) async {
        await pumpComponent(
          tester,
          Center(child: LineIcon(icon, size: 20, color: light.iconPrimary)),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(LineIcon)), const Size(20, 20));
      });
    }
  });

  group('Top Bar', () {
    testWidgets('Type=Home — 로고 + 더보기', (tester) async {
      await pumpComponent(
        tester,
        const TopBar(type: TopBarType.home),
        width: 375,
      );
      expect(find.byType(LogoHorizontal), findsOneWidget);
      expect(find.byType(IconButton), findsOneWidget);
      expect(tester.getSize(find.byType(TopBar)).height, 52);
    });

    testWidgets('Type=Page — 뒤로 + 제목 + (공유) + 더보기', (tester) async {
      var back = 0;
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        TopBar(
          type: TopBarType.page,
          title: '매물 상세',
          showShare: true,
          onBack: () => back++,
        ),
        width: 375,
      );
      expect(find.text('매물 상세'), findsOneWidget);
      expect(find.byType(IconButton), findsNWidgets(3));
      await tester.tap(find.bySemanticsLabel('뒤로'));
      expect(back, 1);
      expect(find.bySemanticsLabel('공유'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('Type=Root — 뒤로 없음, Show more를 끌 수 있어요', (tester) async {
      await pumpComponent(
        tester,
        const TopBar(type: TopBarType.root, title: '방문 후보', showMore: false),
        width: 375,
      );
      expect(find.text('방문 후보'), findsOneWidget);
      expect(find.byType(IconButton), findsNothing);
    });
  });

  testWidgets('Section Header', (tester) async {
    await pumpComponent(
      tester,
      const SectionHeader(
        location: '서울 동작구 상도동',
        title: '숭실대 근처 원룸',
        count: '2개 매물',
      ),
    );
    expect(find.text('서울 동작구 상도동'), findsOneWidget);
    expect(tester.widget<Text>(find.text('숭실대 근처 원룸')).style!.fontSize, 20);
    expect(
      tester.widget<Text>(find.text('2개 매물')).style!.color,
      light.textTertiary,
    );
  });

  testWidgets('Checkpoint Banner — 주황 면 위 흰 글자', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      CheckpointBanner(
        title: '한빛빌 201호에서\n확인할 항목 2개',
        action: '융자금 · 관리비 보기',
        onTap: () => taps++,
      ),
    );
    expect(
      decorationColor(tester, find.byType(AnimatedContainer)),
      light.bgBrand,
    );
    expect(
      tester.widget<Text>(find.text('한빛빌 201호에서\n확인할 항목 2개')).style!.color,
      light.textOnBrand,
    );
    expect(tester.getSize(find.byType(CheckpointBanner)), const Size(343, 136));
    await tester.tap(find.text('융자금 · 관리비 보기'));
    expect(taps, 1);
  });

  testWidgets('Quick Menu — 항목 4개, 같은 폭', (tester) async {
    final tapped = <String>[];
    await pumpComponent(
      tester,
      QuickMenu(
        items: [
          for (final (label, illust) in [
            ('매물 탐색', JippickImages.illustListingSearch),
            ('후보 비교', JippickImages.illustCompare),
            ('추천 질문', JippickImages.illustQuestion),
            ('방문 기록', JippickImages.illustVisitLog),
          ])
            QuickMenuItem(
              illust: AssetImage(illust),
              label: label,
              onTap: () => tapped.add(label),
            ),
        ],
      ),
    );
    expect(find.byType(QuickMenuItem), findsNWidgets(4));
    expect(
      tester.getSize(find.byType(QuickMenuItem).first).width,
      closeTo(343 / 4, 0.01),
    );
    await tester.tap(find.text('후보 비교'));
    expect(tapped, ['후보 비교']);
  });

  group('Listing Card', () {
    Widget card({
      bool saved = false,
      ListingCardState state = ListingCardState.defaultState,
      VoidCallback? onTap,
      VoidCallback? onSave,
    }) {
      return ListingCard(
        photo: const AssetImage(JippickImages.photoRoom),
        photoTag: '실내',
        checkpoint: '체크포인트 2개',
        price: '월세 50만 원',
        name: '상도동 한빛빌 201호',
        meta: '보증금 1,000만 원 · 관리비 7만 원',
        walk: '숭실대 도보 8분',
        saved: saved,
        saveLabel: saved ? '저장 취소' : '방문 후보에 저장',
        state: state,
        onTap: onTap,
        onSaveTap: onSave,
      );
    }

    testWidgets('사진 → 체크포인트 수 → 금액 → 이름 → 조건 순서', (tester) async {
      await pumpComponent(tester, card(), width: 165.5);
      final ys = [
        for (final t in [
          '실내',
          '체크포인트 2개',
          '월세 50만 원',
          '상도동 한빛빌 201호',
          '보증금 1,000만 원 · 관리비 7만 원',
          '숭실대 도보 8분',
        ])
          tester.getTopLeft(find.text(t)).dy,
      ];
      expect(ys, orderedEquals([...ys]..sort()));
      expect(tester.getSize(find.byType(ListingCard)).height, closeTo(220, 2));
    });

    testWidgets('카드와 저장 버튼은 따로 눌려요', (tester) async {
      var opens = 0, saves = 0;
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        card(onTap: () => opens++, onSave: () => saves++),
        width: 165.5,
      );
      expect(
        find.bySemanticsLabel('상도동 한빛빌 201호, 월세 50만 원, 체크포인트 2개'),
        findsOneWidget,
      );
      await tester.tap(find.bySemanticsLabel('방문 후보에 저장'));
      expect((opens, saves), (0, 1));
      await tester.tap(find.text('월세 50만 원'));
      expect((opens, saves), (1, 1));
      expect(
        tester.getSize(find.bySemanticsLabel('방문 후보에 저장')),
        const Size(44, 44),
      );
      handle.dispose();
    });

    testWidgets('Saved — 북마크 표시와 "저장 취소"', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(tester, card(saved: true), width: 165.5);
      expect(
        find.byWidgetPredicate(
          (w) => w is LineIcon && w.icon == JippickIcons.bookmark,
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('저장 취소'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('State=Disabled — 흐리게, 눌리지 않아요', (tester) async {
      var opens = 0;
      await pumpComponent(
        tester,
        card(state: ListingCardState.disabled, onTap: () => opens++),
        width: 165.5,
      );
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.4);
      await tester.tap(find.text('월세 50만 원'));
      expect(opens, 0);
    });
  });

  group('Tab Bar', () {
    testWidgets('Active 탭만 진하고, 누르면 번호를 알려요', (tester) async {
      final selected = <int>[];
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        TabBar(active: 1, onSelect: selected.add),
        width: 375,
      );
      expect(find.byType(TabItem), findsNWidgets(4));
      expect(tester.getSize(find.byType(TabBar)).height, 64);
      expect(
        tester.widget<Text>(find.text('매물 탐색')).style!.color,
        light.textPrimary,
      );
      expect(
        tester.widget<Text>(find.text('질문 노트')).style!.color,
        light.textTertiary,
      );
      expect(find.bySemanticsLabel('매물 탐색, 선택됨, 4개 중 1번째 탭'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('용어 사전, 4개 중 4번째 탭'));
      expect(selected, [4]);
      handle.dispose();
    });
  });
}
