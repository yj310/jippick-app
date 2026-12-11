import '../strings/ko.dart';
import 'models/listing.dart';
import 'models/question.dart';

/// 집 이름 아래에 그 집의 질문을 묶어요. 집은 질문을 처음 담은 순서예요.
List<(Listing, List<Question>)> groupByListing(List<Question> questions, List<Listing> listings) {
  final byId = {for (final l in listings) l.id: l};
  final groups = <String, List<Question>>{};
  for (final q in questions) {
    if (byId.containsKey(q.listingId)) {
      groups.putIfAbsent(q.listingId, () => []).add(q);
    }
  }
  return [for (final e in groups.entries) (byId[e.key]!, e.value)];
}

/// 질문 목록을 글로 옮겨요. 부모님께 보내는 용도라 꾸밈 없이 적어요.
String buildShareText(List<(Listing, List<Question>)> groups) {
  final b = StringBuffer('${Ko.appName} ${Ko.tabQuestions}\n');
  for (final (listing, questions) in groups) {
    b.writeln('\n${listing.name}');
    for (final q in questions) {
      b.writeln('[${q.asked ? Ko.stateDone : Ko.stateOpen}] ${q.text}');
      if (q.prepMemo != null) b.writeln(Ko.sharePrep(q.prepMemo!));
      if (q.answerMemo != null) b.writeln(Ko.shareAnswer(q.answerMemo!));
    }
  }
  return b.toString().trimRight();
}
