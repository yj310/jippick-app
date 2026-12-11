// 집픽 Design System tokens v0.6.0 · 2026-12-11
// tokens/jippick-tokens.json에서 만든 파일. 직접 고치지 말고 JSON을 고친 뒤 다시 만들어요.
//   dart run tool/generate_tokens.dart
// ignore_for_file: constant_identifier_names

import 'package:flutter/animation.dart' show Cubic;
import 'package:flutter/material.dart' show ThemeExtension;
import 'package:flutter/painting.dart';

/// 원시 색. 화면에서는 [JippickColors]를 써요.
abstract final class JippickPrimitive {
  static const orange50 = Color(0xFFFFF3E8);
  static const orange100 = Color(0xFFFFE3CC);
  static const orange200 = Color(0xFFFFC799);
  static const orange300 = Color(0xFFFFA65C);
  static const orange400 = Color(0xFFFF8A2E);
  static const orange500 = Color(0xFFFF6C00);
  static const orange600 = Color(0xFFE05E00);
  static const orange700 = Color(0xFFB84D00);
  static const orange800 = Color(0xFF8A3A00);
  static const orange900 = Color(0xFF4D2100);
  static const gray0 = Color(0xFFFFFFFF);
  static const gray50 = Color(0xFFF4F5F8);
  static const gray100 = Color(0xFFE9EBF0);
  static const gray200 = Color(0xFFD8DBE3);
  static const gray300 = Color(0xFFBFC3CE);
  static const gray400 = Color(0xFF9A9FAD);
  static const gray500 = Color(0xFF6B7080);
  static const gray600 = Color(0xFF555A66);
  static const gray700 = Color(0xFF3A3D46);
  static const gray800 = Color(0xFF25272D);
  static const gray900 = Color(0xFF161616);
  static const dark0 = Color(0xFF0D0D0E);
  static const dark50 = Color(0xFF151517);
  static const dark100 = Color(0xFF1C1C1F);
  static const dark200 = Color(0xFF232327);
  static const dark300 = Color(0xFF2D2D32);
  static const dark400 = Color(0xFF3A3A41);
  static const dark500 = Color(0xFF4E4E56);
  static const dark600 = Color(0xFF787882);
  static const dark650 = Color(0xFF8C8C96);
  static const dark700 = Color(0xFFA8A8B2);
  static const dark800 = Color(0xFFD0D0D6);
  static const dark900 = Color(0xFFF2F2F4);
  static const green50 = Color(0xFFE9F6EE);
  static const green200 = Color(0xFFB4DEC4);
  static const green300 = Color(0xFF6FC79A);
  static const green500 = Color(0xFF2A9D61);
  static const green600 = Color(0xFF1B7A49);
  static const red50 = Color(0xFFFBEEEC);
  static const red200 = Color(0xFFF1C5BF);
  static const red300 = Color(0xFFE8958B);
  static const red500 = Color(0xFFCF574B);
  static const red600 = Color(0xFFB24338);
  static const blue50 = Color(0xFFECF2FB);
  static const blue200 = Color(0xFFC0D4F2);
  static const blue300 = Color(0xFF8FB2EA);
  static const blue500 = Color(0xFF3F74D1);
  static const blue600 = Color(0xFF2D5BAE);
  static const alphaInk40 = Color(0x66161616);
  static const alphaInk60 = Color(0x99161616);
  static const alphaBlack60 = Color(0x99000000);
  static const orangeAlpha10 = Color(0x1AFF6C00);
  static const orangeAlpha18 = Color(0x2EFF6C00);
  static const orangeAlpha30 = Color(0x4DFF6C00);
  static const orangeAlpha50 = Color(0x80FF6C00);
  static const greenAlpha14 = Color(0x242A9D61);
  static const greenAlpha36 = Color(0x5C2A9D61);
  static const redAlpha14 = Color(0x24CF574B);
  static const redAlpha36 = Color(0x5CCF574B);
  static const blueAlpha14 = Color(0x243F74D1);
  static const blueAlpha36 = Color(0x5C3F74D1);
  static const tintDarkOrangeSubtle = Color(0xFF2C1E15);
  static const tintDarkOrangeSoft = Color(0xFF3F2513);
  static const tintDarkOrangeBorder = Color(0xFF5B2F10);
  static const tintDarkOrangeBorderStrong = Color(0xFF8A410C);
  static const tintDarkGreenBg = Color(0xFF182821);
  static const tintDarkGreenBorder = Color(0xFF1D4632);
  static const tintDarkRedBg = Color(0xFF2F1E1E);
  static const tintDarkRedBorder = Color(0xFF582D2A);
  static const tintDarkBlueBg = Color(0xFF1B2231);
  static const tintDarkBlueBorder = Color(0xFF24375A);
}

/// 역할 색. [JippickColors.light]와 [JippickColors.dark] 가운데 하나를 테마로 전달해요.
class JippickColors extends ThemeExtension<JippickColors> {
  const JippickColors({
    required this.bgPage,
    required this.bgSurface,
    required this.bgElevated,
    required this.bgSubtle,
    required this.bgMuted,
    required this.bgInverse,
    required this.bgInversePressed,
    required this.bgBrand,
    required this.bgBrandPressed,
    required this.bgBrandSubtle,
    required this.bgBrandSoft,
    required this.bgDisabled,
    required this.bgScrim,
    required this.bgTag,
    required this.bgOnBrand,
    required this.bgSuccess,
    required this.bgDanger,
    required this.bgInfo,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.textInverse,
    required this.textOnBrand,
    required this.textOnLight,
    required this.textBrand,
    required this.textCaution,
    required this.textSuccess,
    required this.textDanger,
    required this.textInfo,
    required this.borderDefault,
    required this.borderSubtle,
    required this.borderStrong,
    required this.borderDashed,
    required this.borderBrand,
    required this.borderBrandSoft,
    required this.borderCaution,
    required this.borderSuccess,
    required this.borderDanger,
    required this.borderInfo,
    required this.borderFocus,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.iconBrand,
    required this.iconInverse,
  });

  final Color bgPage;
  final Color bgSurface;
  final Color bgElevated;
  final Color bgSubtle;
  final Color bgMuted;
  final Color bgInverse;
  final Color bgInversePressed;
  final Color bgBrand;
  final Color bgBrandPressed;
  final Color bgBrandSubtle;
  final Color bgBrandSoft;
  final Color bgDisabled;
  final Color bgScrim;
  final Color bgTag;
  final Color bgOnBrand;
  final Color bgSuccess;
  final Color bgDanger;
  final Color bgInfo;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisabled;
  final Color textInverse;
  final Color textOnBrand;
  final Color textOnLight;
  final Color textBrand;
  final Color textCaution;
  final Color textSuccess;
  final Color textDanger;
  final Color textInfo;
  final Color borderDefault;
  final Color borderSubtle;
  final Color borderStrong;
  final Color borderDashed;
  final Color borderBrand;
  final Color borderBrandSoft;
  final Color borderCaution;
  final Color borderSuccess;
  final Color borderDanger;
  final Color borderInfo;
  final Color borderFocus;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color iconBrand;
  final Color iconInverse;

  static const light = JippickColors(
    bgPage: JippickPrimitive.gray50,
    bgSurface: JippickPrimitive.gray0,
    bgElevated: JippickPrimitive.gray0,
    bgSubtle: JippickPrimitive.gray50,
    bgMuted: JippickPrimitive.gray100,
    bgInverse: JippickPrimitive.gray900,
    bgInversePressed: JippickPrimitive.gray700,
    bgBrand: JippickPrimitive.orange500,
    bgBrandPressed: JippickPrimitive.orange600,
    bgBrandSubtle: JippickPrimitive.orange50,
    bgBrandSoft: JippickPrimitive.orange100,
    bgDisabled: JippickPrimitive.gray100,
    bgScrim: JippickPrimitive.alphaInk40,
    bgTag: JippickPrimitive.alphaInk60,
    bgOnBrand: JippickPrimitive.gray0,
    bgSuccess: JippickPrimitive.green50,
    bgDanger: JippickPrimitive.red50,
    bgInfo: JippickPrimitive.blue50,
    textPrimary: JippickPrimitive.gray900,
    textSecondary: JippickPrimitive.gray600,
    textTertiary: JippickPrimitive.gray500,
    textDisabled: JippickPrimitive.gray300,
    textInverse: JippickPrimitive.gray0,
    textOnBrand: JippickPrimitive.gray0,
    textOnLight: JippickPrimitive.gray900,
    textBrand: JippickPrimitive.orange700,
    textCaution: JippickPrimitive.orange800,
    textSuccess: JippickPrimitive.green600,
    textDanger: JippickPrimitive.red600,
    textInfo: JippickPrimitive.blue600,
    borderDefault: JippickPrimitive.gray200,
    borderSubtle: JippickPrimitive.gray100,
    borderStrong: JippickPrimitive.gray900,
    borderDashed: JippickPrimitive.gray500,
    borderBrand: JippickPrimitive.orange600,
    borderBrandSoft: JippickPrimitive.orange200,
    borderCaution: JippickPrimitive.orange300,
    borderSuccess: JippickPrimitive.green200,
    borderDanger: JippickPrimitive.red200,
    borderInfo: JippickPrimitive.blue200,
    borderFocus: JippickPrimitive.orange600,
    iconPrimary: JippickPrimitive.gray900,
    iconSecondary: JippickPrimitive.gray500,
    iconBrand: JippickPrimitive.orange600,
    iconInverse: JippickPrimitive.gray0,
  );

  static const dark = JippickColors(
    bgPage: JippickPrimitive.dark0,
    bgSurface: JippickPrimitive.dark50,
    bgElevated: JippickPrimitive.dark100,
    bgSubtle: JippickPrimitive.dark200,
    bgMuted: JippickPrimitive.dark300,
    bgInverse: JippickPrimitive.dark900,
    bgInversePressed: JippickPrimitive.dark800,
    bgBrand: JippickPrimitive.orange500,
    bgBrandPressed: JippickPrimitive.orange600,
    bgBrandSubtle: JippickPrimitive.tintDarkOrangeSubtle,
    bgBrandSoft: JippickPrimitive.tintDarkOrangeSoft,
    bgDisabled: JippickPrimitive.dark200,
    bgScrim: JippickPrimitive.alphaBlack60,
    bgTag: JippickPrimitive.alphaInk60,
    bgOnBrand: JippickPrimitive.gray0,
    bgSuccess: JippickPrimitive.tintDarkGreenBg,
    bgDanger: JippickPrimitive.tintDarkRedBg,
    bgInfo: JippickPrimitive.tintDarkBlueBg,
    textPrimary: JippickPrimitive.dark900,
    textSecondary: JippickPrimitive.dark700,
    textTertiary: JippickPrimitive.dark650,
    textDisabled: JippickPrimitive.dark500,
    textInverse: JippickPrimitive.dark0,
    textOnBrand: JippickPrimitive.gray0,
    textOnLight: JippickPrimitive.gray900,
    textBrand: JippickPrimitive.orange400,
    textCaution: JippickPrimitive.orange300,
    textSuccess: JippickPrimitive.green300,
    textDanger: JippickPrimitive.red300,
    textInfo: JippickPrimitive.blue300,
    borderDefault: JippickPrimitive.dark300,
    borderSubtle: JippickPrimitive.dark200,
    borderStrong: JippickPrimitive.dark800,
    borderDashed: JippickPrimitive.dark600,
    borderBrand: JippickPrimitive.orange500,
    borderBrandSoft: JippickPrimitive.tintDarkOrangeBorder,
    borderCaution: JippickPrimitive.tintDarkOrangeBorderStrong,
    borderSuccess: JippickPrimitive.tintDarkGreenBorder,
    borderDanger: JippickPrimitive.tintDarkRedBorder,
    borderInfo: JippickPrimitive.tintDarkBlueBorder,
    borderFocus: JippickPrimitive.orange400,
    iconPrimary: JippickPrimitive.dark900,
    iconSecondary: JippickPrimitive.dark650,
    iconBrand: JippickPrimitive.orange500,
    iconInverse: JippickPrimitive.dark0,
  );

  @override
  JippickColors copyWith({
    Color? bgPage,
    Color? bgSurface,
    Color? bgElevated,
    Color? bgSubtle,
    Color? bgMuted,
    Color? bgInverse,
    Color? bgInversePressed,
    Color? bgBrand,
    Color? bgBrandPressed,
    Color? bgBrandSubtle,
    Color? bgBrandSoft,
    Color? bgDisabled,
    Color? bgScrim,
    Color? bgTag,
    Color? bgOnBrand,
    Color? bgSuccess,
    Color? bgDanger,
    Color? bgInfo,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textDisabled,
    Color? textInverse,
    Color? textOnBrand,
    Color? textOnLight,
    Color? textBrand,
    Color? textCaution,
    Color? textSuccess,
    Color? textDanger,
    Color? textInfo,
    Color? borderDefault,
    Color? borderSubtle,
    Color? borderStrong,
    Color? borderDashed,
    Color? borderBrand,
    Color? borderBrandSoft,
    Color? borderCaution,
    Color? borderSuccess,
    Color? borderDanger,
    Color? borderInfo,
    Color? borderFocus,
    Color? iconPrimary,
    Color? iconSecondary,
    Color? iconBrand,
    Color? iconInverse,
  }) {
    return JippickColors(
      bgPage: bgPage ?? this.bgPage,
      bgSurface: bgSurface ?? this.bgSurface,
      bgElevated: bgElevated ?? this.bgElevated,
      bgSubtle: bgSubtle ?? this.bgSubtle,
      bgMuted: bgMuted ?? this.bgMuted,
      bgInverse: bgInverse ?? this.bgInverse,
      bgInversePressed: bgInversePressed ?? this.bgInversePressed,
      bgBrand: bgBrand ?? this.bgBrand,
      bgBrandPressed: bgBrandPressed ?? this.bgBrandPressed,
      bgBrandSubtle: bgBrandSubtle ?? this.bgBrandSubtle,
      bgBrandSoft: bgBrandSoft ?? this.bgBrandSoft,
      bgDisabled: bgDisabled ?? this.bgDisabled,
      bgScrim: bgScrim ?? this.bgScrim,
      bgTag: bgTag ?? this.bgTag,
      bgOnBrand: bgOnBrand ?? this.bgOnBrand,
      bgSuccess: bgSuccess ?? this.bgSuccess,
      bgDanger: bgDanger ?? this.bgDanger,
      bgInfo: bgInfo ?? this.bgInfo,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisabled: textDisabled ?? this.textDisabled,
      textInverse: textInverse ?? this.textInverse,
      textOnBrand: textOnBrand ?? this.textOnBrand,
      textOnLight: textOnLight ?? this.textOnLight,
      textBrand: textBrand ?? this.textBrand,
      textCaution: textCaution ?? this.textCaution,
      textSuccess: textSuccess ?? this.textSuccess,
      textDanger: textDanger ?? this.textDanger,
      textInfo: textInfo ?? this.textInfo,
      borderDefault: borderDefault ?? this.borderDefault,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      borderDashed: borderDashed ?? this.borderDashed,
      borderBrand: borderBrand ?? this.borderBrand,
      borderBrandSoft: borderBrandSoft ?? this.borderBrandSoft,
      borderCaution: borderCaution ?? this.borderCaution,
      borderSuccess: borderSuccess ?? this.borderSuccess,
      borderDanger: borderDanger ?? this.borderDanger,
      borderInfo: borderInfo ?? this.borderInfo,
      borderFocus: borderFocus ?? this.borderFocus,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      iconBrand: iconBrand ?? this.iconBrand,
      iconInverse: iconInverse ?? this.iconInverse,
    );
  }

  @override
  JippickColors lerp(JippickColors? other, double t) {
    if (other == null) return this;
    return JippickColors(
      bgPage: Color.lerp(bgPage, other.bgPage, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      bgSubtle: Color.lerp(bgSubtle, other.bgSubtle, t)!,
      bgMuted: Color.lerp(bgMuted, other.bgMuted, t)!,
      bgInverse: Color.lerp(bgInverse, other.bgInverse, t)!,
      bgInversePressed: Color.lerp(
        bgInversePressed,
        other.bgInversePressed,
        t,
      )!,
      bgBrand: Color.lerp(bgBrand, other.bgBrand, t)!,
      bgBrandPressed: Color.lerp(bgBrandPressed, other.bgBrandPressed, t)!,
      bgBrandSubtle: Color.lerp(bgBrandSubtle, other.bgBrandSubtle, t)!,
      bgBrandSoft: Color.lerp(bgBrandSoft, other.bgBrandSoft, t)!,
      bgDisabled: Color.lerp(bgDisabled, other.bgDisabled, t)!,
      bgScrim: Color.lerp(bgScrim, other.bgScrim, t)!,
      bgTag: Color.lerp(bgTag, other.bgTag, t)!,
      bgOnBrand: Color.lerp(bgOnBrand, other.bgOnBrand, t)!,
      bgSuccess: Color.lerp(bgSuccess, other.bgSuccess, t)!,
      bgDanger: Color.lerp(bgDanger, other.bgDanger, t)!,
      bgInfo: Color.lerp(bgInfo, other.bgInfo, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      textInverse: Color.lerp(textInverse, other.textInverse, t)!,
      textOnBrand: Color.lerp(textOnBrand, other.textOnBrand, t)!,
      textOnLight: Color.lerp(textOnLight, other.textOnLight, t)!,
      textBrand: Color.lerp(textBrand, other.textBrand, t)!,
      textCaution: Color.lerp(textCaution, other.textCaution, t)!,
      textSuccess: Color.lerp(textSuccess, other.textSuccess, t)!,
      textDanger: Color.lerp(textDanger, other.textDanger, t)!,
      textInfo: Color.lerp(textInfo, other.textInfo, t)!,
      borderDefault: Color.lerp(borderDefault, other.borderDefault, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      borderDashed: Color.lerp(borderDashed, other.borderDashed, t)!,
      borderBrand: Color.lerp(borderBrand, other.borderBrand, t)!,
      borderBrandSoft: Color.lerp(borderBrandSoft, other.borderBrandSoft, t)!,
      borderCaution: Color.lerp(borderCaution, other.borderCaution, t)!,
      borderSuccess: Color.lerp(borderSuccess, other.borderSuccess, t)!,
      borderDanger: Color.lerp(borderDanger, other.borderDanger, t)!,
      borderInfo: Color.lerp(borderInfo, other.borderInfo, t)!,
      borderFocus: Color.lerp(borderFocus, other.borderFocus, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconSecondary: Color.lerp(iconSecondary, other.iconSecondary, t)!,
      iconBrand: Color.lerp(iconBrand, other.iconBrand, t)!,
      iconInverse: Color.lerp(iconInverse, other.iconInverse, t)!,
    );
  }
}

/// 간격, 모서리, 선 굵기, 아이콘 크기, 레이아웃 수치.
abstract final class JippickSize {
  static const double space0 = 0;
  static const double space2 = 2;
  static const double space4 = 4;
  static const double space6 = 6;
  static const double space8 = 8;
  static const double space10 = 10;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space40 = 40;
  static const double space48 = 48;
  static const double space64 = 64;
  static const double radiusNone = 0;
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;
  static const double radiusFull = 999;
  static const double borderWidth1 = 1;
  static const double borderWidth15 = 1.5;
  static const double borderWidth2 = 2;
  static const double iconSize12 = 12;
  static const double iconSize16 = 16;
  static const double iconSize20 = 20;
  static const double iconSize24 = 24;
  static const double iconStrokeBase = 1.75;
  static const double iconStrokeSm = 1.25;
  static const double touchTargetMin = 44;
  static const int opacityDisabled = 40;
  static const int opacityScrim = 40;
  static const double layoutScreenWidth = 375;
  static const double layoutScreenMargin = space16;
  static const double layoutSheetMargin = space20;
  static const double layoutSectionGap = space16;
  static const double layoutBarStatus = 44;
  static const double layoutBarTop = 52;
  static const double layoutBarTab = 64;
  static const double layoutBarHomeIndicator = 34;
  static const int zBase = 0;
  static const int zSticky = 100;
  static const int zScrim = 200;
  static const int zSheet = 300;
  static const int zDialog = 400;
  static const int zToast = 500;
}

/// 움직임. 시간은 ms 값으로 만든 [Duration]이에요.
abstract final class JippickMotion {
  static const motionDurationFast = Duration(milliseconds: 120);
  static const motionDurationBase = Duration(milliseconds: 200);
  static const motionDurationSlow = Duration(milliseconds: 320);
  static const motionEasingStandard = Cubic(0.2, 0, 0, 1);
  static const motionEasingEnter = Cubic(0, 0, 0, 1);
  static const motionEasingExit = Cubic(0.3, 0, 1, 1);
}

/// 글꼴 원시 값.
abstract final class JippickFont {
  static const fontFamilyBase = 'Pretendard';
  static const fontWeightRegular = FontWeight.w400;
  static const fontWeightMedium = FontWeight.w500;
  static const fontWeightBold = FontWeight.w700;
  static const double fontSize40 = 40;
  static const double fontSize32 = 32;
  static const double fontSize26 = 26;
  static const double fontSize20 = 20;
  static const double fontSize17 = 17;
  static const double fontSize16 = 16;
  static const double fontSize14 = 14;
  static const double fontSize13 = 13;
  static const double fontSize12 = 12;
  static const double fontSize11 = 11;
  static const double fontLineHeight48 = 48;
  static const double fontLineHeight40 = 40;
  static const double fontLineHeight34 = 34;
  static const double fontLineHeight28 = 28;
  static const double fontLineHeight24 = 24;
  static const double fontLineHeight22 = 22;
  static const double fontLineHeight20 = 20;
  static const double fontLineHeight18 = 18;
  static const double fontLineHeight16 = 16;
  static const double fontLineHeight14 = 14;
}

/// 텍스트 스타일 15종. 이름은 Figma 스타일 이름과 같아요 (Body/M Strong → bodyMStrong).
/// 색은 들어 있지 않아요. 쓰는 곳에서 [JippickColors]의 text/* 색을 입혀요.
abstract final class JippickText {
  /// Display/L · 40/48 · 700 · -2.5%
  static const displayL = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize40,
    height: JippickFont.fontLineHeight48 / JippickFont.fontSize40,
    fontWeight: FontWeight.w700,
    letterSpacing: -1,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Display/M · 32/40 · 700 · -2.5%
  static const displayM = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize32,
    height: JippickFont.fontLineHeight40 / JippickFont.fontSize32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Title/XL · 26/34 · 700 · -2%
  static const titleXL = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize26,
    height: JippickFont.fontLineHeight34 / JippickFont.fontSize26,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.52,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Title/M · 20/28 · 700 · -2.5%
  static const titleM = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize20,
    height: JippickFont.fontLineHeight28 / JippickFont.fontSize20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Title/S · 17/24 · 700 · -2.5%
  static const titleS = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize17,
    height: JippickFont.fontLineHeight24 / JippickFont.fontSize17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.425,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: [FontFeature.tabularFigures(), FontFeature.liningFigures()],
  );

  /// Body/M · 14/22 · 400 · -0.5%
  static const bodyM = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize14,
    height: JippickFont.fontLineHeight22 / JippickFont.fontSize14,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.07,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Body/M Strong · 14/22 · 700 · -0.5%
  static const bodyMStrong = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize14,
    height: JippickFont.fontLineHeight22 / JippickFont.fontSize14,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.07,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: [FontFeature.tabularFigures(), FontFeature.liningFigures()],
  );

  /// Body/S · 13/20 · 400 · -0.5%
  static const bodyS = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize13,
    height: JippickFont.fontLineHeight20 / JippickFont.fontSize13,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.065,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Label/L · 16/20 · 700 · -0.5%
  static const labelL = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize16,
    height: JippickFont.fontLineHeight20 / JippickFont.fontSize16,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.08,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Label/M · 14/18 · 500 · -0.5%
  static const labelM = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize14,
    height: JippickFont.fontLineHeight18 / JippickFont.fontSize14,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.07,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Label/S · 12/16 · 500 · 0%
  static const labelS = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize12,
    height: JippickFont.fontLineHeight16 / JippickFont.fontSize12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Label/S Strong · 12/16 · 700 · -0.5%
  static const labelSStrong = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize12,
    height: JippickFont.fontLineHeight16 / JippickFont.fontSize12,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.06,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: [FontFeature.tabularFigures(), FontFeature.liningFigures()],
  );

  /// Label/XS · 11/14 · 700 · -0.5%
  static const labelXS = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize11,
    height: JippickFont.fontLineHeight14 / JippickFont.fontSize11,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.055,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Caption · 12/16 · 400 · 0%
  static const caption = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize12,
    height: JippickFont.fontLineHeight16 / JippickFont.fontSize12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: [FontFeature.tabularFigures(), FontFeature.liningFigures()],
  );

  /// Caption/S · 11/14 · 400 · 0%
  static const captionS = TextStyle(
    fontFamily: JippickFont.fontFamilyBase,
    fontSize: JippickFont.fontSize11,
    height: JippickFont.fontLineHeight14 / JippickFont.fontSize11,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: [FontFeature.tabularFigures(), FontFeature.liningFigures()],
  );
}

/// 그림자.
abstract final class JippickShadow {
  static const shadowSm = BoxShadow(
    offset: Offset(0, 1),
    blurRadius: 3,
    spreadRadius: 0,
    color: Color(0x14161616),
  );
  static const shadowMd = BoxShadow(
    offset: Offset(0, 6),
    blurRadius: 16,
    spreadRadius: 0,
    color: Color(0x1A161616),
  );
  static const shadowSheet = BoxShadow(
    offset: Offset(0, -4),
    blurRadius: 24,
    spreadRadius: 0,
    color: Color(0x24161616),
  );
}
