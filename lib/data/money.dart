/// 금액을 적는 법 (Specs 4. 값을 적는 법).
///
/// "1,000만 원", "1억 2,500만 원", "12만 5,000원". 숫자와 단위는 한 덩어리라
/// 그 사이에서 줄이 바뀌지 않게 줄바꿈 없는 공백(U+00A0)으로 이어요.
String formatWon(int won) {
  assert(won >= 0);
  const nbsp = ' ';
  final eok = won ~/ 100000000;
  final man = (won % 100000000) ~/ 10000;
  final rest = won % 10000;

  final parts = <String>[
    if (eok > 0) '${_comma(eok)}억',
    if (man > 0) '${_comma(man)}만',
  ];
  if (rest > 0 || parts.isEmpty) {
    return [...parts, '${_comma(rest)}원'].join(nbsp);
  }
  return '${parts.join(nbsp)}$nbsp원';
}

String _comma(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}
