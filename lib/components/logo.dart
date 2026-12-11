import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/jippick_assets.dart';

/// Figma `Logo/Horizontal` — 심볼 + 워드마크 + 점.
class LogoHorizontal extends StatelessWidget {
  const LogoHorizontal({super.key, required this.semanticLabel, this.height = topBarHeight});

  final String semanticLabel;

  /// Top Bar 안에서의 크기 (Figma 74.54 × 29).
  static const double topBarHeight = 29;
  final double height;
  static const double _aspect = 74.5437 / 29;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      JippickImages.logoHorizontal,
      height: height,
      width: height * _aspect,
      semanticsLabel: semanticLabel,
    );
  }
}
