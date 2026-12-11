import '../../assets/jippick_assets.dart';
import '../models/listing.dart';
import '../models/question.dart';
import '../models/term.dart';
import 'demo_data.dart';
import 'sample_terms.dart';

/// 예시 데이터. 값은 Figma 예시 화면에 적힌 그대로예요.
abstract final class SampleData {
  static const hanbit201 = Listing(
    id: 'hanbit-201',
    address: '서울 동작구 상도동',
    neighborhood: '상도동',
    building: '한빛빌 201호',
    school: '숭실대',
    walkMinutes: 8,
    photo: JippickImages.photoRoom,
    heroPhoto: JippickImages.photoRoomWide,
    photoKind: PhotoKind.interior,
    dealType: DealType.monthly,
    depositWon: 10000000,
    rentWon: 500000,
    maintenanceWon: 70000,
    included: ListedValue.status(ListedStatus.needsCheck),
    loan: ListedValue.status(ListedStatus.notListed),
    checkpoints: [
      Checkpoint(
        title: '융자금',
        status: ListedStatus.notListed,
        description: '매물에 융자금이 입력되지 않았어요.',
        termId: 'loan',
        termName: '융자금',
      ),
      Checkpoint(
        title: '관리비 포함 항목',
        status: ListedStatus.needsCheck,
        description: '어떤 비용이 포함되는지 따로 확인해요.',
        termId: 'maintenance',
        termName: '관리비',
      ),
    ],
  );

  static const cheongun302 = Listing(
    id: 'cheongun-302',
    address: '서울 동작구 상도동',
    neighborhood: '상도동',
    building: '청운하우스 302호',
    school: '숭실대',
    walkMinutes: 12,
    photo: JippickImages.photoFloorPlan,
    heroPhoto: JippickImages.photoFloorPlan,
    photoKind: PhotoKind.floorPlan,
    dealType: DealType.monthly,
    depositWon: 5000000,
    rentWon: 550000,
    maintenanceWon: 50000,
    included: ListedValue.text('수도 포함'),
    loan: ListedValue.status(ListedStatus.needsCheck),
    checkpoints: [
      Checkpoint(
        title: '융자금',
        status: ListedStatus.needsCheck,
        description: '기재된 융자금 내용을 중개사와 다시 확인해요.',
        termId: 'loan',
        termName: '융자금',
      ),
    ],
  );

  static const listings = [hanbit201, cheongun302];

  static const home = HomeFeed(location: '서울 동작구 상도동', title: '숭실대 근처 원룸', featured: hanbit201, listings: listings);

  /// 예시 화면에서 처음부터 방문 후보에 저장돼 있는 집.
  static const initialSavedIds = {'cheongun-302'};
}

/// 예시 데이터 한 벌.
class SampleSet {
  const SampleSet({required this.home, required this.listings, required this.terms, required this.userData});

  final HomeFeed home;
  final List<Listing> listings;
  final List<Term> terms;

  /// 처음 켰을 때의 방문 후보와 질문.
  final UserData userData;

  /// Figma 예시 화면에 적힌 값만. 테스트와 Figma 비교는 이걸로 해요.
  static const figma = SampleSet(
    home: SampleData.home,
    listings: SampleData.listings,
    terms: SampleTerms.all,
    userData: UserData(savedIds: SampleData.initialSavedIds, questions: []),
  );

  /// 앱을 켜면 보이는, 넉넉하게 늘린 예시.
  static final demo = SampleSet(
    home: DemoData.home,
    listings: DemoData.listings,
    terms: SampleTerms.demo,
    userData: DemoData.userData,
  );
}
