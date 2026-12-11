/// 사진 종류 (Photo Tag).
enum PhotoKind { interior, floorPlan }

/// 체크포인트의 상태. 이 세 가지뿐이에요 (Specs 3. 화면에 나오는 데이터).
enum CheckpointStatus {
  /// 기재
  listed,

  /// 중개사 미기재
  notListed,

  /// 확인 필요
  needsCheck,
}

class Checkpoint {
  const Checkpoint({
    required this.title,
    required this.status,
    required this.description,
    this.termId,
  });

  final String title;
  final CheckpointStatus status;
  final String description;

  /// 이어진 용어.
  final String? termId;
}

class Listing {
  const Listing({
    required this.id,
    required this.neighborhood,
    required this.building,
    required this.school,
    required this.walkMinutes,
    required this.photo,
    required this.photoKind,
    required this.depositWon,
    required this.rentWon,
    required this.maintenanceWon,
    required this.checkpoints,
  });

  final String id;

  /// "상도동"
  final String neighborhood;

  /// "한빛빌 201호"
  final String building;

  /// "숭실대"
  final String school;
  final int walkMinutes;

  /// 사진 에셋 경로. API로 바꾸면 URL이 돼요.
  final String photo;
  final PhotoKind photoKind;

  /// 기재된 비용(원).
  final int depositWon;
  final int rentWon;
  final int maintenanceWon;

  final List<Checkpoint> checkpoints;

  /// "상도동 한빛빌 201호"
  String get name => '$neighborhood $building';
}

/// 홈에 보이는 것.
class HomeFeed {
  const HomeFeed({
    required this.location,
    required this.title,
    required this.featured,
    required this.listings,
  });

  /// "서울 동작구 상도동"
  final String location;

  /// "숭실대 근처 원룸"
  final String title;

  /// 배너가 짚는, 지금 볼 방.
  final Listing featured;
  final List<Listing> listings;
}
