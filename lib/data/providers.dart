import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/listing.dart';
import 'models/question.dart';
import 'models/term.dart';
import 'repositories/listing_repository.dart';
import 'sample/sample_listing_repository.dart';
import 'user_data_store.dart';

/// 지연·실패 흉내. 실행할 때 `--dart-define=SIM_DELAY_MS=1500 --dart-define=SIM_FAIL=true`로 켜요.
final dataSimulationProvider = Provider<DataSimulation>((ref) {
  return const DataSimulation(
    delay: Duration(milliseconds: int.fromEnvironment('SIM_DELAY_MS')),
    fail: bool.fromEnvironment('SIM_FAIL'),
  );
});

/// 데이터를 읽는 곳과 화면 사이의 경계. API로 바꿀 때 여기만 바꿔요.
final listingRepositoryProvider = Provider<ListingRepository>((ref) {
  return SampleListingRepository(simulation: ref.watch(dataSimulationProvider));
});

final glossaryRepositoryProvider = Provider<GlossaryRepository>((ref) {
  return SampleGlossaryRepository(simulation: ref.watch(dataSimulationProvider));
});

/// 실패하면 스스로 다시 부르지 않아요. 오류 화면의 "다시 시도"로 사용자가 다시 불러요.
Duration? _noRetry(int retryCount, Object error) => null;

final homeFeedProvider = FutureProvider<HomeFeed>(
  (ref) => ref.watch(listingRepositoryProvider).fetchHome(),
  retry: _noRetry,
);

final listingsProvider = FutureProvider<List<Listing>>(
  (ref) => ref.watch(listingRepositoryProvider).fetchListings(),
  retry: _noRetry,
);

final listingProvider = FutureProvider.family<Listing, String>(
  (ref, id) => ref.watch(listingRepositoryProvider).fetchListing(id),
  retry: _noRetry,
);

typedef SearchQuery = ({String query, DealType? dealType});

final searchProvider = FutureProvider.family<List<Listing>, SearchQuery>(
  (ref, q) => ref.watch(listingRepositoryProvider).search(query: q.query, dealType: q.dealType),
  retry: _noRetry,
);

final termsProvider = FutureProvider<List<Term>>(
  (ref) => ref.watch(glossaryRepositoryProvider).fetchTerms(),
  retry: _noRetry,
);

/// 기기 저장소. `main`에서 읽어 둔 것으로 바꿔 끼워요.
final userDataStoreProvider = Provider<UserDataStore>((ref) => MemoryUserDataStore());

/// 방문 후보에 저장한 집의 id.
class SavedListings extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.watch(userDataStoreProvider).current.savedIds;

  void toggle(String id) => _set(state.contains(id) ? ({...state}..remove(id)) : {...state, id});

  void save(String id) => _set({...state, id});

  void _set(Set<String> ids) {
    state = ids;
    final store = ref.read(userDataStoreProvider);
    unawaited(store.write(store.current.copyWith(savedIds: ids)));
  }
}

final savedListingsProvider = NotifierProvider<SavedListings, Set<String>>(SavedListings.new);

/// 담아 둔 질문.
class Questions extends Notifier<List<Question>> {
  @override
  List<Question> build() => ref.watch(userDataStoreProvider).current.questions;

  /// 용어의 추천 질문을 담아요. 같은 집에 같은 질문이 이미 있으면 그대로 둬요.
  bool addFromTerm(Term term, String listingId) {
    if (state.any((q) => q.listingId == listingId && q.termId == term.id)) {
      return false;
    }
    _set([
      ...state,
      Question(id: _newId(), listingId: listingId, text: term.question, termId: term.id, prepMemo: term.prepMemo),
    ]);
    return true;
  }

  void addCustom(String text, String listingId) {
    _set([...state, Question(id: _newId(), listingId: listingId, text: text.trim())]);
  }

  void setAnswerMemo(String id, String memo) => _update(id, (q) => q.copyWith(answerMemo: () => _clean(memo)));

  void setPrepMemo(String id, String memo) => _update(id, (q) => q.copyWith(prepMemo: () => _clean(memo)));

  void toggleAsked(String id) => _update(id, (q) => q.copyWith(asked: !q.asked));

  void markAsked(String id) => _update(id, (q) => q.copyWith(asked: true));

  void remove(String id) => _set([
    for (final q in state)
      if (q.id != id) q,
  ]);

  String? _clean(String memo) => memo.trim().isEmpty ? null : memo.trim();

  String _newId() => 'q-${DateTime.now().microsecondsSinceEpoch}-${state.length}';

  void _update(String id, Question Function(Question) change) => _set([
    for (final q in state)
      if (q.id == id) change(q) else q,
  ]);

  void _set(List<Question> questions) {
    state = questions;
    final store = ref.read(userDataStoreProvider);
    unawaited(store.write(store.current.copyWith(questions: questions)));
  }
}

final questionsProvider = NotifierProvider<Questions, List<Question>>(Questions.new);

/// 가장 최근에 본 매물. 용어 사전에서 질문을 담을 때 이 집에 담아요.
class LastViewedListing extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String id) => state = id;
}

final lastViewedListingProvider = NotifierProvider<LastViewedListing, String?>(LastViewedListing.new);

enum ToastKind { neutral, success, danger }

typedef ToastMessage = ({String text, ToastKind kind, int serial});

/// 화면 아래에 잠깐 뜨는 알림.
class Toasts extends Notifier<ToastMessage?> {
  Timer? _timer;
  int _serial = 0;

  static const visibleFor = Duration(seconds: 3);

  @override
  ToastMessage? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void show(String text, {ToastKind kind = ToastKind.neutral}) {
    _timer?.cancel();
    state = (text: text, kind: kind, serial: ++_serial);
    _timer = Timer(visibleFor, () => state = null);
  }

  void clear() {
    _timer?.cancel();
    state = null;
  }
}

final toastProvider = NotifierProvider<Toasts, ToastMessage?>(Toasts.new);
