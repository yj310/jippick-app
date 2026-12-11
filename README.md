# 집픽 (jippick-app)

첫 자취방을 구하는 대학생을 위한 앱. Figma 디자인 시스템(집픽 Design System v0.6.0)을 그대로 옮긴 Flutter 앱이에요.

> 진행 상태: **1차** — 토큰, 홈에 쓰이는 컴포넌트, 01 홈 화면까지. 나머지 화면은 자리만 있어요.

## 실행

```bash
flutter pub get
flutter run
```

로딩·오류 화면을 보려면 데이터 경계에서 지연과 실패를 흉내 내요.

```bash
flutter run --dart-define=SIM_DELAY_MS=1500 --dart-define=SIM_FAIL=true
```

## 확인

```bash
flutter analyze
flutter test
```

Figma와 나란히 비교한 그림은 `docs/compare/`에 있어요. 다시 만들려면:

```bash
flutter test --update-goldens test/screens/home_screen_test.dart
python3 tool/compare.py docs/compare/home_375_figma.png test/screens/goldens/home_375.png docs/compare/home_375.png
```

## 폴더 구조

```
tokens/jippick-tokens.json   토큰 원본 (Figma 변수와 값이 같아요)
tool/generate_tokens.dart    JSON → Dart 토큰 생성기
lib/
  tokens/                    생성된 토큰(*.g.dart)과 테마
  components/                Figma 컴포넌트 하나 = 위젯 하나
  screens/                   화면. components의 위젯을 조립해서만 만들어요
  data/                      모델, 저장소 인터페이스, 예시 데이터, 금액 표기
  strings/ko.dart            화면 문구 (Figma에 적힌 그대로)
  assets/jippick_assets.dart 이미지 경로 한곳 (저해상도 이미지 교체 지점)
  app/                       앱, 라우터, 경로
assets/                      글꼴(Pretendard), 아이콘(SVG, 24 그리드), 이미지
test/                        컴포넌트·화면 테스트, 골든
```

## 토큰을 다시 만드는 법

색, 간격, 모서리, 글자 크기는 코드에 숫자로 쓰지 않아요. `tokens/jippick-tokens.json`만 고치고 다시 만들어요.

```bash
dart run tool/generate_tokens.dart
```

이름은 Figma 변수의 코드 이름과 같아요: `bg/brand` → `JippickColors.bgBrand`, `space/16` → `JippickSize.space16`, `Body/M Strong` → `JippickText.bodyMStrong`.
위젯에서는 `context.colors.bgBrand`처럼 테마에서 꺼내 써요.

## Figma 컴포넌트 ↔ 위젯

| Figma | 위젯 | 속성 |
| --- | --- | --- |
| Top Bar | `TopBar` | `type`(page · home · root), `title`, `showMore`, `showShare` |
| Icon Button | `IconButton` | `icon`, `label`(읽어 줄 이름) |
| Icon/* | `LineIcon` + `JippickIcons` | `size`, `color` |
| Logo/Horizontal | `LogoHorizontal` | |
| Checkpoint Banner | `CheckpointBanner` | `title`, `action` |
| Quick Menu / Quick Menu Item | `QuickMenu` / `QuickMenuItem` | `illust`, `label` |
| Section Header | `SectionHeader` | `location`, `title`, `count` |
| Filter Chip | `FilterChip` | `label`, `selected` |
| Listing Card | `ListingCard` | `photo`, `price`, `name`, `meta`, `walk`, `saved`, `state` |
| Photo Tag | `PhotoTag` | `label` |
| Eyebrow | `Eyebrow` | `label`, `tone`(default · accent · onBrand) |
| Tab Bar / Tab Item | `TabBar` / `TabItem` | `active`(1~4) |
| Status Bar | (시스템 상태 표시줄 — 위젯 없음) | |

위젯 이름이 Material과 겹쳐서(`IconButton`, `FilterChip`, `TabBar`) 화면과 컴포넌트 코드는 `package:flutter/widgets.dart`만 가져와요.

## 데이터

서버는 없어요. `ListingRepository`(인터페이스) 뒤에 `SampleListingRepository`가 Figma 예시 화면의 값을 돌려줘요. 실제 API가 생기면 `lib/data/providers.dart`의 `listingRepositoryProvider`만 바꿔요.
