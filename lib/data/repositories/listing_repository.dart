import '../models/listing.dart';

/// 매물을 읽는 경계. 화면은 이 인터페이스만 알아요.
///
/// 지금은 [SampleListingRepository]가 앱 안의 예시 데이터를 돌려줘요.
/// 실제 API가 생기면 이 인터페이스를 구현한 클래스로 바꿔 끼우면 돼요.
abstract interface class ListingRepository {
  Future<HomeFeed> fetchHome();

  Future<Listing> fetchListing(String id);
}

class ListingNotFound implements Exception {
  const ListingNotFound(this.id);
  final String id;
}
