import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/components.dart';
import '../../data/models/question.dart';
import '../../data/models/term.dart';
import '../../data/providers.dart';
import '../../strings/ko.dart';
import '../common/sheets.dart';

/// 질문 하나를 Question Card로. 질문 노트와 방문 모드가 같이 써요.
class QuestionCardView extends ConsumerWidget {
  const QuestionCardView({
    super.key,
    required this.question,
    this.size = QuestionCardSize.defaultSize,
    this.onLongPress,
  });

  final Question question;
  final QuestionCardSize size;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final terms = ref.watch(termsProvider).value ?? const <Term>[];
    final term = terms.where((t) => t.id == question.termId).firstOrNull;
    return QuestionCard(
      state: question.asked ? QuestionCardState.done : QuestionCardState.open,
      size: size,
      source: term == null ? Ko.sourceCustom : Ko.sourceTerm(term.name),
      question: question.text,
      prepMemo: question.prepMemo,
      answerMemo: question.answerMemo,
      prepLabel: Ko.prepMemo,
      answerLabel: Ko.answerMemo,
      memoAction: question.hasAnswer ? Ko.editMemo : Ko.answerMemo,
      stateLabel: question.asked ? Ko.stateDone : Ko.stateOpen,
      stateSemanticLabel: Ko.stateToggleSemantics(asked: question.asked),
      onMemoTap: () => openAnswerMemoSheet(context, ref, question),
      onPrepTap: () => openPrepMemoSheet(context, ref, question),
      onStateTap: () => ref.read(questionsProvider.notifier).toggleAsked(question.id),
      onLongPress: onLongPress,
    );
  }
}
