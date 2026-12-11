import 'package:flutter/material.dart';

import 'jippick_tokens.g.dart';

/// 토큰을 [ThemeData]에 실어 전달해요. 위젯은 `context.colors`로 꺼내 써요.
abstract final class JippickTheme {
  static ThemeData light() => _build(JippickColors.light, Brightness.light);

  static ThemeData _build(JippickColors colors, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      fontFamily: JippickFont.fontFamilyBase,
      scaffoldBackgroundColor: colors.bgSurface,
      splashFactory: NoSplash.splashFactory,
      extensions: [colors],
    );
  }
}

extension JippickThemeContext on BuildContext {
  /// 역할 색 (bg/*, text/*, border/*, icon/*).
  JippickColors get colors => Theme.of(this).extension<JippickColors>()!;
}
