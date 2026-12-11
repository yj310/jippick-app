import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/listing.dart';
import 'repositories/listing_repository.dart';
import 'sample/sample_data.dart';
import 'sample/sample_listing_repository.dart';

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

final homeFeedProvider = FutureProvider<HomeFeed>((ref) {
  return ref.watch(listingRepositoryProvider).fetchHome();
});

/// 방문 후보에 저장한 집의 id.
///
/// TODO(2차): 기기에 저장해서 앱을 다시 켜도 남게 해요 (shared_preferences).
class SavedListings extends Notifier<Set<String>> {
  @override
  Set<String> build() => SampleData.initialSavedIds;

  void toggle(String id) {
    state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};
  }
}

final savedListingsProvider = NotifierProvider<SavedListings, Set<String>>(
  SavedListings.new,
);
