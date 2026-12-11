import 'package:flutter_test/flutter_test.dart';
import 'package:jippick_app/data/money.dart';

void main() {
  String plain(int won) => formatWon(won).replaceAll(' ', ' ');

  test('금액을 적는 법 (Specs 4)', () {
    expect(plain(10000000), '1,000만 원');
    expect(plain(125000000), '1억 2,500만 원');
    expect(plain(125000), '12만 5,000원');
    expect(plain(500000), '50만 원');
    expect(plain(70000), '7만 원');
    expect(plain(100000000), '1억 원');
    expect(plain(0), '0원');
  });

  test('숫자와 단위 사이에서 줄이 바뀌지 않아요', () {
    expect(formatWon(10000000).contains(' '), isFalse);
  });
}
