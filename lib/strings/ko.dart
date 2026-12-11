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
  static String tabSemantics(String label, {required bool selected, required int index, required int total}) =>
      '$label, ${selected ? '선택됨, ' : ''}$total개 중 $index번째 탭';

  // ── Top Bar (Specs 7. 화면 낭독)
  static const back = '뒤로';
  static const share = '공유';
  static const more = '더보기';
  static const listingDetailTitle = '매물 상세';

  // ── 01 홈
  static String bannerTitle(String building, int count) => '$building에서\n확인할 항목 $count개';
  static String bannerAction(Iterable<String> terms) => '${terms.join(' · ')} 보기';
  static const quickListings = '매물 탐색';
  static const quickCompare = '후보 비교';
  static const quickQuestions = '추천 질문';
  static const quickVisitLog = '방문 기록';
  static const filterAll = '전체';
  static const filterRentUnder50 = '월세 50만 원 이하';
  static const filterSaved = '저장한 후보';
  static const seeMoreListings = '매물 더 보기'; // 새 문구
  static String listingCount(int count) => '$count개 매물';

  // ── Listing Card
  static String checkpointCount(int count) => '체크포인트 $count개';
  static String rent(String amount) => '월세 $amount';
  static String jeonse(String amount) => '전세 $amount'; // 새 문구
  static String listingMetaJeonse({required String maintenance}) => '관리비 $maintenance'; // 새 문구
  static String listingMeta({required String deposit, required String maintenance}) =>
      '보증금 $deposit · 관리비 $maintenance';
  static String walk(String school, int minutes) => '$school 도보 $minutes분';
  static const photoInterior = '실내';
  static const photoFloorPlan = '평면도';
  static const saveToCandidates = '방문 후보에 저장';
  static const unsave = '저장 취소';

  // ── 공통
  static const close = '닫기';
  static const retry = '다시 시도';
  static const goToListings = '매물 보러 가기';
  static const networkErrorDescription = '네트워크 연결을 확인하고 다시 시도해 주세요.';
  static const toastDisconnected = '연결이 끊겼어요.';
  static String count(int n) => '$n개';

  // ── 상태 문구. 이 다섯 가지만 써요 (Specs 4)
  static const statusListed = '기재';
  static const statusNotListed = '중개사 미기재';
  static const statusNeedsCheck = '확인 필요';
  static const stateOpen = '질문 전';
  static const stateDone = '물어봤어요';

  // ── 01 홈 상태
  static const loadingCount = '불러오는 중';
  static const homeErrorTitle = '매물을 불러오지 못했어요';

  // ── 13 검색
  static const searchTitle = '매물 찾기';
  static const searchPlaceholder = '동네, 역, 학교로 찾기';
  static const searchClear = '검색어 지우기'; // 새 문구 (화면 낭독용)
  static const dealAll = '전체';
  static const dealMonthly = '월세';
  static const dealJeonse = '전세';
  static String searchResultOf(String query) => '"$query" 검색 결과';
  static String roomCount(int n) => '원룸 $n곳';
  static const sortRentAsc = '월세 낮은 순';
  static const sortDepositAsc = '보증금 낮은 순'; // 새 문구
  static const loadMoreErrorTitle = '이어서 불러오지 못했어요'; // 새 문구
  static const searchEmptyTitle = '찾는 매물이 없어요';
  static const searchEmptyDescription = '동네나 학교 이름을 바꿔서 다시 찾아보세요.';

  // ── 02 매물 상세
  static const checkpointsTitle = '이 방의 체크포인트';
  static const costTitle = '매물에 기재된 비용';
  static const deposit = '보증금';
  static const monthlyRent = '월세';
  static const maintenance = '관리비';
  static const seeMeaning = '뜻 보기';
  static String seeMeaningOf(String title) => '$title 뜻 보기';
  static String questionsAddedNotice(int n) => '이 집의 방문 질문 $n개를 담았어요.';
  static const goCompare = '후보 비교하기';
  static const detailErrorTitle = '이 집의 정보를 불러오지 못했어요';

  // ── 03 용어 설명 시트
  static const meaningLabel = '무슨 뜻인가요?';
  static const reasonLabel = '왜 확인하나요?';
  static const askBroker = '중개사에게 물어볼 질문';
  static const addQuestion = '질문 담기';

  // ── 14 방문 후보
  static String candidatesTitle(int n) => '방문하려고 담아 둔 집 $n곳';
  static const candidatesDescription = '두 집을 나란히 놓고 조건을 비교해 보세요.';
  static const candidatesOneDescription = '한 곳을 더 담으면 두 집을 비교할 수 있어요.'; // 새 문구
  static const compareTwo = '두 집 비교하기';
  static const candidatesEmptyTitle = '아직 담아 둔 집이 없어요';
  static const candidatesEmptyDescription = '매물 상세에서 "방문 후보에 저장"을 누르면 여기에 모여요.';

  // ── 05 후보 비교
  static const compareTitle = '후보 비교';
  static const compareHeading = '후보 조건 비교';
  static const compareDescription = '방문할 집의 가격과 확인할 조건을 나란히 봐요.';
  static const compareItem = '비교 항목';
  static const included = '포함 항목';
  static const loan = '융자금';
  static const visitQuestions = '방문 질문';
  static const compareNotice = '미기재는 매물에 입력값이 비어 있는 상태예요. 확인 필요는 방문 전 따로 물어볼 항목이에요.';
  static const openQuestions = '질문 노트 열기';

  // ── 06 질문 노트
  static const askedQuestions = '물어본 질문';
  static String ofTotal(int total) => '/ $total개';
  static String progressSemantics(int done, int total) => '물어본 질문 $total개 중 $done개';
  static String sourceTerm(String term) => '$term · 추천 질문';
  static const sourceCustom = '직접 추가한 질문';
  static const prepMemo = '준비 메모';
  static const answerMemo = '답변 메모';
  static const editMemo = '메모 수정';
  static String stateToggleSemantics({required bool asked}) =>
      asked ? '$stateDone, 누르면 $stateOpen으로 바뀜' : '$stateOpen, 누르면 $stateDone로 바뀜';
  static const addOwnQuestion = '질문 직접 추가';
  static const shareList = '목록 공유';
  static const startVisitMode = '방문 모드 시작';
  static const questionsEmptyTitle = '아직 담은 질문이 없어요';
  static const questionsEmptyDescription = '매물 상세에서 뜻 보기를 누르고 질문을 담아 보세요.';
  static const toastQuestionAdded = '질문을 담았어요.';
  static const toastMemoSaved = '메모를 저장했어요.';
  static const toastQuestionRemoved = '질문을 지웠어요.'; // 새 문구
  static const toastCopied = '내용을 복사했어요.'; // 새 문구
  static const toastSaved = '방문 후보에 담았어요.'; // 새 문구
  static const toastAllAsked = '질문을 모두 물어봤어요.'; // 새 문구

  // ── 15 답변 메모 · 질문 직접 추가 · 준비 메모 (Bottom Sheet)
  static const answerPlaceholder = '들은 답을 그대로 적어 주세요';
  static const answerHelper = '방문 중에 들은 말을 그대로 적어요.';
  static const memoTooLong = '200자 이내로 줄여 주세요. 핵심 답변만 남겨도 괜찮아요.';
  static const saveMemo = '메모 저장';
  static const prepPlaceholder = '방문 전에 챙길 것을 적어 주세요'; // 새 문구
  static const prepHelper = '방문하기 전에 준비할 것을 적어요.'; // 새 문구
  static const prepTooLong = '200자 이내로 줄여 주세요.'; // 새 문구
  static String questionFor(String house) => '$house에 물어볼 질문';
  static const questionPlaceholder = '중개사에게 물어볼 말을 적어 주세요'; // 새 문구
  static const questionHelper = '한 번에 질문 하나만 적어요.';
  static const questionTooLong = '200자 이내로 줄여 주세요.'; // 새 문구

  // ── 16 더보기 메뉴 · 17 질문 지우기 확인
  static const editAnswerMemo = '답변 메모 수정';
  static const removeQuestion = '질문 지우기';
  static const removeConfirmTitle = '이 질문을 지울까요?';
  static const removeConfirmBody = '지운 질문과 답변 메모는 되돌릴 수 없어요.';
  static const cancel = '취소';
  static const remove = '지우기';

  // ── 07 목록 공유 시트
  static const shareTitle = '질문 노트 공유';
  static const shareDescription = '부모님이나 함께 집을 볼 사람에게 전달해요.';
  static String sharePrep(String memo) => '준비 · $memo';
  static String shareAnswer(String memo) => '답변 · $memo';
  static const copyContent = '내용 복사';

  // ── 23 방문 모드
  static const visitModeTitle = '방문 모드';
  static const visitModeHeading = '하나씩 물어봐요';
  static String visitModeProgress(int index, int total) => '질문 $index / $total · 물어본 뒤 들은 답을 바로 적어요.';
  static const writeAnswer = '답 적기';

  // ── 22 용어 사전
  static const glossaryHeading = '집 구할 때 자주 나오는 말';
  static const glossaryDescription = '뜻을 읽고, 물어볼 문장까지 바로 담아요.';
  static const glossaryPlaceholder = '용어 이름으로 찾기';
  static const categoryMoney = '돈';
  static const categoryRights = '권리';
  static const categoryContract = '계약';
  static const glossaryEmptyTitle = '찾는 용어가 없어요'; // 새 문구
  static const glossaryEmptyDescription = '용어 이름을 바꿔서 다시 찾아보세요.'; // 새 문구
  static const glossaryErrorTitle = '용어를 불러오지 못했어요'; // 새 문구
}
