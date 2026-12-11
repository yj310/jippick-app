import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jippick_app/components/components.dart';
import 'package:jippick_app/data/models/question.dart';
import 'package:jippick_app/data/user_data_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/pump.dart';

/// 요청서의 "실제로 동작해야 하는 흐름" 여덟 가지.
void main() {
  setUpAll(loadPretendard);

  const question = '등기사항증명서에서 근저당권이 설정돼 있는지 함께 볼 수 있나요?';

  Future<void> openHanbit(WidgetTester tester) async {
    await tester.tap(find.text('상도동 한빛빌 201호'));
    await tester.pumpAndSettle();
  }

  Future<void> addLoanQuestion(WidgetTester tester) async {
    await openHanbit(tester);
    await tester.tap(find.text('뜻 보기').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('질문 담기'));
    await tester.pumpAndSettle();
  }

  testWidgets('1. 홈에서 매물을 눌러 상세로 가요', (tester) async {
    setScreen(tester);
    await pumpApp(tester);
    await openHanbit(tester);

    expect(find.text('매물 상세'), findsOneWidget);
    expect(find.text('이 방의 체크포인트'), findsOneWidget);
    expect(find.text('관리비 포함 항목'), findsOneWidget);
    expect(find.text('매물에 융자금이 입력되지 않았어요.'), findsOneWidget);
    // 세 칩은 서로 다른 칩이에요.
    final tones = tester.widgetList<StatusChip>(find.byType(StatusChip)).map((c) => (c.label, c.tone)).toSet();
    expect(tones, {
      ('중개사 미기재', StatusChipTone.empty),
      ('확인 필요', StatusChipTone.caution),
      ('기재', StatusChipTone.neutral),
    });
    // 기재된 비용은 나눠서, 합계 없이.
    expect(find.textContaining('57만'), findsNothing);
    expect(tester.widget<CostSummary>(find.byType(CostSummary)).items.length, 3);
    expect(find.text('방문 후보에 저장'), findsOneWidget);
  });

  testWidgets('2. "뜻 보기"로 용어 설명 시트를 열고 추천 질문을 담아요', (tester) async {
    setScreen(tester);
    await pumpApp(tester);
    await openHanbit(tester);

    await tester.tap(find.text('뜻 보기').first);
    await tester.pumpAndSettle();
    expect(find.byType(TermSheet), findsOneWidget);
    expect(find.text('무슨 뜻인가요?'), findsOneWidget);
    expect(find.text('이 화면에서는 집주인이 이 집을 담보로 빌린 돈을 뜻해요.'), findsOneWidget);
    expect(find.text('왜 확인하나요?'), findsOneWidget);
    expect(find.text(question), findsOneWidget);

    await tester.tap(find.text('질문 담기'));
    await tester.pumpAndSettle();
    expect(find.byType(TermSheet), findsNothing);
    // 04 질문을 담은 뒤
    expect(find.text('이 집의 방문 질문 1개를 담았어요.'), findsOneWidget);
    expect(find.text('후보 비교하기'), findsOneWidget);

    // 다른 용어도 같은 틀로 열려요. 가림막을 누르면 닫혀요.
    await tester.tap(find.text('뜻 보기').last);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(TermSheet), matching: find.text('관리비')), findsOneWidget);
    await tester.tapAt(const Offset(20, 60));
    await tester.pumpAndSettle();
    expect(find.byType(TermSheet), findsNothing);
  });

  testWidgets('3. 담은 질문이 질문 노트에 그 집 이름 아래 나타나요', (tester) async {
    setScreen(tester);
    await pumpApp(tester);
    await goTab(tester, '질문 노트');
    expect(find.text('아직 담은 질문이 없어요'), findsOneWidget);

    await goTab(tester, '매물 탐색');
    await addLoanQuestion(tester);
    await goTab(tester, '질문 노트');

    expect(find.byType(GroupHeader), findsOneWidget);
    expect(tester.widget<GroupHeader>(find.byType(GroupHeader)).name, '상도동 한빛빌 201호');
    expect(find.text('융자금 · 추천 질문'), findsOneWidget);
    expect(find.text(question), findsOneWidget);
    expect(find.text('방문할 때 등기사항증명서를 같이 보기'), findsOneWidget);
    final header = tester.getTopLeft(find.byType(GroupHeader)).dy;
    expect(tester.getTopLeft(find.byType(QuestionCard)).dy, greaterThan(header));
  });

  testWidgets('4. 준비 메모와 답변 메모를 적고 "물어봤어요"로 표시해요. 진행 카드의 숫자가 따라 바뀌어요', (tester) async {
    setScreen(tester);
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      overrides: [
        withStore(storeWith(questions: [sampleQuestion()])),
      ],
    );
    await goTab(tester, '질문 노트');

    ProgressCard progress() => tester.widget<ProgressCard>(find.byType(ProgressCard));
    expect((progress().done, progress().total), (0, 1));
    expect(find.text('/ 1개'), findsOneWidget);
    expect(find.text('방문 모드 시작'), findsOneWidget);

    // 준비 메모
    await tester.tap(find.text('방문할 때 등기사항증명서를 같이 보기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '등기사항증명서 출력해 가기');
    await tester.pumpAndSettle();
    await tester.tap(find.text('메모 저장'));
    await tester.pumpAndSettle();
    expect(find.text('등기사항증명서 출력해 가기'), findsOneWidget);
    expect(find.text('메모를 저장했어요.'), findsOneWidget);
    await letToastGo(tester);

    // 답변 메모 (15 → 25 → 20)
    await tester.tap(find.descendant(of: find.byType(QuestionCard), matching: find.text('답변 메모')));
    await tester.pumpAndSettle();
    expect(find.text('0 / 200'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), sampleAnswer);
    await tester.pumpAndSettle();
    expect(find.text('${sampleAnswer.length} / 200'), findsOneWidget);
    await tester.tap(find.text('메모 저장'));
    await tester.pumpAndSettle();
    expect(find.text(sampleAnswer), findsOneWidget);
    expect(find.text('메모 수정'), findsOneWidget);
    expect(find.text('메모를 저장했어요.'), findsOneWidget);
    // 답을 적으면 준비 메모 자리에 답변 메모가 와요.
    expect(find.text('등기사항증명서 출력해 가기'), findsNothing);
    await letToastGo(tester);

    // 물어봤어요 (→ 06)
    await tester.tap(find.bySemanticsLabel('질문 전, 누르면 물어봤어요로 바뀜'));
    await tester.pumpAndSettle();
    expect((progress().done, progress().total), (1, 1));
    expect(find.bySemanticsLabel('물어본 질문 1개 중 1개'), findsOneWidget);
    expect(tester.widget<QuestionCard>(find.byType(QuestionCard)).state, QuestionCardState.done);
    expect(find.text('방문 모드 시작'), findsNothing);
    handle.dispose();
  });

  testWidgets('메모는 200자까지예요', (tester) async {
    setScreen(tester);
    await pumpApp(
      tester,
      overrides: [
        withStore(storeWith(questions: [sampleQuestion()])),
      ],
    );
    await goTab(tester, '질문 노트');
    await tester.tap(find.descendant(of: find.byType(QuestionCard), matching: find.text('답변 메모')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '가' * 201);
    await tester.pumpAndSettle();
    expect(find.text('201 / 200'), findsOneWidget);
    expect(find.text('200자 이내로 줄여 주세요. 핵심 답변만 남겨도 괜찮아요.'), findsOneWidget);
    await tester.tap(find.text('메모 저장'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget, reason: '넘치면 저장되지 않아요');
  });

  testWidgets('5. 방문 모드에서 질문을 하나씩 크게 봐요', (tester) async {
    setScreen(tester);
    final second = Question(id: 'q2', listingId: 'hanbit-201', text: '관리비에 인터넷 요금이 포함되나요?');
    await pumpApp(
      tester,
      overrides: [
        withStore(storeWith(questions: [sampleQuestion(), second])),
      ],
    );
    await goTab(tester, '질문 노트');
    await tester.tap(find.text('방문 모드 시작'));
    await tester.pumpAndSettle();

    expect(find.text('하나씩 물어봐요'), findsOneWidget);
    expect(find.text('질문 1 / 2 · 물어본 뒤 들은 답을 바로 적어요.'), findsOneWidget);
    expect(find.byType(QuestionCard), findsOneWidget);
    expect(tester.widget<QuestionCard>(find.byType(QuestionCard)).size, QuestionCardSize.large);
    expect(tester.widget<Text>(find.text(question)).style!.fontSize, 20);

    // 답 적기
    await tester.tap(find.text('답 적기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), sampleAnswer);
    await tester.tap(find.text('메모 저장'));
    await tester.pumpAndSettle();
    expect(find.text(sampleAnswer), findsOneWidget);
    await letToastGo(tester);

    // 물어봤어요 → 다음 질문 → 끝나면 질문 노트로
    final asked = find.descendant(of: find.byType(BottomCta), matching: find.text('물어봤어요'));
    await tester.tap(asked);
    await tester.pumpAndSettle();
    expect(find.text('질문 2 / 2 · 물어본 뒤 들은 답을 바로 적어요.'), findsOneWidget);
    expect(find.text('관리비에 인터넷 요금이 포함되나요?'), findsOneWidget);
    await tester.tap(asked);
    await tester.pumpAndSettle();
    expect(find.text('하나씩 물어봐요'), findsNothing);
    final progress = tester.widget<ProgressCard>(find.byType(ProgressCard));
    expect((progress.done, progress.total), (2, 2));
  });

  testWidgets('6. 매물을 방문 후보에 저장하고 두 집을 비교해요', (tester) async {
    setScreen(tester);
    await pumpApp(tester);
    await goTab(tester, '방문 후보');
    expect(find.text('방문하려고 담아 둔 집 1곳'), findsOneWidget);
    expect(tester.widget<Button>(find.widgetWithText(Button, '두 집 비교하기')).onTap, isNull);

    await goTab(tester, '매물 탐색');
    await openHanbit(tester);
    await tester.tap(find.text('방문 후보에 저장'));
    await tester.pumpAndSettle();

    // 저장한 뒤에도 매물 상세에 머물고, 버튼이 비교로 바뀌어요.
    expect(find.text('방문 후보에 담았어요.'), findsOneWidget);
    expect(find.text('매물 상세'), findsOneWidget);
    await letToastGo(tester);
    await tester.tap(find.text('후보 비교하기'));
    await tester.pumpAndSettle();

    // 비교는 매물 탐색 탭 안에서 열리고, 뒤로 가면 보던 집으로 돌아와요.
    expect(find.text('후보 조건 비교'), findsOneWidget);
    expect(tester.widget<TabBar>(find.byType(TabBar)).active, 1);
    await tester.tap(find.bySemanticsLabel('뒤로'));
    await tester.pumpAndSettle();
    expect(find.text('매물 상세'), findsOneWidget);

    // 14 방문 후보
    await goTab(tester, '방문 후보');
    expect(find.text('방문하려고 담아 둔 집 2곳'), findsOneWidget);
    expect(find.byType(ListingCard), findsNWidgets(2));
    await tester.tap(find.text('두 집 비교하기'));
    await tester.pumpAndSettle();

    // 05 후보 비교
    expect(find.text('후보 조건 비교'), findsOneWidget);
    expect(find.text('한빛빌 201호'), findsOneWidget);
    expect(find.text('청운하우스 302호'), findsOneWidget);
    expect(find.byType(CompareRow), findsNWidgets(6));
    expect(find.text('수도 포함'), findsOneWidget);
    expect(find.text('중개사 미기재'), findsOneWidget);
    expect(find.text('확인 필요'), findsNWidgets(2));
    expect(find.text('0개'), findsNWidgets(2));
    // 어느 쪽도 강조하지 않고, 합계도 없어요.
    final values = tester.widgetList<Text>(find.textContaining('만')).map((t) => t.style!.color).toSet();
    expect(values.length, 1);
    expect(find.textContaining('57만'), findsNothing);

    await tester.tap(find.text('질문 노트 열기'));
    await tester.pumpAndSettle();
    expect(tester.widget<TabBar>(find.byType(TabBar)).active, 3);
  });

  testWidgets('7. 질문 목록을 글로 복사해 공유해요', (tester) async {
    setScreen(tester);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await pumpApp(
      tester,
      overrides: [
        withStore(storeWith(questions: [sampleQuestion(answer: sampleAnswer, asked: true)])),
      ],
    );
    await goTab(tester, '질문 노트');
    await tester.tap(find.text('목록 공유'));
    await tester.pumpAndSettle();

    final sheet = find.byType(ShareSheet);
    expect(find.descendant(of: sheet, matching: find.text('질문 노트 공유')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('상도동 한빛빌 201호')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('물어봤어요')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('준비 · 방문할 때 등기사항증명서를 같이 보기')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('답변 · $sampleAnswer')), findsOneWidget);

    await tester.tap(find.text('내용 복사'));
    await tester.pumpAndSettle();
    expect(copied, isNotNull);
    expect(copied, contains('상도동 한빛빌 201호'));
    expect(copied, contains('[물어봤어요] $question'));
    expect(copied, contains('답변 · $sampleAnswer'));
    expect(sheet, findsNothing);
    expect(find.text('내용을 복사했어요.'), findsOneWidget);
    await letToastGo(tester);
  });

  testWidgets('8. 질문을 직접 추가하고, 지워요', (tester) async {
    setScreen(tester);
    await pumpApp(
      tester,
      overrides: [
        withStore(storeWith(questions: [sampleQuestion()])),
      ],
    );
    await goTab(tester, '질문 노트');

    await tester.tap(find.text('질문 직접 추가'));
    await tester.pumpAndSettle();
    expect(find.text('상도동 한빛빌 201호에 물어볼 질문'), findsOneWidget);
    expect(tester.widget<Button>(find.widgetWithText(Button, '질문 담기')).onTap, isNull, reason: '빈 질문은 담지 않아요');
    await tester.enterText(find.byType(EditableText), '관리비에 인터넷 요금이 포함되나요?');
    await tester.pumpAndSettle();
    expect(find.text('19 / 200'), findsOneWidget);
    await tester.tap(find.text('질문 담기'));
    await tester.pumpAndSettle();

    // 24 질문을 담은 뒤
    expect(find.byType(QuestionCard), findsNWidgets(2));
    expect(find.text('직접 추가한 질문'), findsOneWidget);
    expect(find.text('/ 2개'), findsOneWidget);
    expect(find.text('질문을 담았어요.'), findsOneWidget);
    await letToastGo(tester);

    // 16 더보기 메뉴 → 17 질문 지우기 확인
    await tester.longPress(find.text('관리비에 인터넷 요금이 포함되나요?'));
    await tester.pumpAndSettle();
    expect(find.byType(ActionSheet), findsOneWidget);
    await tester.tap(find.text('질문 지우기'));
    await tester.pumpAndSettle();
    expect(find.text('이 질문을 지울까요?'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(find.byType(QuestionCard), findsNWidgets(2));

    // 상단 바의 더보기는 마지막으로 만진 질문을 가리켜요.
    await tester.tap(find.bySemanticsLabel('더보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('질문 지우기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('지우기'));
    await tester.pumpAndSettle();
    expect(find.byType(QuestionCard), findsOneWidget);
    expect(find.text('관리비에 인터넷 요금이 포함되나요?'), findsNothing);
    expect(find.text('/ 1개'), findsOneWidget);
    await letToastGo(tester);
  });

  group('기기 저장', () {
    testWidgets('앱을 다시 켜도 담은 질문, 메모, 물어봤는지, 방문 후보가 남아 있어요', (tester) async {
      setScreen(tester);
      SharedPreferences.setMockInitialValues({});
      final store = (await tester.runAsync(() => PrefsUserDataStore.load(initial: initialUserData)))!;
      await pumpApp(tester, overrides: [withStore(store)]);
      await addLoanQuestion(tester);
      await goTab(tester, '질문 노트');
      await tester.tap(find.descendant(of: find.byType(QuestionCard), matching: find.text('답변 메모')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), sampleAnswer);
      await tester.tap(find.text('메모 저장'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('질문 전'));
      await tester.pumpAndSettle();
      await letToastGo(tester);
      // 매물 탐색 탭은 보던 매물 상세를 기억해요. 한 번 더 누르면 홈으로 가요.
      await goTab(tester, '매물 탐색');
      expect(find.text('매물 상세'), findsOneWidget);
      await goTab(tester, '매물 탐색');
      final handle = tester.ensureSemantics();
      await tester.tap(find.bySemanticsLabel('방문 후보에 저장'));
      await tester.pumpAndSettle();
      handle.dispose();

      // 다시 켜요.
      final reloaded = (await tester.runAsync(() => PrefsUserDataStore.load(initial: initialUserData)))!;
      expect(reloaded.current.savedIds, {'cheongun-302', 'hanbit-201'});
      await pumpApp(tester, overrides: [withStore(reloaded)]);
      await goTab(tester, '질문 노트');
      expect(find.text(question), findsOneWidget);
      expect(find.text(sampleAnswer), findsOneWidget);
      expect(tester.widget<QuestionCard>(find.byType(QuestionCard)).state, QuestionCardState.done);
      await goTab(tester, '방문 후보');
      expect(find.text('방문하려고 담아 둔 집 2곳'), findsOneWidget);
    });
  });
}
