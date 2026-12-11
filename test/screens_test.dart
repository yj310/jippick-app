import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jippick_app/components/components.dart';
import 'package:jippick_app/data/models/question.dart';

import 'helpers/pump.dart';

typedef _Act = Future<void> Function(WidgetTester tester);

class _Scene {
  const _Scene(this.name, this.location, {this.overrides, this.act, this.settle = true});

  /// 골든 파일 이름이자 Figma 화면 번호.
  final String name;
  final String location;
  final List<Object> Function()? overrides;
  final _Act? act;

  /// 로딩 화면은 멈추지 않으니 기다리지 않아요.
  final bool settle;
}

const _both = {'hanbit-201', 'cheongun-302'};
const _slow = Duration(seconds: 5);

Future<void> _tapText(WidgetTester tester, String text, {bool last = false}) async {
  final finder = find.text(text);
  await tester.ensureVisible(last ? finder.last : finder.first);
  await tester.pumpAndSettle();
  await tester.tap(last ? finder.last : finder.first);
  await tester.pumpAndSettle();
}

final _custom = Question(id: 'q2', listingId: 'hanbit-201', text: '관리비에 인터넷 요금이 포함되나요?');

final _scenes = <_Scene>[
  const _Scene('01_home', '/'),
  _Scene('09_home_loading', '/', overrides: () => [withSimulation(delay: _slow)], settle: false),
  _Scene('10_home_error', '/', overrides: () => [withSimulation(fail: true)]),
  _Scene(
    '13_search',
    '/search',
    act: (t) async {
      await t.enterText(find.byType(EditableText), '상도동');
      await t.pumpAndSettle();
    },
  ),
  _Scene(
    '29_search_empty',
    '/search',
    act: (t) async {
      await t.enterText(find.byType(EditableText), '신림동 투룸');
      await t.pumpAndSettle();
    },
  ),
  const _Scene('02_detail', '/listing/hanbit-201'),
  const _Scene('18_detail_cheongun', '/listing/cheongun-302'),
  _Scene(
    '04_detail_added',
    '/listing/hanbit-201',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion()])),
    ],
  ),
  _Scene('26_detail_loading', '/listing/hanbit-201', overrides: () => [withSimulation(delay: _slow)], settle: false),
  _Scene('27_detail_error', '/listing/hanbit-201', overrides: () => [withSimulation(fail: true)]),
  _Scene('03_term_sheet', '/listing/hanbit-201', act: (t) => _tapText(t, '뜻 보기')),
  _Scene('14_candidates', '/candidates', overrides: () => [withStore(storeWith(saved: _both))]),
  _Scene('28_candidates_empty', '/candidates', overrides: () => [withStore(storeWith(saved: {}))]),
  _Scene(
    '05_compare',
    '/candidates/compare',
    overrides: () => [
      withStore(storeWith(saved: _both, questions: [sampleQuestion()])),
    ],
  ),
  const _Scene('08_questions_empty', '/questions'),
  _Scene(
    '19_questions_open',
    '/questions',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion()])),
    ],
  ),
  _Scene(
    '20_questions_memo_only',
    '/questions',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion(answer: sampleAnswer)])),
    ],
  ),
  _Scene(
    '21_questions_asked_only',
    '/questions',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion(asked: true)])),
    ],
  ),
  _Scene(
    '06_questions_done',
    '/questions',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion(answer: sampleAnswer, asked: true)])),
    ],
  ),
  _Scene(
    '24_questions_two',
    '/questions',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion(), _custom])),
    ],
  ),
  _Scene(
    '23_visit_mode',
    '/questions/visit',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion()])),
    ],
  ),
  _Scene(
    '15_answer_memo_sheet',
    '/questions',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion()])),
    ],
    act: (t) async {
      final memo = find.descendant(of: find.byType(QuestionCard), matching: find.text('답변 메모'));
      await t.ensureVisible(memo);
      await t.pumpAndSettle();
      await t.tap(memo);
      await t.pumpAndSettle();
    },
  ),
  _Scene(
    'add_question_sheet',
    '/questions',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion()])),
    ],
    act: (t) async {
      await _tapText(t, '질문 직접 추가');
      await t.enterText(find.byType(EditableText), '관리비에 인터넷 요금이 포함되나요?');
      await t.pumpAndSettle();
    },
  ),
  _Scene(
    '07_share_sheet',
    '/questions',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion(answer: sampleAnswer, asked: true)])),
    ],
    act: (t) => _tapText(t, '목록 공유'),
  ),
  _Scene(
    '16_action_sheet',
    '/questions',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion(answer: sampleAnswer, asked: true)])),
    ],
    act: (t) async {
      await t.longPress(find.byType(QuestionCard));
      await t.pumpAndSettle();
    },
  ),
  _Scene(
    '17_remove_dialog',
    '/questions',
    overrides: () => [
      withStore(storeWith(questions: [sampleQuestion(answer: sampleAnswer, asked: true)])),
    ],
    act: (t) async {
      await t.longPress(find.byType(QuestionCard));
      await t.pumpAndSettle();
      await _tapText(t, '질문 지우기');
    },
  ),
  const _Scene('22_glossary', '/glossary'),
  _Scene('30_glossary_rights', '/glossary', act: (t) => _tapText(t, '권리')),
  _Scene('31_glossary_contract', '/glossary', act: (t) => _tapText(t, '계약')),
];

Future<void> _show(WidgetTester tester, _Scene scene) async {
  await pumpApp(
    tester,
    initialLocation: scene.location,
    overrides: scene.overrides?.call() ?? const [],
    settle: scene.settle,
  );
  if (!scene.settle) await tester.pump(const Duration(milliseconds: 400));
  await scene.act?.call(tester);
}

Future<void> _finish(WidgetTester tester, _Scene scene) async {
  // 남은 타이머(지연 흉내, Toast)를 흘려보내요.
  await tester.pump(_slow + const Duration(seconds: 1));
  await tester.pump(_slow + const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 4));
}

void main() {
  setUpAll(loadPretendard);

  group('화면이 깨지지 않아요', () {
    for (final scene in _scenes) {
      for (final width in [320.0, 375.0, 430.0]) {
        testWidgets('${scene.name} · ${width.toInt()}pt', (tester) async {
          setScreen(tester, width: width);
          await _show(tester, scene);
          expect(tester.takeException(), isNull);
          await _finish(tester, scene);
        });
      }

      testWidgets('${scene.name} · 320pt · 글자 2배', (tester) async {
        setScreen(tester, width: 320);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _show(tester, scene);
        expect(tester.takeException(), isNull);
        await _finish(tester, scene);
      });
    }
  });

  group('골든 · 375pt', () {
    for (final scene in _scenes) {
      testWidgets(scene.name, (tester) async {
        setScreen(tester);
        await _show(tester, scene);
        if (scene.settle) await precacheAppImages(tester);
        await expectLater(find.byType(Directionality).first, matchesGoldenFile('goldens/${scene.name}.png'));
        await _finish(tester, scene);
      });
    }
  });
}
