/// 화면 경로.
abstract final class Routes {
  static const home = '/';
  static const search = '/search';
  static String listing(String id) => '/listing/$id';

  /// 매물 탐색 탭 안에서 여는 후보 비교.
  static const homeCompare = '/compare';

  static const candidates = '/candidates';
  static const compare = '/candidates/compare';
  static String candidateListing(String id) => '/candidates/listing/$id';

  /// 지금 있는 탭 안에서 매물 상세를 열 경로. 탭이 바뀌지 않아야 뒤로 가기가 온 곳으로 돌아가요.
  static String listingFrom(String location, String id) =>
      location.startsWith(candidates) ? candidateListing(id) : listing(id);

  /// 지금 있는 탭 안에서 후보 비교를 열 경로.
  static String compareFrom(String location) => location.startsWith(candidates) ? compare : homeCompare;

  static const questions = '/questions';
  static const visitMode = '/questions/visit';

  static const glossary = '/glossary';
}
