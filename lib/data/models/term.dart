/// 용어의 분류.
enum TermCategory {
  /// 돈
  money,

  /// 권리
  rights,

  /// 계약
  contract,
}

class Term {
  const Term({
    required this.id,
    required this.name,
    required this.category,
    required this.summary,
    required this.meaning,
    required this.reason,
    required this.question,
    this.prepMemo,
  });

  final String id;
  final String name;
  final TermCategory category;

  /// 용어 사전 목록의 한 줄 설명.
  final String summary;

  /// 무슨 뜻인가요?
  final String meaning;

  /// 왜 확인하나요?
  final String reason;

  /// 중개사에게 물어볼 질문 (추천 질문).
  final String question;

  /// 질문을 담을 때 함께 넣는 준비 메모.
  final String? prepMemo;
}
