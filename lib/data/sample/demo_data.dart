import '../../assets/jippick_assets.dart';
import '../models/listing.dart';
import '../models/question.dart';
import 'sample_data.dart';

/// 앱을 실제로 써 보는 느낌이 나게 늘린 예시 데이터.
///
/// 앞의 두 집은 Figma 예시 그대로이고, 나머지 집·체크포인트 설명·질문·메모는 Figma에 없어서 새로 썼어요.
abstract final class DemoData {
  // ── 체크포인트. 앞의 셋은 Figma 문구 그대로예요.
  static const _loanNot = Checkpoint(
    title: '융자금',
    status: ListedStatus.notListed,
    description: '매물에 융자금이 입력되지 않았어요.',
    termId: 'loan',
    termName: '융자금',
  );
  static const _loanCheck = Checkpoint(
    title: '융자금',
    status: ListedStatus.needsCheck,
    description: '기재된 융자금 내용을 중개사와 다시 확인해요.',
    termId: 'loan',
    termName: '융자금',
  );
  static const _maintCheck = Checkpoint(
    title: '관리비 포함 항목',
    status: ListedStatus.needsCheck,
    description: '어떤 비용이 포함되는지 따로 확인해요.',
    termId: 'maintenance',
    termName: '관리비',
  );
  static const _insurance = Checkpoint(
    title: '보증보험',
    status: ListedStatus.notListed,
    description: '보증보험에 가입할 수 있는지 적혀 있지 않아요.', // 새 문구
    termId: 'guarantee-insurance',
    termName: '보증보험',
  );
  static const _registry = Checkpoint(
    title: '등기사항증명서',
    status: ListedStatus.needsCheck,
    description: '집주인과 문서에 적힌 소유자가 같은지 확인해요.', // 새 문구
    termId: 'registry',
    termName: '등기사항증명서',
  );
  static const _special = Checkpoint(
    title: '특약',
    status: ListedStatus.needsCheck,
    description: '계약서에 넣을 약속을 중개사와 미리 정해요.', // 새 문구
    termId: 'special-terms',
    termName: '특약',
  );
  static const _moveIn = Checkpoint(
    title: '전입신고',
    status: ListedStatus.needsCheck,
    description: '전입신고를 할 수 있는 집인지 확인해요.', // 새 문구
    termId: 'move-in-report',
    termName: '전입신고',
  );

  static const _needsCheck = ListedValue.status(ListedStatus.needsCheck);
  static const _notListed = ListedValue.status(ListedStatus.notListed);
  static const _noLoan = ListedValue.text('융자금 없음');

  static const _districts = {'봉천동': '서울 관악구'};

  static Listing _listing(
    String id,
    String neighborhood,
    String building, {
    String school = '숭실대',
    required String station,
    required int walk,
    String? room,
    int? plan,
    DealType deal = DealType.monthly,
    required int deposit,
    int rent = 0,
    required int maintenance,
    required ListedValue included,
    required ListedValue loan,
    required List<Checkpoint> checkpoints,
  }) => Listing(
    id: id,
    address: '${_districts[neighborhood] ?? '서울 동작구'} $neighborhood',
    neighborhood: neighborhood,
    building: building,
    school: school,
    station: station,
    walkMinutes: walk,
    photo: plan != null
        ? JippickImages.mockPlan(plan)
        : (room == 'a' ? JippickImages.photoRoom : JippickImages.mockRoom(room!)),
    heroPhoto: plan != null
        ? JippickImages.mockPlan(plan)
        : (room == 'a' ? JippickImages.photoRoomWide : JippickImages.mockRoomWide(room!)),
    photoKind: plan != null ? PhotoKind.floorPlan : PhotoKind.interior,
    dealType: deal,
    depositWon: deposit * 10000,
    rentWon: rent * 10000,
    maintenanceWon: maintenance * 10000,
    included: included,
    loan: loan,
    checkpoints: checkpoints,
  );

  /// 금액은 만 원 단위로 적었어요.
  static final listings = <Listing>[
    SampleData.hanbit201,
    SampleData.cheongun302,
    _listing(
      'soongsil-402',
      '상도동',
      '숭실빌 402호',
      station: '숭실대입구역',
      walk: 5,
      room: 'b',
      deposit: 500,
      rent: 45,
      maintenance: 6,
      included: const ListedValue.text('수도·인터넷 포함'),
      loan: _needsCheck,
      checkpoints: const [_loanCheck],
    ),
    _listing(
      'ire-203',
      '상도동',
      '이레하우스 203호',
      station: '상도역',
      walk: 10,
      plan: 1,
      deposit: 1000,
      rent: 42,
      maintenance: 5,
      included: _needsCheck,
      loan: _notListed,
      checkpoints: const [_loanNot, _maintCheck, _insurance],
    ),
    _listing(
      'daon-501',
      '상도동',
      '다온빌 501호',
      station: '숭실대입구역',
      walk: 7,
      room: 'c',
      deposit: 2000,
      rent: 38,
      maintenance: 8,
      included: const ListedValue.text('수도 포함'),
      loan: _noLoan,
      checkpoints: const [_registry],
    ),
    _listing(
      'hansol-305',
      '노량진동',
      '한솔원룸 305호',
      station: '노량진역',
      walk: 18,
      plan: 2,
      deposit: 300,
      rent: 48,
      maintenance: 7,
      included: _needsCheck,
      loan: _notListed,
      checkpoints: const [_loanNot, _maintCheck],
    ),
    _listing(
      'riverview-201',
      '흑석동',
      '리버뷰 201호',
      school: '중앙대',
      station: '흑석역',
      walk: 6,
      room: 'd',
      deposit: 1000,
      rent: 60,
      maintenance: 10,
      included: const ListedValue.text('수도·가스 포함'),
      loan: _needsCheck,
      checkpoints: const [_loanCheck, _special],
    ),
    _listing(
      'jungang-104',
      '흑석동',
      '중앙하이츠 104호',
      school: '중앙대',
      station: '흑석역',
      walk: 9,
      plan: 3,
      deposit: 500,
      rent: 52,
      maintenance: 5,
      included: _needsCheck,
      loan: _notListed,
      checkpoints: const [_loanNot, _maintCheck, _moveIn],
    ),
    _listing(
      'saebom-302',
      '봉천동',
      '새봄빌 302호',
      station: '봉천역',
      walk: 15,
      plan: 4,
      deposit: 1000,
      rent: 40,
      maintenance: 6,
      included: const ListedValue.text('인터넷 포함'),
      loan: _noLoan,
      checkpoints: const [_insurance],
    ),
    _listing(
      'miso-202',
      '사당동',
      '미소하우스 202호',
      station: '사당역',
      walk: 22,
      room: 'a',
      deposit: 500,
      rent: 47,
      maintenance: 5,
      included: _needsCheck,
      loan: _needsCheck,
      checkpoints: const [_loanCheck, _maintCheck],
    ),
    _listing(
      'pureun-301',
      '상도동',
      '푸른채 301호',
      station: '상도역',
      walk: 9,
      plan: 5,
      deposit: 1500,
      rent: 35,
      maintenance: 7,
      included: const ListedValue.text('수도 포함'),
      loan: _notListed,
      checkpoints: const [_loanNot, _insurance],
    ),
    _listing(
      'solbit-102',
      '상도동',
      '솔빛원룸 102호',
      station: '숭실대입구역',
      walk: 4,
      plan: 6,
      deposit: 500,
      rent: 58,
      maintenance: 8,
      included: _needsCheck,
      loan: _needsCheck,
      checkpoints: const [_loanCheck, _maintCheck, _special],
    ),
    // ── 전세
    _listing(
      'haedam-401',
      '상도동',
      '해담빌 401호',
      station: '상도역',
      walk: 11,
      room: 'c',
      deal: DealType.jeonse,
      deposit: 12000,
      maintenance: 8,
      included: const ListedValue.text('수도 포함'),
      loan: _needsCheck,
      checkpoints: const [_loanCheck, _insurance, _registry],
    ),
    _listing(
      'hangang-203',
      '흑석동',
      '한강빌 203호',
      school: '중앙대',
      station: '흑석역',
      walk: 8,
      plan: 1,
      deal: DealType.jeonse,
      deposit: 15000,
      maintenance: 10,
      included: _needsCheck,
      loan: _notListed,
      checkpoints: const [_loanNot, _insurance, _maintCheck],
    ),
    _listing(
      'eunha-201',
      '봉천동',
      '은하주택 201호',
      station: '봉천역',
      walk: 14,
      plan: 3,
      deal: DealType.jeonse,
      deposit: 9500,
      maintenance: 5,
      included: const ListedValue.text('수도·인터넷 포함'),
      loan: _needsCheck,
      checkpoints: const [_loanCheck, _registry],
    ),
    _listing(
      'gaon-502',
      '노량진동',
      '가온하우스 502호',
      station: '노량진역',
      walk: 16,
      room: 'd',
      deal: DealType.jeonse,
      deposit: 13500,
      maintenance: 7,
      included: _needsCheck,
      loan: _noLoan,
      checkpoints: const [_insurance, _maintCheck],
    ),
  ];

  /// 홈은 숭실대 근처 집만 보여 줘요.
  static final home = HomeFeed(
    location: SampleData.home.location,
    title: SampleData.home.title,
    featured: SampleData.hanbit201,
    listings: [
      for (final l in listings)
        if (l.school == '숭실대') l,
    ],
  );

  /// 처음 켰을 때부터 들어 있는 방문 후보와 질문. 며칠 써 본 사람의 노트처럼 채웠어요.
  static const userData = UserData(
    savedIds: {'cheongun-302', 'hanbit-201', 'soongsil-402'},
    questions: [
      Question(
        id: 'demo-1',
        listingId: 'hanbit-201',
        termId: 'loan',
        text: '등기사항증명서에서 근저당권이 설정돼 있는지 함께 볼 수 있나요?',
        prepMemo: '방문할 때 등기사항증명서를 같이 보기',
      ),
      Question(
        id: 'demo-2',
        listingId: 'hanbit-201',
        termId: 'maintenance',
        text: '관리비에 포함된 항목과 따로 내는 요금을 알려 주실 수 있나요?',
        answerMemo: '수도·인터넷은 포함. 전기와 가스는 쓴 만큼 따로 낸다고 함.',
        asked: true,
      ),
      Question(id: 'demo-3', listingId: 'hanbit-201', text: '3월 첫 주에 입주할 수 있나요?'),
      Question(
        id: 'demo-4',
        listingId: 'cheongun-302',
        termId: 'loan',
        text: '등기사항증명서에서 근저당권이 설정돼 있는지 함께 볼 수 있나요?',
        prepMemo: '방문할 때 등기사항증명서를 같이 보기',
      ),
      Question(
        id: 'demo-5',
        listingId: 'cheongun-302',
        text: '세탁기와 냉장고는 방에 들어 있나요?',
        answerMemo: '둘 다 들어 있음. 에어컨은 벽걸이.',
        asked: true,
      ),
      Question(id: 'demo-6', listingId: 'soongsil-402', termId: 'guarantee-insurance', text: '이 집은 보증보험에 가입할 수 있나요?'),
    ],
  );
}
