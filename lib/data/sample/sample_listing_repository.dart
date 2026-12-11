import '../models/listing.dart';
import '../models/term.dart';
import '../repositories/listing_repository.dart';
import 'sample_data.dart';
import 'sample_terms.dart';

/// 지연과 실패를 흉내 내는 설정. 로딩·오류 화면을 확인할 때 써요.
class DataSimulation {
  const DataSimulation({this.delay = Duration.zero, this.fail = false});

  final Duration delay;
  final bool fail;

  Future<T> respond<T>(T Function() read) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (fail) throw const SimulatedFailure();
    return read();
  }
}

class SimulatedFailure implements Exception {
  const SimulatedFailure();
}

/// 앱 안의 예시 데이터를 돌려주는 저장소.
class SampleListingRepository implements ListingRepository {
  const SampleListingRepository({this.simulation = const DataSimulation()});

  final DataSimulation simulation;

  @override
  Future<HomeFeed> fetchHome() => simulation.respond(() => SampleData.home);

  @override
  Future<List<Listing>> fetchListings() => simulation.respond(() => SampleData.listings);

  @override
  Future<Listing> fetchListing(String id) => simulation.respond(
    () => SampleData.listings.firstWhere((l) => l.id == id, orElse: () => throw ListingNotFound(id)),
  );

  @override
  Future<List<Listing>> search({required String query, DealType? dealType}) => simulation.respond(() {
    final words = query.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return SampleData.listings.where((l) {
      if (dealType != null && l.dealType != dealType) return false;
      final haystack = '${l.address} ${l.name} ${l.school}';
      return words.every(haystack.contains);
    }).toList()..sort((a, b) => a.rentWon.compareTo(b.rentWon));
  });
}

class SampleGlossaryRepository implements GlossaryRepository {
  const SampleGlossaryRepository({this.simulation = const DataSimulation()});

  final DataSimulation simulation;

  @override
  Future<List<Term>> fetchTerms() => simulation.respond(() => SampleTerms.all);
}
