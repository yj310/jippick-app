import '../../assets/jippick_assets.dart';
import '../models/listing.dart';

/// 예시 데이터. 값은 Figma 예시 화면에 적힌 그대로예요.
abstract final class SampleData {
  static const hanbit201 = Listing(
    id: 'hanbit-201',
    neighborhood: '상도동',
    building: '한빛빌 201호',
    school: '숭실대',
    walkMinutes: 8,
    photo: JippickImages.photoRoom,
    photoKind: PhotoKind.interior,
    depositWon: 10000000,
    rentWon: 500000,
    maintenanceWon: 70000,
    // TODO(2차): 02 매물 상세를 읽고 상태·설명을 Figma 값으로 채워요.
    checkpoints: [
      Checkpoint(
        title: '융자금',
        status: CheckpointStatus.notListed,
        description: '',
        termId: 'loan',
      ),
      Checkpoint(
        title: '관리비',
        status: CheckpointStatus.needsCheck,
        description: '',
      ),
    ],
  );

  static const cheongun302 = Listing(
    id: 'cheongun-302',
    neighborhood: '상도동',
    building: '청운하우스 302호',
    school: '숭실대',
    walkMinutes: 12,
    photo: JippickImages.photoFloorPlan,
    photoKind: PhotoKind.floorPlan,
    depositWon: 5000000,
    rentWon: 550000,
    maintenanceWon: 50000,
    checkpoints: [
      Checkpoint(
        title: '융자금',
        status: CheckpointStatus.needsCheck,
        description: '기재된 융자금 내용을 중개사와 다시 확인해요.',
        termId: 'loan',
      ),
    ],
  );

  static const listings = [hanbit201, cheongun302];

  static const home = HomeFeed(
    location: '서울 동작구 상도동',
    title: '숭실대 근처 원룸',
    featured: hanbit201,
    listings: listings,
  );

  /// 예시 화면에서 처음부터 방문 후보에 저장돼 있는 집.
  static const initialSavedIds = {'cheongun-302'};
}
