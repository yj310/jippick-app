import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../components/components.dart';
import '../../data/models/listing.dart';
import '../../data/models/question.dart';
import '../../data/models/term.dart';
import '../../data/providers.dart';
import '../../data/share_text.dart';
import '../../strings/ko.dart';

/// 03 용어 설명 시트. "질문 담기"를 누르면 그 집의 질문 노트에 담아요.
Future<void> openTermSheet(BuildContext context, WidgetRef ref, {required Term term, required String listingId}) {
  return showSheet<void>(
    context,
    barrierLabel: Ko.close,
    builder: (sheet) => TermSheet(
      term: term.name,
      meaningLabel: Ko.meaningLabel,
      meaning: term.meaning,
      reasonLabel: Ko.reasonLabel,
      reason: term.reason,
      suggestedQuestion: SuggestedQuestion(source: Ko.askBroker, question: term.question),
      closeLabel: Ko.close,
      onClose: () => Navigator.of(sheet).pop(),
      action: Button(
        label: Ko.addQuestion,
        icon: JippickIcons.plus,
        expand: true,
        onTap: () {
          ref.read(questionsProvider.notifier).addFromTerm(term, listingId);
          Navigator.of(sheet).pop();
        },
      ),
    ),
  );
}

/// 15 답변 메모 작성.
Future<void> openAnswerMemoSheet(BuildContext context, WidgetRef ref, Question question) {
  return _openMemoSheet(
    context,
    title: Ko.answerMemo,
    label: Ko.answerMemo,
    placeholder: Ko.answerPlaceholder,
    helper: Ko.answerHelper,
    tooLong: Ko.memoTooLong,
    initial: question.answerMemo ?? '',
    actionLabel: Ko.saveMemo,
    allowEmpty: true,
    onSubmit: (text) {
      ref.read(questionsProvider.notifier).setAnswerMemo(question.id, text);
      ref.read(toastProvider.notifier).show(Ko.toastMemoSaved);
    },
  );
}

/// 준비 메모 고치기. Figma에 화면이 없어서 답변 메모 시트의 틀을 그대로 썼어요.
Future<void> openPrepMemoSheet(BuildContext context, WidgetRef ref, Question question) {
  return _openMemoSheet(
    context,
    title: Ko.prepMemo,
    label: Ko.prepMemo,
    placeholder: Ko.prepPlaceholder,
    helper: Ko.prepHelper,
    tooLong: Ko.prepTooLong,
    initial: question.prepMemo ?? '',
    actionLabel: Ko.saveMemo,
    allowEmpty: true,
    onSubmit: (text) {
      ref.read(questionsProvider.notifier).setPrepMemo(question.id, text);
      ref.read(toastProvider.notifier).show(Ko.toastMemoSaved);
    },
  );
}

/// 질문 직접 추가.
Future<void> openAddQuestionSheet(BuildContext context, WidgetRef ref, Listing listing) {
  return _openMemoSheet(
    context,
    title: Ko.addOwnQuestion,
    label: Ko.questionFor(listing.name),
    placeholder: Ko.questionPlaceholder,
    helper: Ko.questionHelper,
    tooLong: Ko.questionTooLong,
    initial: '',
    actionLabel: Ko.addQuestion,
    actionIcon: JippickIcons.plus,
    allowEmpty: false,
    onSubmit: (text) {
      ref.read(questionsProvider.notifier).addCustom(text, listing.id);
      ref.read(toastProvider.notifier).show(Ko.toastQuestionAdded);
    },
  );
}

Future<void> _openMemoSheet(
  BuildContext context, {
  required String title,
  required String label,
  required String placeholder,
  required String helper,
  required String tooLong,
  required String initial,
  required String actionLabel,
  required bool allowEmpty,
  required ValueChanged<String> onSubmit,
  JippickIcons? actionIcon,
}) {
  return showSheet<void>(
    context,
    barrierLabel: Ko.close,
    builder: (sheet) => _MemoSheet(
      title: title,
      label: label,
      placeholder: placeholder,
      helper: helper,
      tooLong: tooLong,
      initial: initial,
      actionLabel: actionLabel,
      actionIcon: actionIcon,
      allowEmpty: allowEmpty,
      onSubmit: onSubmit,
    ),
  );
}

class _MemoSheet extends StatefulWidget {
  const _MemoSheet({
    required this.title,
    required this.label,
    required this.placeholder,
    required this.helper,
    required this.tooLong,
    required this.initial,
    required this.actionLabel,
    required this.allowEmpty,
    required this.onSubmit,
    this.actionIcon,
  });

  final String title;
  final String label;
  final String placeholder;
  final String helper;
  final String tooLong;
  final String initial;
  final String actionLabel;
  final JippickIcons? actionIcon;
  final bool allowEmpty;
  final ValueChanged<String> onSubmit;

  @override
  State<_MemoSheet> createState() => _MemoSheetState();
}

class _MemoSheetState extends State<_MemoSheet> {
  late final _controller = TextEditingController(text: widget.initial)..addListener(() => setState(() {}));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text;
    final tooLong = text.characters.length > Question.memoMaxLength;
    final canSubmit = !tooLong && (widget.allowEmpty || text.trim().isNotEmpty);
    return BottomSheet(
      title: widget.title,
      closeLabel: Ko.close,
      onClose: () => Navigator.of(context).pop(),
      content: TextArea(
        controller: _controller,
        label: widget.label,
        placeholder: widget.placeholder,
        helper: widget.helper,
        maxLength: Question.memoMaxLength,
        errorText: tooLong ? widget.tooLong : null,
        autofocus: true,
      ),
      action: Button(
        label: widget.actionLabel,
        icon: widget.actionIcon,
        expand: true,
        onTap: canSubmit
            ? () {
                // 누르는 순간의 글자를 읽어요.
                widget.onSubmit(_controller.text);
                Navigator.of(context).pop();
              }
            : null,
      ),
    );
  }
}

/// 07 목록 공유 시트. "내용 복사"는 질문 목록을 글로 클립보드에 넣어요.
Future<void> openShareSheet(BuildContext context, WidgetRef ref, List<(Listing, List<Question>)> groups) {
  return showSheet<void>(
    context,
    barrierLabel: Ko.close,
    builder: (sheet) => ShareSheet(
      title: Ko.shareTitle,
      description: Ko.shareDescription,
      logoLabel: Ko.appName,
      closeLabel: Ko.close,
      onClose: () => Navigator.of(sheet).pop(),
      groups: [
        for (final (listing, questions) in groups)
          SharePreviewGroup(
            house: listing.name,
            items: [
              for (final q in questions)
                SharePreviewItem(
                  status: q.asked ? Ko.stateDone : Ko.stateOpen,
                  question: q.text,
                  prep: q.prepMemo == null ? null : Ko.sharePrep(q.prepMemo!),
                  answer: q.answerMemo == null ? null : Ko.shareAnswer(q.answerMemo!),
                ),
            ],
          ),
      ],
      action: Button(
        label: Ko.copyContent,
        icon: JippickIcons.copy,
        expand: true,
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: buildShareText(groups)));
          ref.read(toastProvider.notifier).show(Ko.toastCopied);
          if (sheet.mounted) Navigator.of(sheet).pop();
        },
      ),
    ),
  );
}

/// 16 더보기 메뉴: 공유, 메모, 지우기.
Future<void> openQuestionActions(
  BuildContext context,
  WidgetRef ref, {
  required Question question,
  required VoidCallback onShare,
}) {
  return showSheet<void>(
    context,
    barrierLabel: Ko.close,
    builder: (sheet) {
      void closeThen(VoidCallback next) {
        Navigator.of(sheet).pop();
        next();
      }

      return ActionSheet(
        items: [
          ActionItem(icon: JippickIcons.share, label: Ko.shareList, onTap: () => closeThen(onShare)),
          ActionItem(
            icon: JippickIcons.note,
            label: Ko.editAnswerMemo,
            onTap: () => closeThen(() => openAnswerMemoSheet(context, ref, question)),
          ),
          ActionItem(
            icon: JippickIcons.close,
            label: Ko.removeQuestion,
            tone: ActionItemTone.danger,
            onTap: () => closeThen(() => confirmRemoveQuestion(context, ref, question)),
          ),
        ],
        cancel: Button(label: Ko.close, type: ButtonType.outline, expand: true, onTap: () => Navigator.of(sheet).pop()),
      );
    },
  );
}

/// 17 질문 지우기 확인.
Future<void> confirmRemoveQuestion(BuildContext context, WidgetRef ref, Question question) {
  return showDialogOverlay<void>(
    context,
    barrierLabel: Ko.cancel,
    builder: (dialog) => Dialog(
      title: Ko.removeConfirmTitle,
      body: Ko.removeConfirmBody,
      secondary: Button(
        label: Ko.cancel,
        type: ButtonType.outline,
        size: ButtonSize.medium,
        expand: true,
        onTap: () => Navigator.of(dialog).pop(),
      ),
      primary: Button(
        label: Ko.remove,
        type: ButtonType.danger,
        size: ButtonSize.medium,
        expand: true,
        onTap: () {
          ref.read(questionsProvider.notifier).remove(question.id);
          ref.read(toastProvider.notifier).show(Ko.toastQuestionRemoved);
          Navigator.of(dialog).pop();
        },
      ),
    ),
  );
}
