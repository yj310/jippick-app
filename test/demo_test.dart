import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jippick_app/app/routes.dart';
import 'package:jippick_app/components/components.dart';
import 'package:jippick_app/data/models/listing.dart';
import 'package:jippick_app/data/repositories/listing_repository.dart';
import 'package:jippick_app/data/sample/sample_data.dart';
import 'package:jippick_app/data/sample/sample_listing_repository.dart';
import 'package:jippick_app/data/user_data_store.dart';

import 'helpers/pump.dart';

/// 앱을 켜면 보이는 넉넉한 예시 데이터(`SampleSet.demo`)로 확인해요.
void main() {
  setUpAll(loadPretendard);

  List demo() => [withStore(MemoryUserDataStore(SampleSet.demo.userData))];

  test('예시 매물의 id는 겹치지 않고, 체크포인트의 용어와 질문의 집은 모두 있어요', () {
    final set = SampleSet.demo;
    final ids = {for (final l in set.listings) l.id};
    expect(ids.length, set.listings.length);
    final termIds = {for (final t in set.terms) t.id};
    expect(termIds.length, set.terms.length);
    for (final l in set.listings) {
      expect(l.checkpoints, isNotEmpty);
      for (final c in l.checkpoints) {
        expect(termIds, contains(c.termId));
      }
      // 전세는 월세가 없고, 월세는 있어요.
      expect(l.rentWon == 0, l.isJeonse);
    }
    for (final q in set.userData.questions) {
      expect(ids, contains(q.listingId));
      if (q.termId != null) expect(termIds, contains(q.termId));
    }
    expect(ids, containsAll(set.userData.savedIds));
  });

  test('매물 찾기는 값이 낮은 순으로 나눠서 돌려줘요', () async {
    final repo = SampleListingRepository(data: SampleSet.demo);
    final first = await repo.search(query: '');
    expect(first.items.length, ListingRepository.pageSize);
    expect(first.total, SampleSet.demo.listings.length);
    final second = await repo.search(query: '', offset: first.nextOffset!);
    expect(second.nextOffset, isNull);
    final all = [...first.items, ...second.items];
    expect({for (final l in all) l.id}.length, first.total);
    final monthly = all.where((l) => !l.isJeonse).map((l) => l.rentWon).toList();
    expect(monthly, [...monthly]..sort());
    // 전세는 월세 뒤에 와요.
    expect(all.skipWhile((l) => !l.isJeonse).every((l) => l.isJeonse), isTrue);

    final byStation = await repo.search(query: '흑석역');
    expect(byStation.items.map((l) => l.neighborhood).toSet(), {'흑석동'});
    final jeonse = await repo.search(query: '', dealType: DealType.jeonse);
    expect(jeonse.total, 4);
  });

  testWidgets('홈은 여섯 곳만 보여 주고 "매물 더 보기"로 매물 찾기에 이어져요', (tester) async {
    setScreen(tester);
    await pumpApp(tester, overrides: demo(), sampleSet: SampleSet.demo);
    expect(find.byType(ListingCard, skipOffstage: false), findsNWidgets(6));
    await tester.scrollUntilVisible(find.text('매물 더 보기'), 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('매물 더 보기'));
    await tester.pumpAndSettle();
    expect(find.text('매물 찾기'), findsOneWidget);
    expect(find.text('원룸 16곳'), findsOneWidget);
  });

  testWidgets('매물 찾기는 아래로 내리면 이어서 불러와요', (tester) async {
    setScreen(tester);
    await pumpApp(tester, initialLocation: Routes.search, overrides: demo(), sampleSet: SampleSet.demo);
    expect(find.byType(ListingCard, skipOffstage: false), findsNWidgets(8));
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.byType(ListingCard, skipOffstage: false), findsNWidgets(16));

    // 전세는 보증금을 크게 적고, 0원 월세를 적지 않아요.
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('전세'));
    await tester.pumpAndSettle();
    expect(find.text('원룸 4곳'), findsOneWidget);
    expect(find.text('보증금 낮은 순'), findsOneWidget);
    expect(find.textContaining('전세 9,500만'), findsOneWidget);
    expect(find.textContaining('월세 0'), findsNothing);
  });

  testWidgets('방문 후보에서 연 매물 상세는 방문 후보 탭 안에 쌓여요', (tester) async {
    setScreen(tester);
    await pumpApp(tester, initialLocation: Routes.candidates, overrides: demo(), sampleSet: SampleSet.demo);
    expect(find.text('방문하려고 담아 둔 집 3곳'), findsOneWidget);
    await tester.tap(find.text('상도동 숭실빌 402호'));
    await tester.pumpAndSettle();
    expect(find.text('매물 상세'), findsOneWidget);
    expect(tester.widget<TabBar>(find.byType(TabBar)).active, 2);
    await tester.tap(find.bySemanticsLabel('뒤로'));
    await tester.pumpAndSettle();
    expect(find.text('방문하려고 담아 둔 집 3곳'), findsOneWidget);
  });

  testWidgets('후보가 셋이면 비교할 두 집을 골라요', (tester) async {
    setScreen(tester);
    await pumpApp(tester, initialLocation: Routes.compare, overrides: demo(), sampleSet: SampleSet.demo);
    bool selected(String label) => tester.widget<FilterChip>(find.widgetWithText(FilterChip, label)).selected;
    expect((selected('한빛빌 201호'), selected('청운하우스 302호'), selected('숭실빌 402호')), (true, true, false));

    await tester.tap(find.widgetWithText(FilterChip, '숭실빌 402호'));
    await tester.pumpAndSettle();
    // 먼저 골라져 있던 쪽이 빠져요.
    expect((selected('한빛빌 201호'), selected('청운하우스 302호'), selected('숭실빌 402호')), (false, true, true));
    expect(find.text('수도·인터넷 포함'), findsOneWidget);
  });

  testWidgets('방문 모드는 질문을 차례로 넘기고, 끝나면 질문 노트로 돌아와요', (tester) async {
    setScreen(tester);
    await pumpApp(tester, initialLocation: Routes.questions, overrides: demo(), sampleSet: SampleSet.demo);
    final before = tester.widget<ProgressCard>(find.byType(ProgressCard));
    expect((before.done, before.total), (2, 6));

    await tester.tap(find.text('방문 모드 시작'));
    await tester.pumpAndSettle();
    for (var i = 1; i <= 4; i++) {
      expect(find.textContaining('질문 $i / 4'), findsOneWidget);
      expect(find.byType(QuestionCard), findsOneWidget);
      await tester.tap(find.widgetWithText(Button, '물어봤어요'));
      await tester.pumpAndSettle();
    }
    expect(find.text('방문 모드'), findsNothing);
    expect(find.text('질문을 모두 물어봤어요.'), findsOneWidget);
    final after = tester.widget<ProgressCard>(find.byType(ProgressCard));
    expect((after.done, after.total), (6, 6));
    await letToastGo(tester);
  });

  for (final width in [320.0, 375.0, 430.0]) {
    testWidgets('넉넉한 예시로도 ${width.toInt()}pt에서 넘치지 않아요', (tester) async {
      setScreen(tester, width: width);
      for (final location in [
        Routes.home,
        Routes.search,
        Routes.candidates,
        Routes.compare,
        Routes.questions,
        Routes.glossary,
        Routes.listing('haedam-401'),
        Routes.listing('ire-203'),
      ]) {
        await pumpApp(tester, initialLocation: location, overrides: demo(), sampleSet: SampleSet.demo);
        expect(tester.takeException(), isNull, reason: location);
      }
    });
  }
}
