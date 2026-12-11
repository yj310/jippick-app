/// 이미지 에셋 경로를 한곳에 모았어요.
///
/// 홈 배너 일러스트와 평면도는 화면 캡처에서 잘라 온 저해상도 이미지예요.
/// 원본을 받으면 파일만 바꾸고 이 경로를 그대로 쓰면 돼요.
abstract final class JippickImages {
  static const logoHorizontal = 'assets/images/logo_horizontal.svg';

  /// Illust/Checkpoint banner — 저해상도(800×619 JPEG). 교체 예정.
  static const illustCheckpointBanner = 'assets/images/illust_checkpoint_banner.jpg';

  /// Illust/매물 탐색 · 후보 비교 · 추천 질문 · 방문 기록 (260×260 PNG).
  static const illustListingSearch = 'assets/images/illust_listing_search.png';
  static const illustCompare = 'assets/images/illust_compare.png';
  static const illustQuestion = 'assets/images/illust_question.png';
  static const illustVisitLog = 'assets/images/illust_visit_log.png';

  /// Photo/Room (348×152 PNG).
  static const photoRoom = 'assets/images/photo_room.png';

  /// Photo/Room wide — 매물 상세 맨 위 (800×218 PNG).
  static const photoRoomWide = 'assets/images/photo_room_wide.png';

  /// Photo/Floor plan — 저해상도(900×434 JPEG). 교체 예정.
  static const photoFloorPlan = 'assets/images/photo_floor_plan.jpg';

  /// 예시 매물용 사진 (`tool/generate_mock_images.py`로 만든 것). Figma에 없는 임시 그림이에요.
  static String mockPlan(int n) => 'assets/images/mock/plan_$n.jpg';
  static String mockRoom(String key) => 'assets/images/mock/room_$key.jpg';
  static String mockRoomWide(String key) => 'assets/images/mock/room_${key}_wide.jpg';
}
