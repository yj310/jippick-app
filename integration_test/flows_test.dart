import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jippick_app/app/app.dart';
import 'package:jippick_app/components/components.dart';
import 'package:jippick_app/data/providers.dart';
import 'package:jippick_app/data/sample/sample_data.dart';
import 'package:jippick_app/data/user_data_store.dart';

/// 실제 기기(시뮬레이터 · 에뮬레이터)에서 여덟 흐름을 처음부터 끝까지 눌러 봐요.
///
///   flutter test integration_test -d <기기>
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const question = '등기사항증명서에서 근저당권이 설정돼 있는지 함께 볼 수 있나요?';
  const answer = '중개사와 등기사항증명서에서 근저당권 설정 여부를 함께 확인함.';
  const custom = '관리비에 인터넷 요금이 포함되나요?';

  testWidgets('여덟 흐름', (tester) async {
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> toastGone() async {
      await tester.pump(Toasts.visibleFor + const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
    }

    Finder tab(String label) => find.descendant(of: find.byType(TabBar), matching: find.text(label));

    await tester.pumpWidget(
      ProviderScope(
        // Figma 예시 화면의 값으로 흐름을 확인해요.
        overrides: [
          sampleSetProvider.overrideWithValue(SampleSet.figma),
          userDataStoreProvider.overrideWithValue(MemoryUserDataStore()),
        ],
        child: const JippickApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. 홈에서 매물을 눌러 상세로 간다.
    expect(find.text('숭실대 근처 원룸'), findsOneWidget);
    await tap(find.text('상도동 한빛빌 201호'));
    expect(find.text('이 방의 체크포인트'), findsOneWidget);

    // 2. "뜻 보기"로 용어 설명 시트를 열고, 추천 질문을 담는다.
    await tap(find.text('뜻 보기').first);
    expect(find.byType(TermSheet), findsOneWidget);
    await tap(find.text('질문 담기'));
    expect(find.text('이 집의 방문 질문 1개를 담았어요.'), findsOneWidget);

    // 6. 매물을 방문 후보에 저장하고, 두 집을 비교한다.
    await tap(find.text('후보 비교하기'));
    expect(find.text('후보 조건 비교'), findsOneWidget);
    expect(find.byType(CompareRow), findsNWidgets(6));
    expect(find.text('1개'), findsOneWidget);
    await tap(tab('방문 후보'));
    expect(find.text('방문하려고 담아 둔 집 2곳'), findsOneWidget);
    await tap(find.text('두 집 비교하기'));
    await tap(find.text('질문 노트 열기'));

    // 3. 담은 질문이 질문 노트에 그 집 이름 아래 나타난다.
    expect(tester.widget<GroupHeader>(find.byType(GroupHeader)).name, '상도동 한빛빌 201호');
    expect(find.text(question), findsOneWidget);

    // 8. 질문을 직접 추가한다.
    await tap(find.text('질문 직접 추가'));
    await tester.enterText(find.byType(EditableText), custom);
    await tester.pumpAndSettle();
    await tap(find.text('질문 담기'));
    expect(find.byType(QuestionCard), findsNWidgets(2));
    await toastGone();

    // 4. 답변 메모를 적고 "물어봤어요"로 표시한다. 진행 카드의 숫자가 따라 바뀐다.
    await tap(find.descendant(of: find.byType(QuestionCard).first, matching: find.text('답변 메모')));
    await tester.enterText(find.byType(EditableText), answer);
    await tester.pumpAndSettle();
    await tap(find.text('메모 저장'));
    expect(find.text(answer), findsOneWidget);
    await toastGone();
    await tap(find.text('질문 전').first);
    var progress = tester.widget<ProgressCard>(find.byType(ProgressCard));
    expect((progress.done, progress.total), (1, 2));

    // 5. 방문 모드에서 질문을 하나씩 크게 본다.
    await tap(find.text('방문 모드 시작'));
    expect(find.text('하나씩 물어봐요'), findsOneWidget);
    expect(tester.widget<QuestionCard>(find.byType(QuestionCard)).size, QuestionCardSize.large);
    await tap(find.descendant(of: find.byType(BottomCta), matching: find.text('물어봤어요')));
    progress = tester.widget<ProgressCard>(find.byType(ProgressCard));
    expect((progress.done, progress.total), (2, 2));

    // 7. 질문 목록을 글로 복사해 공유한다.
    await tap(find.text('목록 공유'));
    expect(find.byType(ShareSheet), findsOneWidget);
    await tap(find.text('내용 복사'));
    expect(find.byType(ShareSheet), findsNothing);
    await toastGone();

    // 8. 질문을 지운다.
    await tester.longPress(find.text(custom));
    await tester.pumpAndSettle();
    await tap(find.text('질문 지우기'));
    await tap(find.text('지우기'));
    expect(find.byType(QuestionCard), findsOneWidget);
    expect(find.text(custom), findsNothing);
    await toastGone();
  });
}
