/// 담아 둔 질문. 사용자가 만든 것이라 기기에 저장해요.
class Question {
  const Question({
    required this.id,
    required this.listingId,
    required this.text,
    this.termId,
    this.prepMemo,
    this.answerMemo,
    this.asked = false,
  });

  final String id;

  /// 속한 집.
  final String listingId;
  final String text;

  /// 출처. 용어의 추천 질문이면 그 용어, 직접 추가했으면 null.
  final String? termId;
  final String? prepMemo;
  final String? answerMemo;

  /// 질문 전(false) / 물어봤어요(true).
  final bool asked;

  /// 메모는 200자까지.
  static const memoMaxLength = 200;

  bool get hasAnswer => answerMemo != null && answerMemo!.isNotEmpty;

  Question copyWith({String? Function()? prepMemo, String? Function()? answerMemo, bool? asked}) => Question(
    id: id,
    listingId: listingId,
    text: text,
    termId: termId,
    prepMemo: prepMemo == null ? this.prepMemo : prepMemo(),
    answerMemo: answerMemo == null ? this.answerMemo : answerMemo(),
    asked: asked ?? this.asked,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'listingId': listingId,
    'text': text,
    'termId': termId,
    'prepMemo': prepMemo,
    'answerMemo': answerMemo,
    'asked': asked,
  };

  factory Question.fromJson(Map<String, Object?> json) => Question(
    id: json['id']! as String,
    listingId: json['listingId']! as String,
    text: json['text']! as String,
    termId: json['termId'] as String?,
    prepMemo: json['prepMemo'] as String?,
    answerMemo: json['answerMemo'] as String?,
    asked: json['asked'] as bool? ?? false,
  );
}

/// 사용자가 만든 것 전부: 방문 후보, 담은 질문(메모, 물어봤는지).
class UserData {
  const UserData({required this.savedIds, required this.questions});

  final Set<String> savedIds;
  final List<Question> questions;

  UserData copyWith({Set<String>? savedIds, List<Question>? questions}) =>
      UserData(savedIds: savedIds ?? this.savedIds, questions: questions ?? this.questions);

  Map<String, Object?> toJson() => {
    'savedIds': savedIds.toList(),
    'questions': [for (final q in questions) q.toJson()],
  };

  factory UserData.fromJson(Map<String, Object?> json) => UserData(
    savedIds: {...(json['savedIds'] as List? ?? const []).cast<String>()},
    questions: [
      for (final q in json['questions'] as List? ?? const []) Question.fromJson((q as Map).cast<String, Object?>()),
    ],
  );
}
