import '../models/listing.dart';
import '../models/term.dart';

/// 매물을 읽는 경계. 화면은 이 인터페이스만 알아요.
///
/// 지금은 `SampleListingRepository`가 앱 안의 예시 데이터를 돌려줘요.
/// 실제 API가 생기면 이 인터페이스를 구현한 클래스로 바꿔 끼우면 돼요.
abstract interface class ListingRepository {
  Future<HomeFeed> fetchHome();

  Future<List<Listing>> fetchListings();

  Future<Listing> fetchListing(String id);

  /// 이름·동네·역·학교로 찾고 거래 종류로 거른 뒤, 값이 낮은 순으로 [limit]곳씩 돌려줘요.
  ///
  /// 월세는 월세 낮은 순, 전세는 그 뒤에 보증금 낮은 순이에요.
  Future<ListingPage> search({required String query, DealType? dealType, int offset = 0, int limit = pageSize});

  /// 한 번에 불러오는 개수.
  static const pageSize = 8;
}

/// 용어를 읽는 경계.
abstract interface class GlossaryRepository {
  Future<List<Term>> fetchTerms();
}

class ListingNotFound implements Exception {
  const ListingNotFound(this.id);
  final String id;
}
