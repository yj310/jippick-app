// tokens/jippick-tokens.json → lib/tokens/jippick_tokens.g.dart
//
//   dart run tool/generate_tokens.dart
//
// 이름은 Figma 변수의 코드 이름과 같아요 (bg/brand → bgBrand, space/16 → space16).
import 'dart:convert';
import 'dart:io';

const _input = 'tokens/jippick-tokens.json';
const _output = 'lib/tokens/jippick_tokens.g.dart';

void main() {
  final json =
      jsonDecode(File(_input).readAsStringSync()) as Map<String, dynamic>;
  final meta = json[r'$meta'] as Map<String, dynamic>;
  final primitives = (json['primitives'] as Map<String, dynamic>)
      .cast<String, String>();
  final color = json['color'] as Map<String, dynamic>;
  final size = json['size'] as Map<String, dynamic>;
  final typography = json['typography'] as Map<String, dynamic>;
  final textStyles = json['textStyles'] as Map<String, dynamic>;
  final shadows = json['shadows'] as Map<String, dynamic>;
  final motion = json['motion'] as Map<String, dynamic>;

  final b = StringBuffer()
    ..writeln(
      '// 집픽 Design System tokens v${meta['version']} · ${meta['date']}',
    )
    ..writeln('// $_input에서 만든 파일. 직접 고치지 말고 JSON을 고친 뒤 다시 만들어요.')
    ..writeln('//   dart run tool/generate_tokens.dart')
    ..writeln('// ignore_for_file: constant_identifier_names')
    ..writeln()
    ..writeln("import 'package:flutter/animation.dart' show Cubic;")
    ..writeln("import 'package:flutter/material.dart' show ThemeExtension;")
    ..writeln("import 'package:flutter/painting.dart';")
    ..writeln();

  // ── Primitives
  b.writeln('/// 원시 색. 화면에서는 [JippickColors]를 써요.');
  b.writeln('abstract final class JippickPrimitive {');
  primitives.forEach((name, hex) {
    b.writeln('  static const ${_camel(name)} = ${_color(hex)};');
  });
  b.writeln('}\n');

  // ── Semantic colors
  final names = color.keys.map(_camel).toList();
  b.writeln(
    '/// 역할 색. [JippickColors.light]와 [JippickColors.dark] 가운데 하나를 테마로 전달해요.',
  );
  b.writeln('class JippickColors extends ThemeExtension<JippickColors> {');
  b.writeln('  const JippickColors({');
  for (final n in names) {
    b.writeln('    required this.$n,');
  }
  b.writeln('  });\n');
  for (final n in names) {
    b.writeln('  final Color $n;');
  }
  for (final mode in ['light', 'dark']) {
    b.writeln('\n  static const $mode = JippickColors(');
    color.forEach((name, modes) {
      b.writeln(
        '    ${_camel(name)}: ${_ref((modes as Map)[mode] as String, 'JippickPrimitive')},',
      );
    });
    b.writeln('  );');
  }
  b.writeln('\n  @override');
  b.writeln('  JippickColors copyWith({');
  for (final n in names) {
    b.writeln('    Color? $n,');
  }
  b.writeln('  }) {');
  b.writeln('    return JippickColors(');
  for (final n in names) {
    b.writeln('      $n: $n ?? this.$n,');
  }
  b.writeln('    );\n  }\n');
  b.writeln('  @override');
  b.writeln('  JippickColors lerp(JippickColors? other, double t) {');
  b.writeln('    if (other == null) return this;');
  b.writeln('    return JippickColors(');
  for (final n in names) {
    b.writeln('      $n: Color.lerp($n, other.$n, t)!,');
  }
  b.writeln('    );\n  }\n}\n');

  // ── Size
  b.writeln('/// 간격, 모서리, 선 굵기, 아이콘 크기, 레이아웃 수치.');
  b.writeln('abstract final class JippickSize {');
  size.forEach((name, value) {
    final id = _camel(name);
    if (value is String) {
      b.writeln('  static const double $id = ${_ref(value, null)};');
    } else if (name.startsWith('z/') || name.startsWith('opacity/')) {
      b.writeln('  static const int $id = $value;');
    } else {
      b.writeln('  static const double $id = $value;');
    }
  });
  b.writeln('}\n');

  // ── Motion
  b.writeln('/// 움직임. 시간은 ms 값으로 만든 [Duration]이에요.');
  b.writeln('abstract final class JippickMotion {');
  motion.forEach((name, value) {
    final id = _camel(name);
    if (value is num) {
      b.writeln('  static const $id = Duration(milliseconds: $value);');
    } else {
      final m = RegExp(r'cubic-bezier\(([^)]+)\)').firstMatch(value as String)!;
      b.writeln('  static const $id = Cubic(${m.group(1)});');
    }
  });
  b.writeln('}\n');

  // ── Font
  b.writeln('/// 글꼴 원시 값.');
  b.writeln('abstract final class JippickFont {');
  b.writeln(
    "  static const fontFamilyBase = '${typography['font/family/base']}';",
  );
  for (final w in ['regular', 'medium', 'bold']) {
    b.writeln(
      '  static const fontWeight${_cap(w)} = FontWeight.w${typography['font/weight/$w']};',
    );
  }
  for (final s in typography['font/size'] as List) {
    b.writeln('  static const double fontSize$s = $s;');
  }
  for (final s in typography['font/line-height'] as List) {
    b.writeln('  static const double fontLineHeight$s = $s;');
  }
  b.writeln('}\n');

  // ── Text styles
  b.writeln(
    '/// 텍스트 스타일 ${textStyles.length}종. 이름은 Figma 스타일 이름과 같아요 (Body/M Strong → bodyMStrong).',
  );
  b.writeln('/// 색은 들어 있지 않아요. 쓰는 곳에서 [JippickColors]의 text/* 색을 입혀요.');
  b.writeln('abstract final class JippickText {');
  textStyles.forEach((name, raw) {
    final s = raw as Map<String, dynamic>;
    final sz = s['size'] as num;
    final lh = s['lineHeight'] as num;
    final pct = double.parse(
      (s['letterSpacing'] as String).replaceAll('%', ''),
    );
    final tracking = _trim(sz * pct / 100);
    b.writeln('  /// $name · $sz/$lh · ${s['weight']} · ${s['letterSpacing']}');
    b.writeln('  static const ${_camel(name)} = TextStyle(');
    b.writeln('    fontFamily: JippickFont.fontFamilyBase,');
    b.writeln('    fontSize: JippickFont.fontSize$sz,');
    b.writeln(
      '    height: JippickFont.fontLineHeight$lh / JippickFont.fontSize$sz,',
    );
    b.writeln('    fontWeight: FontWeight.w${s['weight']},');
    b.writeln('    letterSpacing: $tracking,');
    b.writeln('    leadingDistribution: TextLeadingDistribution.even,');
    if (s['numeric'] != null) {
      b.writeln(
        '    fontFeatures: [FontFeature.tabularFigures(), FontFeature.liningFigures()],',
      );
    }
    b.writeln('  );');
  });
  b.writeln('}\n');

  // ── Shadows
  b.writeln('/// 그림자.');
  b.writeln('abstract final class JippickShadow {');
  shadows.forEach((name, raw) {
    final s = raw as Map<String, dynamic>;
    b.writeln('  static const ${_camel(name)} = BoxShadow(');
    b.writeln('    offset: Offset(${s['x']}, ${s['y']}),');
    b.writeln('    blurRadius: ${s['blur']},');
    b.writeln('    spreadRadius: ${s['spread']},');
    b.writeln('    color: ${_color(s['color'] as String)},');
    b.writeln('  );');
  });
  b.writeln('}');

  File(_output)
    ..createSync(recursive: true)
    ..writeAsStringSync(b.toString());
  Process.runSync('dart', ['format', _output]);
  stdout.writeln('wrote $_output');
}

/// `bg/brand-pressed` → `bgBrandPressed`, `Body/M Strong` → `bodyMStrong`,
/// `border-width/1-5` → `borderWidth15`.
String _camel(String name) {
  final parts = name
      .split(RegExp(r'[/\- ]'))
      .where((p) => p.isNotEmpty)
      .toList();
  final first = parts.first;
  return first[0].toLowerCase() +
      first.substring(1) +
      parts.skip(1).map(_cap).join();
}

String _cap(String s) => s[0].toUpperCase() + s.substring(1);

/// `#rrggbb` 또는 `#rrggbbaa` → `Color(0xAARRGGBB)`.
String _color(String hex) {
  final h = hex.replaceFirst('#', '').toUpperCase();
  final argb = h.length == 8 ? h.substring(6) + h.substring(0, 6) : 'FF$h';
  return 'Color(0x$argb)';
}

/// `{gray/50}` → `JippickPrimitive.gray50` (prefix가 없으면 같은 클래스 안의 이름).
String _ref(String alias, String? prefix) {
  final name = _camel(alias.substring(1, alias.length - 1));
  return prefix == null ? name : '$prefix.$name';
}

String _trim(num v) {
  final s = v
      .toStringAsFixed(4)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
  return s == '-0' ? '0' : s;
}
