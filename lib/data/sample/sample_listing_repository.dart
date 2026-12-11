import '../models/listing.dart';
import '../models/term.dart';
import '../repositories/listing_repository.dart';
import 'sample_data.dart';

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
  const SampleListingRepository({required this.data, this.simulation = const DataSimulation()});

  final SampleSet data;
  final DataSimulation simulation;

  @override
  Future<HomeFeed> fetchHome() => simulation.respond(() => data.home);

  @override
  Future<List<Listing>> fetchListings() => simulation.respond(() => data.listings);

  @override
  Future<Listing> fetchListing(String id) =>
      simulation.respond(() => data.listings.firstWhere((l) => l.id == id, orElse: () => throw ListingNotFound(id)));

  @override
  Future<ListingPage> search({
    required String query,
    DealType? dealType,
    int offset = 0,
    int limit = ListingRepository.pageSize,
  }) => simulation.respond(() {
    final words = query.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final found = data.listings.where((l) {
      if (dealType != null && l.dealType != dealType) return false;
      final haystack = '${l.address} ${l.name} ${l.school} ${l.station}';
      return words.every(haystack.contains);
    }).toList()..sort(_byPrice);
    final end = (offset + limit).clamp(0, found.length);
    return ListingPage(
      items: found.sublist(offset.clamp(0, end), end),
      total: found.length,
      nextOffset: end < found.length ? end : null,
    );
  });

  /// 월세 낮은 순. 전세는 그 뒤에 보증금 낮은 순.
  static int _byPrice(Listing a, Listing b) {
    if (a.isJeonse != b.isJeonse) return a.isJeonse ? 1 : -1;
    return a.isJeonse ? a.depositWon.compareTo(b.depositWon) : a.rentWon.compareTo(b.rentWon);
  }
}

class SampleGlossaryRepository implements GlossaryRepository {
  const SampleGlossaryRepository({required this.data, this.simulation = const DataSimulation()});

  final SampleSet data;
  final DataSimulation simulation;

  @override
  Future<List<Term>> fetchTerms() => simulation.respond(() => data.terms);
}
