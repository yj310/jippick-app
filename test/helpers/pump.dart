import 'dart:io';

import 'package:flutter/material.dart' show MaterialApp;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jippick_app/app/app.dart';
import 'package:jippick_app/app/router.dart';
import 'package:jippick_app/app/routes.dart';
import 'package:jippick_app/data/models/question.dart';
import 'package:jippick_app/data/providers.dart';
import 'package:jippick_app/data/sample/sample_data.dart';
import 'package:jippick_app/data/sample/sample_listing_repository.dart';
import 'package:jippick_app/data/user_data_store.dart';
import 'package:jippick_app/components/components.dart' show TabBar;
import 'package:jippick_app/tokens/tokens.dart';

/// 테스트에서도 Pretendard로 그려요 (없으면 네모 글꼴로 나와요).
Future<void> loadPretendard() async {
  final loader = FontLoader(JippickFont.fontFamilyBase);
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    final bytes = File('assets/fonts/Pretendard-$weight.otf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

/// 컴포넌트 하나를 테마 안에 띄워요.
Future<void> pumpComponent(WidgetTester tester, Widget child, {double width = 343, bool settle = true}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: JippickTheme.light(),
      home: Builder(
        builder: (context) => ColoredBox(
          color: context.colors.bgSurface,
          child: Center(
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// 화면 크기를 pt로 정해요.
void setScreen(WidgetTester tester, {double width = 375, double height = 812, double pixelRatio = 2}) {
  tester.view.devicePixelRatio = pixelRatio;
  tester.view.physicalSize = Size(width, height) * pixelRatio;
  // 위쪽 안전 영역은 Figma의 Status Bar(44)와 같게 둬요.
  tester.view.padding = FakeViewPadding(top: JippickSize.layoutBarStatus * pixelRatio);
  addTearDown(tester.view.reset);
}

/// 앱 전체를 띄워요.
Future<void> pumpApp(
  WidgetTester tester, {
  String initialLocation = Routes.home,
  List overrides = const [],
  bool settle = true,
  SampleSet? sampleSet,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      // 앱을 다시 띄울 때 이전 상태가 남지 않게 해요.
      key: UniqueKey(),
      // 테스트는 Figma 예시 화면의 값으로 해요. 앱의 넉넉한 예시는 따로 확인해요.
      overrides: [sampleSetProvider.overrideWithValue(sampleSet ?? SampleSet.figma), ...overrides],
      child: JippickApp(router: buildRouter(initialLocation: initialLocation)),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// 사용자가 만든 것을 미리 넣어 둔 저장소.
MemoryUserDataStore storeWith({Set<String> saved = const {'cheongun-302'}, List<Question> questions = const []}) =>
    MemoryUserDataStore(UserData(savedIds: saved, questions: questions));

/// Figma 예시 화면의 질문 (융자금 · 추천 질문).
Question sampleQuestion({String? answer, bool asked = false, String? prep = '방문할 때 등기사항증명서를 같이 보기'}) => Question(
  id: 'q1',
  listingId: 'hanbit-201',
  termId: 'loan',
  text: '등기사항증명서에서 근저당권이 설정돼 있는지 함께 볼 수 있나요?',
  prepMemo: prep,
  answerMemo: answer,
  asked: asked,
);

const sampleAnswer = '중개사와 등기사항증명서에서 근저당권 설정 여부를 함께 확인함.';

Object withStore(UserDataStore store) => userDataStoreProvider.overrideWithValue(store);

Object withSimulation({Duration delay = Duration.zero, bool fail = false}) =>
    dataSimulationProvider.overrideWithValue(DataSimulation(delay: delay, fail: fail));

/// Toast가 사라질 때까지 기다려요 (타이머가 남으면 테스트가 실패해요).
Future<void> letToastGo(WidgetTester tester) async {
  await tester.pump(Toasts.visibleFor + const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

Finder tab(String label) => find.descendant(of: find.byType(TabBar), matching: find.text(label));

Future<void> goTab(WidgetTester tester, String label) async {
  await tester.tap(tab(label));
  await tester.pumpAndSettle();
}

/// 이미지가 그려질 때까지 기다려요 (골든용).
Future<void> precacheAppImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pumpAndSettle();
}

Color? decorationColor(WidgetTester tester, Finder finder) {
  final widget = tester.widget(finder);
  final decoration = switch (widget) {
    Container(:final decoration) => decoration,
    AnimatedContainer(:final decoration) => decoration,
    _ => null,
  };
  return (decoration as BoxDecoration?)?.color;
}
