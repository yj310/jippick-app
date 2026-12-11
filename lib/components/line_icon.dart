import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../tokens/tokens.dart';

/// Figma `Icon/*` 라인 아이콘. 파일은 24 그리드 SVG 원본이에요.
enum JippickIcons {
  home('home'),
  question('question'),
  book('book'),
  bookmark('bookmark'),
  share('share'),
  arrowLeft('arrow-left'),
  arrowRight('arrow-right'),
  more('more'),
  pin('pin'),
  walk('walk');

  const JippickIcons(this.fileName);
  final String fileName;

  String get asset => 'assets/icons/$fileName.svg';
}

/// 라인 아이콘 하나. 크기는 icon-size/12·16·20·24만 써요.
///
/// Figma에서는 아이콘을 줄여도 선 굵기가 그대로예요(24·20·16은 icon-stroke/base,
/// 12는 icon-stroke/sm). 그래서 24 그리드 원본의 선 굵기를 크기에 맞춰 다시 계산해요.
class LineIcon extends StatelessWidget {
  const LineIcon(
    this.icon, {
    super.key,
    required this.size,
    required this.color,
  });

  final JippickIcons icon;
  final double size;
  final Color color;

  static const double _grid = JippickSize.iconSize24;

  @override
  Widget build(BuildContext context) {
    final stroke = size <= JippickSize.iconSize12
        ? JippickSize.iconStrokeSm
        : JippickSize.iconStrokeBase;
    return SvgPicture(
      _LineIconLoader(icon.asset, stroke * _grid / size),
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
  }
}

class _LineIconLoader extends SvgAssetLoader {
  const _LineIconLoader(super.assetName, this.strokeWidth);

  final double strokeWidth;

  static final _strokeWidth = RegExp(r'stroke-width="[^"]*"');

  @override
  String provideSvg(ByteData? message) => super
      .provideSvg(message)
      .replaceAll(_strokeWidth, 'stroke-width="$strokeWidth"');

  @override
  SvgCacheKey cacheKey(BuildContext? context) => SvgCacheKey(
    keyData: (assetName, strokeWidth),
    theme: theme,
    colorMapper: colorMapper,
  );

  @override
  bool operator ==(Object other) =>
      other is _LineIconLoader &&
      other.assetName == assetName &&
      other.strokeWidth == strokeWidth;

  @override
  int get hashCode => Object.hash(assetName, strokeWidth);
}
