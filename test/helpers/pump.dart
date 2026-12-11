import 'dart:io';

import 'package:flutter/material.dart' show MaterialApp;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jippick_app/app/app.dart';
import 'package:jippick_app/app/router.dart';
import 'package:jippick_app/app/routes.dart';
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
Future<void> pumpComponent(
  WidgetTester tester,
  Widget child, {
  double width = 343,
}) async {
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
  await tester.pumpAndSettle();
}

/// 화면 크기를 pt로 정해요.
void setScreen(
  WidgetTester tester, {
  double width = 375,
  double height = 812,
  double pixelRatio = 2,
}) {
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
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [...overrides],
      child: JippickApp(router: buildRouter(initialLocation: initialLocation)),
    ),
  );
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
