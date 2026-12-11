/// 화면 문구. Figma에 적힌 그대로예요. 말투는 해요체.
///
/// 새로 쓴 문구에는 `// 새 문구` 표시를 붙여요.
abstract final class Ko {
  static const appName = '집픽';

  // ── Tab Bar
  static const tabListings = '매물 탐색';
  static const tabCandidates = '방문 후보';
  static const tabQuestions = '질문 노트';
  static const tabGlossary = '용어 사전';

  /// "매물 탐색, 선택됨, 4개 중 1번째 탭" (Specs 7. 화면 낭독)
  static String tabSemantics(
    String label, {
    required bool selected,
    required int index,
    required int total,
  }) => '$label, ${selected ? '선택됨, ' : ''}$total개 중 $index번째 탭';

  // ── Top Bar (Specs 7. 화면 낭독)
  static const back = '뒤로';
  static const share = '공유';
  static const more = '더보기';
  static const listingDetailTitle = '매물 상세';

  // ── 01 홈
  static String bannerTitle(String building, int count) =>
      '$building에서\n확인할 항목 $count개';
  static String bannerAction(Iterable<String> terms) =>
      '${terms.join(' · ')} 보기';
  static const quickListings = '매물 탐색';
  static const quickCompare = '후보 비교';
  static const quickQuestions = '추천 질문';
  static const quickVisitLog = '방문 기록';
  static const filterAll = '전체';
  static const filterRentUnder50 = '월세 50만 원 이하';
  static const filterSaved = '저장한 후보';
  static String listingCount(int count) => '$count개 매물';

  // ── Listing Card
  static String checkpointCount(int count) => '체크포인트 $count개';
  static String rent(String amount) => '월세 $amount';
  static String listingMeta({
    required String deposit,
    required String maintenance,
  }) => '보증금 $deposit · 관리비 $maintenance';
  static String walk(String school, int minutes) => '$school 도보 $minutes분';
  static const photoInterior = '실내';
  static const photoFloorPlan = '평면도';
  static const saveToCandidates = '방문 후보에 저장';
  static const unsave = '저장 취소';
}
