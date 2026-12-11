import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jippick_app/components/components.dart';

import '../helpers/pump.dart';

void main() {
  setUpAll(loadPretendard);

  testWidgets('01 홈 — Figma에 적힌 내용이 그대로 보여요', (tester) async {
    setScreen(tester);
    await pumpApp(tester);

    expect(find.text('한빛빌 201호에서\n확인할 항목 2개'), findsOneWidget);
    expect(find.text('융자금 · 관리비 보기'), findsOneWidget);
    expect(find.text('서울 동작구 상도동'), findsOneWidget);
    expect(find.text('숭실대 근처 원룸'), findsOneWidget);
    expect(find.text('2개 매물'), findsOneWidget);
    expect(find.byType(ListingCard), findsNWidgets(2));
    expect(find.text('체크포인트 1개'), findsOneWidget);
    expect(find.text('숭실대 도보 12분'), findsOneWidget);
    // 관리비와 월세를 합계로 보여 주지 않아요.
    expect(find.textContaining('57만'), findsNothing);
  });

  testWidgets('흐름 1 — 홈에서 매물을 눌러 상세로 가요', (tester) async {
    setScreen(tester);
    await pumpApp(tester);
    await tester.tap(find.text('상도동 한빛빌 201호'));
    await tester.pumpAndSettle();
    expect(find.text('매물 상세'), findsOneWidget);
  });

  testWidgets('배너도 그 집의 상세로 가요', (tester) async {
    setScreen(tester);
    await pumpApp(tester);
    await tester.tap(find.byType(CheckpointBanner));
    await tester.pumpAndSettle();
    expect(find.text('매물 상세'), findsOneWidget);
  });

  testWidgets('필터 — 월세 50만 원 이하', (tester) async {
    setScreen(tester);
    await pumpApp(tester);
    await tester.tap(find.text('월세 50만 원 이하'));
    await tester.pumpAndSettle();
    expect(find.byType(ListingCard), findsOneWidget);
    expect(find.text('1개 매물'), findsOneWidget);
    await tester.tap(find.text('전체'));
    await tester.pumpAndSettle();
    expect(find.byType(ListingCard), findsNWidgets(2));
  });

  testWidgets('저장 버튼으로 방문 후보에 넣고 빼요', (tester) async {
    setScreen(tester);
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    expect(find.bySemanticsLabel('방문 후보에 저장'), findsOneWidget);
    expect(find.bySemanticsLabel('저장 취소'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('방문 후보에 저장'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('저장 취소'), findsNWidgets(2));
    handle.dispose();
  });

  testWidgets('탭 바와 "저장한 후보" 칩은 방문 후보 탭으로 가요', (tester) async {
    setScreen(tester);
    await pumpApp(tester);
    await tester.tap(find.text('저장한 후보'));
    await tester.pumpAndSettle();
    expect(tester.widget<TabBar>(find.byType(TabBar)).active, 2);
    await tester.tap(
      find.descendant(of: find.byType(TabBar), matching: find.text('매물 탐색')),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<TabBar>(find.byType(TabBar)).active, 1);
    expect(find.byType(CheckpointBanner), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 375.0, 430.0]) {
    testWidgets('폭 ${width.toInt()}pt에서 넘치지 않아요', (tester) async {
      setScreen(tester, width: width);
      await pumpApp(tester);
      expect(tester.takeException(), isNull);
      // 매물 카드는 두 칸을 유지하고, 좌우 여백은 16이에요.
      final first = tester.getRect(find.byType(ListingCard).first);
      final last = tester.getRect(find.byType(ListingCard).last);
      expect(first.left, 16);
      expect(last.right, width - 16);
      expect(first.width, closeTo(last.width, 0.01));
    });
  }

  testWidgets('시스템 글자 크기를 2배로 키워도 넘치지 않아요', (tester) async {
    setScreen(tester, width: 320);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester);
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('골든 — 375pt', (tester) async {
    setScreen(tester, pixelRatio: 2);
    await pumpApp(tester);
    await precacheAppImages(tester);
    await expectLater(
      find.byType(Directionality).first,
      matchesGoldenFile('goldens/home_375.png'),
    );
  });
}
