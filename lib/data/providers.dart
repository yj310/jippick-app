import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/listing.dart';
import 'models/question.dart';
import 'models/term.dart';
import 'repositories/listing_repository.dart';
import 'sample/sample_data.dart';
import 'sample/sample_listing_repository.dart';
import 'user_data_store.dart';

/// 지연·실패 흉내. 실행할 때 `--dart-define=SIM_DELAY_MS=1500 --dart-define=SIM_FAIL=true`로 켜요.
final dataSimulationProvider = Provider<DataSimulation>((ref) {
  return const DataSimulation(
    delay: Duration(milliseconds: int.fromEnvironment('SIM_DELAY_MS')),
    fail: bool.fromEnvironment('SIM_FAIL'),
  );
});

/// 어떤 예시 데이터를 쓸지. 앱은 넉넉한 예시, 테스트는 Figma 예시(`SampleSet.figma`)로 바꿔 끼워요.
final sampleSetProvider = Provider<SampleSet>((ref) => SampleSet.demo);

/// 데이터를 읽는 곳과 화면 사이의 경계. API로 바꿀 때 여기만 바꿔요.
final listingRepositoryProvider = Provider<ListingRepository>((ref) {
  return SampleListingRepository(data: ref.watch(sampleSetProvider), simulation: ref.watch(dataSimulationProvider));
});

final glossaryRepositoryProvider = Provider<GlossaryRepository>((ref) {
  return SampleGlossaryRepository(data: ref.watch(sampleSetProvider), simulation: ref.watch(dataSimulationProvider));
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

/// 매물 찾기의 상태. 목록은 아래로 내리면 이어서 불러와요.
class ListingSearchState {
  const ListingSearchState({
    this.query = '',
    this.dealType,
    this.items = const [],
    this.total = 0,
    this.nextOffset,
    this.loading = true,
    this.loadingMore = false,
    this.failed = false,
  });

  final String query;
  final DealType? dealType;
  final List<Listing> items;
  final int total;
  final int? nextOffset;

  /// 조건이 바뀌어 처음부터 다시 불러오는 중. 그동안 이전 목록은 그대로 보여 줘요.
  final bool loading;

  /// 다음 쪽을 이어 불러오는 중.
  final bool loadingMore;
  final bool failed;

  bool get hasMore => nextOffset != null;

  ListingSearchState copyWith({
    String? query,
    DealType? Function()? dealType,
    List<Listing>? items,
    int? total,
    int? Function()? nextOffset,
    bool? loading,
    bool? loadingMore,
    bool? failed,
  }) => ListingSearchState(
    query: query ?? this.query,
    dealType: dealType == null ? this.dealType : dealType(),
    items: items ?? this.items,
    total: total ?? this.total,
    nextOffset: nextOffset == null ? this.nextOffset : nextOffset(),
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    failed: failed ?? this.failed,
  );
}

class ListingSearch extends Notifier<ListingSearchState> {
  /// 늦게 온 이전 응답을 버리려고 세요.
  int _serial = 0;

  @override
  ListingSearchState build() {
    ref.watch(listingRepositoryProvider);
    Future.microtask(_reload);
    return const ListingSearchState();
  }

  void setQuery(String query) {
    final trimmed = query.trim();
    if (trimmed == state.query) return;
    state = state.copyWith(query: trimmed);
    _reload();
  }

  void setDealType(DealType? dealType) {
    if (dealType == state.dealType) return;
    state = state.copyWith(dealType: () => dealType);
    _reload();
  }

  void retry() => state.items.isEmpty ? _reload() : loadMore();

  Future<void> _reload() async {
    final serial = ++_serial;
    state = state.copyWith(loading: true, loadingMore: false, failed: false);
    try {
      final page = await ref.read(listingRepositoryProvider).search(query: state.query, dealType: state.dealType);
      if (serial != _serial || !ref.mounted) return;
      state = state.copyWith(items: page.items, total: page.total, nextOffset: () => page.nextOffset, loading: false);
    } on Object {
      if (serial != _serial || !ref.mounted) return;
      state = state.copyWith(items: const [], total: 0, nextOffset: () => null, loading: false, failed: true);
    }
  }

  /// 목록 끝에 가까워지면 불러요.
  Future<void> loadMore() async {
    final offset = state.nextOffset;
    if (offset == null || state.loading || state.loadingMore) return;
    final serial = _serial;
    state = state.copyWith(loadingMore: true, failed: false);
    try {
      final page = await ref
          .read(listingRepositoryProvider)
          .search(query: state.query, dealType: state.dealType, offset: offset);
      if (serial != _serial || !ref.mounted) return;
      state = state.copyWith(
        items: [...state.items, ...page.items],
        total: page.total,
        nextOffset: () => page.nextOffset,
        loadingMore: false,
      );
    } on Object {
      if (serial != _serial || !ref.mounted) return;
      state = state.copyWith(loadingMore: false, failed: true);
    }
  }
}

final listingSearchProvider = NotifierProvider.autoDispose<ListingSearch, ListingSearchState>(ListingSearch.new);

/// 후보 비교에서 나란히 볼 두 집. 고른 적이 없으면 방문 후보의 앞 두 집이에요.
class ComparePair extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  /// [id]를 비교에 넣어요. 이미 둘이면 먼저 고른 쪽이 빠져요.
  void include(String id) {
    if (state.contains(id)) return;
    state = [...state.length < 2 ? state : state.sublist(1), id];
  }
}

final comparePairProvider = NotifierProvider<ComparePair, List<String>>(ComparePair.new);

/// 방문 후보 [saved](목록 순서) 가운데 지금 비교할 두 집.
List<Listing> comparePairOf(List<Listing> saved, List<String> chosen) {
  final picked = [
    for (final l in saved)
      if (chosen.contains(l.id)) l,
  ];
  for (final l in saved) {
    if (picked.length >= 2) break;
    if (!picked.contains(l)) picked.add(l);
  }
  // 고른 것이 섞여도 화면에는 목록 순서로 놓아요.
  return [
    for (final l in saved)
      if (picked.contains(l)) l,
  ].take(2).toList();
}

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
