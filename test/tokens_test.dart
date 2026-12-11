import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jippick_app/tokens/tokens.dart';

void main() {
  test(
    '생성된 토큰 파일이 JSON과 같아요 (다시 만들어도 바뀌지 않음)',
    () {
      final before = File(
        'lib/tokens/jippick_tokens.g.dart',
      ).readAsStringSync();
      final result = Process.runSync('dart', [
        'run',
        'tool/generate_tokens.dart',
      ]);
      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(
        File('lib/tokens/jippick_tokens.g.dart').readAsStringSync(),
        before,
      );
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test('이름은 Figma 변수의 코드 이름과 같아요', () {
    expect(JippickColors.light.bgBrand, const Color(0xFFFF6C00));
    expect(JippickColors.light.bgBrand, JippickPrimitive.orange500);
    expect(JippickColors.light.textOnBrand, JippickPrimitive.gray0);
    expect(JippickColors.light.bgScrim, const Color(0x66161616));
    expect(JippickColors.dark.bgPage, JippickPrimitive.dark0);
    expect(JippickSize.space16, 16);
    expect(JippickSize.borderWidth15, 1.5);
    expect(JippickSize.layoutScreenMargin, JippickSize.space16);
    expect(JippickSize.touchTargetMin, 44);
    expect(JippickMotion.motionDurationSlow, const Duration(milliseconds: 320));
  });

  test('텍스트 스타일 15종', () {
    const styles = [
      JippickText.displayL,
      JippickText.displayM,
      JippickText.titleXL,
      JippickText.titleM,
      JippickText.titleS,
      JippickText.bodyM,
      JippickText.bodyMStrong,
      JippickText.bodyS,
      JippickText.labelL,
      JippickText.labelM,
      JippickText.labelS,
      JippickText.labelSStrong,
      JippickText.labelXS,
      JippickText.caption,
      JippickText.captionS,
    ];
    expect(styles.toSet().length, 15);
    for (final s in styles) {
      expect(s.fontFamily, 'Pretendard');
    }
    expect(JippickText.titleS.fontSize, 17);
    expect(JippickText.titleS.height! * 17, closeTo(24, 0.001));
    expect(JippickText.titleS.letterSpacing, closeTo(-0.425, 0.0001));
    expect(JippickText.titleS.fontFeatures, isNotEmpty);
    expect(JippickText.bodyM.fontWeight, FontWeight.w400);
  });
}
