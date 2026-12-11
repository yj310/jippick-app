/// 사진 종류 (Photo Tag).
enum PhotoKind { interior, floorPlan }

/// 거래 종류. 검색에서 거름.
enum DealType { monthly, jeonse }

/// 기재 상태. 이 세 가지뿐이에요 (Specs 3. 화면에 나오는 데이터).
enum ListedStatus {
  /// 기재
  listed,

  /// 중개사 미기재 — 값이 비어 있음. 없음이 아니에요
  notListed,

  /// 확인 필요
  needsCheck,
}

/// 값이 있으면 글자, 없으면 상태. 0이나 "—"를 넣지 않아요.
class ListedValue {
  const ListedValue.text(String this.text) : status = null;
  const ListedValue.status(ListedStatus this.status) : text = null;

  final String? text;
  final ListedStatus? status;
}

class Checkpoint {
  const Checkpoint({
    required this.title,
    required this.status,
    required this.description,
    required this.termId,
    required this.termName,
  });

  final String title;
  final ListedStatus status;
  final String description;

  /// 이어진 용어. "뜻 보기"가 이 용어의 시트를 열어요.
  final String termId;

  /// 이어진 용어의 이름. 홈 배너가 "융자금 · 관리비 보기"처럼 짚어요.
  final String termName;
}

class Listing {
  const Listing({
    required this.id,
    required this.address,
    required this.neighborhood,
    required this.building,
    required this.school,
    required this.walkMinutes,
    required this.photo,
    required this.heroPhoto,
    required this.photoKind,
    required this.dealType,
    required this.depositWon,
    required this.rentWon,
    required this.maintenanceWon,
    required this.included,
    required this.loan,
    required this.checkpoints,
    this.station = '',
  });

  final String id;

  /// "서울 동작구 상도동"
  final String address;

  /// "상도동"
  final String neighborhood;

  /// "한빛빌 201호"
  final String building;

  /// "숭실대"
  final String school;
  final int walkMinutes;

  /// 사진 에셋 경로. API로 바꾸면 URL이 돼요.
  final String photo;

  /// 매물 상세 맨 위의 넓은 사진.
  final String heroPhoto;
  final PhotoKind photoKind;
  final DealType dealType;

  /// 기재된 비용(원). 합계를 내지 않아요.
  final int depositWon;
  final int rentWon;
  final int maintenanceWon;

  /// 관리비 포함 항목.
  final ListedValue included;

  /// 융자금.
  final ListedValue loan;

  final List<Checkpoint> checkpoints;

  /// 가까운 역. 검색에서 찾을 때 써요. 화면에는 적지 않아요.
  final String station;

  bool get isJeonse => dealType == DealType.jeonse;

  /// "상도동 한빛빌 201호"
  String get name => '$neighborhood $building';
}

/// 홈에 보이는 것.
class HomeFeed {
  const HomeFeed({required this.location, required this.title, required this.featured, required this.listings});

  /// "서울 동작구 상도동"
  final String location;

  /// "숭실대 근처 원룸"
  final String title;

  /// 배너가 짚는, 지금 볼 방.
  final Listing featured;
  final List<Listing> listings;
}

/// 이어 불러오는 목록의 한 쪽.
class ListingPage {
  const ListingPage({required this.items, required this.total, required this.nextOffset});

  final List<Listing> items;

  /// 조건에 맞는 전체 개수.
  final int total;

  /// 다음에 불러올 자리. 더 없으면 null.
  final int? nextOffset;
}
