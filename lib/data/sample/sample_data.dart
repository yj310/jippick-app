import '../../assets/jippick_assets.dart';
import '../models/listing.dart';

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
