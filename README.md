# 집픽 (jippick-app)

첫 자취방을 구하는 대학생을 위한 앱. 매물 정보의 빈칸을 드러내고, 어려운 용어를 풀어 주고, 중개사에게 물어볼 질문을 담아 방문 때 꺼내 쓰게 해요.

Figma 디자인 시스템(집픽 Design System v0.6.0)의 Light 화면을 그대로 옮긴 Flutter 앱이에요. iOS와 Android를 대상으로 해요.

## 실행

```bash
flutter pub get
flutter run
```

로딩·오류 화면을 보려면 데이터 경계에서 지연과 실패를 흉내 내요.

```bash
flutter run --dart-define=SIM_DELAY_MS=1500
flutter run --dart-define=SIM_FAIL=true
```

## 확인

```bash
flutter analyze
flutter test                              # 컴포넌트, 여덟 흐름, 화면별 폭(320·375·430)과 글자 2배
flutter test integration_test -d <기기>   # 시뮬레이터·에뮬레이터에서 여덟 흐름을 실제로 눌러 봄
```

화면을 고친 뒤에는 골든과 Figma 비교 그림을 다시 만들어요. 비교 그림은 `docs/compare/`에 화면마다 한 장씩, 그리고 세 화면씩 묶은 `sheet_*.png`로 들어 있어요. 왼쪽이 Figma, 오른쪽이 Flutter예요.

```bash
flutter test --update-goldens test/screens_test.dart
python3 tool/compare.py
```

## 폴더 구조

```
tokens/jippick-tokens.json   토큰 원본 (Figma 변수와 값이 같아요)
tool/generate_tokens.dart    JSON → Dart 토큰 생성기
tool/compare.py              Figma 화면과 골든을 나란히 붙이는 스크립트
lib/
  tokens/                    생성된 토큰(*.g.dart)과 테마
  components/                Figma 컴포넌트 하나 = 위젯 하나
  screens/                   화면. components의 위젯을 조립해서만 만들어요
    common/                  화면 틀(Top Bar · Body · Bottom CTA · Toast), 시트 여는 함수
  data/                      모델, 저장소 인터페이스, 예시 데이터, 기기 저장, 금액 표기
    sample/sample_terms.dart 용어 사전 문구 (검수 전 — 여기 한 파일에만 있어요)
  strings/ko.dart            화면 문구 (Figma에 적힌 그대로. 새로 쓴 것은 "새 문구" 표시)
  assets/jippick_assets.dart 이미지 경로 한곳 (저해상도 이미지 교체 지점)
  app/                       앱, 라우터, 경로
assets/                      글꼴(Pretendard), 아이콘(SVG 26종, 24 그리드), 이미지
test/                        컴포넌트·흐름·화면 테스트, 골든
integration_test/            기기에서 도는 여덟 흐름
docs/compare/                Figma와 나란히 비교한 그림
```

## 토큰을 다시 만드는 법

색, 간격, 모서리, 글자 크기는 코드에 숫자로 쓰지 않아요. `tokens/jippick-tokens.json`만 고치고 다시 만들어요.

```bash
dart run tool/generate_tokens.dart
```

이름은 Figma 변수의 코드 이름과 같아요: `bg/brand` → `JippickColors.bgBrand`, `space/16` → `JippickSize.space16`, `Body/M Strong` → `JippickText.bodyMStrong`. 위젯에서는 `context.colors.bgBrand`처럼 테마에서 꺼내 써요.

토큰에 없는 컴포넌트 고유 치수(배너 높이 136, 카드 사진 높이 100 같은 것)는 그 컴포넌트 안에 이름 붙은 상수로 뒀어요.

## Figma 컴포넌트 ↔ 위젯

위젯은 모두 `lib/components/`에 있어요. 이름이 Material과 겹쳐서(`IconButton`, `FilterChip`, `TabBar`, `BottomSheet`, `Dialog`, `Divider`) 화면과 컴포넌트 코드는 `package:flutter/widgets.dart`만 가져와요.

| Figma | 위젯 | 속성 (Figma → 코드) |
| --- | --- | --- |
| Top Bar | `TopBar` | Type → `type`(page · home · root), `title`, Show more → `showMore`, Show share → `showShare` |
| Icon Button | `IconButton` | `icon`, `label`(읽어 줄 이름) |
| Icon/* | `LineIcon` + `JippickIcons` | `size`(12·16·20·24), `color` |
| Logo/Horizontal | `LogoHorizontal` | `height` |
| Button | `Button` | Type → `type`(primary · secondary · outline · text · danger), Size → `size`(large · medium), State → `onTap` 없음(Disabled) · `loading`, `icon` |
| Bottom CTA | `BottomCta` | Buttons=1·2 → `primary`, `secondary` |
| Text Link | `TextLink` | `label` |
| Tab Bar / Tab Item | `TabBar` / `TabItem` | Active → `active`(1~4) |
| Checkpoint Banner | `CheckpointBanner` | `title`, `action` |
| Quick Menu / Quick Menu Item | `QuickMenu` / `QuickMenuItem` | `illust`, `label` |
| Section Header | `SectionHeader` | `location`, `title`, `count` |
| Filter Chip | `FilterChip` | `label`, Selected → `selected` |
| Listing Card | `ListingCard` | `photo`, `price`, `name`, `meta`, `walk`, Saved → `saved`, State → `state` |
| Photo Tag | `PhotoTag` | `label` |
| Eyebrow | `Eyebrow` | Tone → `tone`(default · accent · onBrand) |
| Page Heading | `PageHeading` | `title`, `description` |
| Section Title | `SectionTitle` | `title`, `count`, `status` |
| Checkpoint List / Checkpoint Item | `CheckpointList` / `CheckpointItem` | `number`, `title`, `status`, `description`, Divider → `divider` |
| Cost Summary | `CostSummary` | `items` |
| Status Chip | `StatusChip` | Tone → `tone`(neutral=기재 · empty=중개사 미기재 · caution=확인 필요) |
| Count Badge | `CountBadge` | Shape → `shape`(rounded · pill) |
| Inline Notice | `InlineNotice` | Tone → `tone`(info · brand) |
| Toast | `Toast` | Tone → `tone`(neutral · success · danger) |
| Skeleton | `Skeleton` | Type → `type`(line · block · card) |
| Progress Card | `ProgressCard` | State → `done` / `total` |
| Group Header | `GroupHeader` | `name`, `count` |
| Question Card | `QuestionCard` | State → `state`(open · done), Memo → `answerMemo` 유무, Size → `size`(default · large), Show prep memo → `showPrepMemo` |
| Suggested Question | `SuggestedQuestion` | `source`, `question` |
| Search Field | `SearchField` | State → 초점 · 값 |
| Segmented Control / Segment | `SegmentedControl` / `Segment` | Segments → `segments`, `selected` |
| Text Area | `TextArea` | State → 초점 · 값 · `errorText` · `enabled` |
| List Item | `ListItem` | `label`, `description` |
| Divider | `Divider` | Type → `type`(full · inset) |
| Empty State | `EmptyState` | `illust`, `title`, `description`, `action` |
| Error State | `ErrorState` | `title`, `description`, `action` |
| Compare Header | `CompareHeader` | `aPhoto`, `bPhoto`, `aLabel`, `bLabel` |
| Compare Row | `CompareRow` | Type → 칸에 넣는 위젯(글자 · `StatusChip` · `CountBadge`) |
| Term Sheet | `TermSheet` | `term`, `meaning`, `reason`, `suggestedQuestion`, `action` |
| Share Sheet | `ShareSheet` | `groups`, `action` |
| Bottom Sheet | `BottomSheet` | `title`, `content`, `action` |
| Action Sheet / Action Item | `ActionSheet` / `ActionItem` | Tone → `tone`(default · danger) |
| Dialog | `Dialog` | `title`, `body`, `secondary`, `primary` |
| Status Bar | (시스템 상태 표시줄 — 위젯 없음) | |

Figma 컴포넌트가 아닌 바탕 위젯은 둘이에요: `Pressable`(눌림 상태), `TapArea`(Figma의 Tap area 레이어 — 보이는 크기보다 넓은 탭 영역).

## 화면

| 탭 | 화면 (Figma 번호) | 파일 |
| --- | --- | --- |
| 매물 탐색 | 01 홈(09 로딩 · 10 오류 · 12 긴 텍스트), 13 검색(29 결과 없음), 02 · 18 매물 상세(04 담은 뒤 · 26 로딩 · 27 오류 · 11 긴 텍스트) | `screens/home`, `screens/search`, `screens/listing` |
| 방문 후보 | 14 방문 후보(28 빈 상태), 05 후보 비교 | `screens/candidates` |
| 질문 노트 | 06 · 19 · 20 · 21 질문 노트(08 빈 상태 · 24 · 25 저장 뒤 알림), 23 방문 모드 | `screens/questions` |
| 용어 사전 | 22 용어 사전(30 권리 · 31 계약) | `screens/glossary` |
| 오버레이 | 03 용어 설명 시트, 07 목록 공유 시트, 15 답변 메모 작성, 16 더보기 메뉴, 17 질문 지우기 확인, 질문 직접 추가, 토스트 | `screens/common/sheets.dart` |

## 데이터

서버는 없어요. 화면은 `ListingRepository` · `GlossaryRepository`(인터페이스)만 알고, 지금은 `Sample…Repository`가 Figma 예시 화면의 값을 돌려줘요. 실제 API가 생기면 `lib/data/providers.dart`의 `listingRepositoryProvider` · `glossaryRepositoryProvider`만 바꿔요.

사용자가 만든 것(담은 질문, 메모, 물어봤는지, 방문 후보)은 `UserDataStore`를 거쳐 기기에 저장돼요(`shared_preferences`). 앱을 다시 켜도 남아 있어요.

### 예시 데이터 두 벌

- `SampleSet.figma` — Figma 예시 화면에 적힌 값만(집 2곳, 용어 12개). 테스트와 Figma 비교는 이걸로 해요.
- `SampleSet.demo` — 앱을 켜면 보이는 넉넉한 예시(집 16곳 · 월세 12 전세 4, 용어 21개, 처음부터 담겨 있는 방문 후보 3곳과 질문 6개). `lib/data/sample/demo_data.dart`와 `sample_terms.dart`의 `extra`에 있고, Figma에 없는 값이라 **문구는 검수 전**이에요.
- 예시 매물 사진은 `assets/images/mock/`에 있어요. `python3 tool/generate_mock_images.py`로 만든 임시 그림(평면도 6장, Figma 실내 사진을 뒤집거나 색을 바꾼 3장)이라 실제 사진을 받으면 파일만 바꾸면 돼요.
- 처음 값이 바뀌어서 기기 저장 키를 `jippick.userData.v2`로 올렸어요.

### 화면 이동

- 매물 상세와 후보 비교는 연 탭(매물 탐색 · 방문 후보) 안에 쌓여요. 뒤로 가면 온 화면으로 돌아가요.
- 다른 탭으로 가면 그 탭에서 보던 화면이 그대로 있고, 지금 탭을 다시 누르면 첫 화면으로 가요.
- 첫 탭이 아닌 곳에서 Android 뒤로 가기를 누르면 매물 탐색으로 가요.
- 매물 찾기는 8곳씩 이어 불러와요(`ListingRepository.search`의 `offset` · `limit`). 홈은 6곳만 보여 주고 "매물 더 보기"로 이어져요.

## 글꼴

Pretendard Regular · Medium · Bold를 `assets/fonts/`에 넣었어요 (SIL Open Font License, `assets/fonts/OFL.txt`).

Figma 파일은 Pretendard가 설치되지 않은 환경에서 열면 대체 글꼴로 그려져요. `docs/compare/`의 Figma 쪽 그림이 그 상태라서, 앱의 글자 폭이 그림보다 5%쯤 좁아요. 배치와 크기는 같아요.
