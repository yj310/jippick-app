import '../models/listing.dart';
import '../repositories/listing_repository.dart';
import 'sample_data.dart';

/// 지연과 실패를 흉내 내는 설정. 로딩·오류 화면을 확인할 때 써요.
class DataSimulation {
  const DataSimulation({this.delay = Duration.zero, this.fail = false});

  final Duration delay;
  final bool fail;
}

class SimulatedFailure implements Exception {
  const SimulatedFailure();
}

/// 앱 안의 예시 데이터를 돌려주는 저장소.
class SampleListingRepository implements ListingRepository {
  const SampleListingRepository({this.simulation = const DataSimulation()});

  final DataSimulation simulation;

  Future<T> _respond<T>(T Function() read) async {
    if (simulation.delay > Duration.zero) {
      await Future<void>.delayed(simulation.delay);
    }
    if (simulation.fail) throw const SimulatedFailure();
    return read();
  }

  @override
  Future<HomeFeed> fetchHome() => _respond(() => SampleData.home);

  @override
  Future<Listing> fetchListing(String id) => _respond(
    () => SampleData.listings.firstWhere(
      (l) => l.id == id,
      orElse: () => throw ListingNotFound(id),
    ),
  );
}
