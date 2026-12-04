---
paths:
  - "test/**/*.dart"
---

# 테스트 작성 규칙

`task-feature`·`task-refactor`·`task-perf`에서 테스트를 작성할 때 따른다. 코드 스타일은 `.claude/rules/dart-style.md`를 그대로 따른다.

## 테스트 종류

| 종류 | 확인하는 것 | 대상 | 쓰는 작업 |
|---|---|---|---|
| 1. 유닛 테스트 | 대상 하나를 떼어 내고 의존성은 fake로 바꿔 결과값 확인 | UseCase, 데이터 변환, VM, ViewState, 공용 컴포넌트 동작 | 모든 작업 |
| 2. 통합 테스트 | 실제 의존성(Drift·SQLite 등)과 함께 돌려 연결 확인 | Repository 구현체 | 모든 작업 |
| 3. 디자인 스펙 테스트 | Figma 값과 위젯 값이 같은지 숫자로 비교 | 페이지, 공용 컴포넌트 | `task-feature` 2-2 |
| 4. 상태별 화면 테스트 | 상태값마다 목업으로 그린 화면을 PNG로 남겨 AI가 1차 검토하고 사용자가 확인 | 페이지, 공용 컴포넌트 | `task-feature` 2-2 |
| 5. 골든 테스트 | 이전 앱 화면 이미지와 픽셀 단위로 같은지 비교 | 페이지, 공용 컴포넌트 | `task-refactor` UI 리팩토링 |

- 실제 앱을 띄워 찍는 스크린샷·영상은 테스트가 아니라 "6. 화면 기록"으로 따로 다룬다
- 1~5는 모두 `flutter test`로 실행한다. 실기기·시뮬레이터에서 앱 전체를 돌리는 Flutter `integration_test`는 지금 쓰지 않는다
- 새 UseCase·Repository 구현체·VM Action·ViewState getter는 테스트를 함께 작성한다
- 정상 경로 + 빈 값·실패(fake의 실패 플래그)·경계값을 한 개 이상 넣는다
- 버그를 고치면 그 버그를 재현하는 테스트를 먼저 추가한다

## 공통

### 파일 이름·위치
- `lib/` 경로를 그대로 옮기고 파일명 끝에 `_test.dart`
  - `lib/features/map/viewmodel/map_vm.dart` → `test/features/map/viewmodel/map_vm_test.dart`
  - `lib/domain/usecase/property_usecase.dart` → `test/domain/usecase/property_usecase_test.dart`
  - 예외: 데이터 변환 테스트는 `test/data/mapper/`에 모은다 (1. 유닛 테스트 "데이터 변환")
- 종류별 파일 이름: 디자인 스펙 `<대상>_design_test.dart`, 상태별 화면 `<대상>_state_test.dart`, 골든 `<대상>_golden_test.dart`, 나머지 `<대상>_test.dart`
- 목업 데이터(테스트에 넣는 값)는 `test/mock/`에 둔다 (아래 "목업 데이터")
- 테스트 도구(가짜 객체·대기 시간 등)는 `test/helpers/`에 둔다
  - `fakes/fake_<인터페이스 이름>.dart`: domain Repository 인터페이스의 fake 구현
  - `fakes/fixed_<VM 파일 이름>.dart`: 받은 ViewState만 돌려주는 VM (아래 "4. 상태별 화면 테스트")
  - 여러 테스트 파일이 함께 쓰는 값·함수는 **용도가 드러나는 이름**의 파일로 둔다 (예: 대기 시간 `afterDebounce` → `durations.dart`). `constants.dart`·`utils.dart`처럼 넓은 이름은 쓰지 않고, 목업 데이터는 넣지 않는다
  - `golden.dart`: 앱 폰트를 읽는 `loadAppFonts()`, 화면 크기를 고정해 그리는 `pumpGolden()`·`settleGolden()`, 화면 크기 상수(`mobileSize`·`desktopSize`·`tallMobileSize`·`tallDesktopSize`) (아래 "앱 폰트·화면 크기", "5. 골든 테스트")
  - `screenshot.dart`: 위젯을 그려 PNG로 저장하는 `pumpScreen()`·`saveScreenshot()` (아래 "4. 상태별 화면 테스트")
- 한 테스트 파일의 동작에만 묶인 테스트용 어댑터(`_CountingAdapter` 등)는 그 파일 안에 private으로 둔다

### 테스트 이름
- `test('<조건>이면 <결과>다')` 형식의 한국어 문장 (예: `'매물이 있으면 상세 데이터로 바꿔 보여준다'`)
- 디자인 스펙 테스트는 `'<요소>는 Figma <값>과 같다'` (예: `'제목은 Figma header1(28/40, 700)과 같다'`)
- 같은 기능·메서드의 테스트가 여러 개면 `group('<기능>', ...)`으로 묶는다

### 목업 데이터 (`test/mock/`)
- 폴더 구분
  - `test/mock/components/`: 공용 컴포넌트 테스트용 값. 폴더는 `lib/components/`와 같게
    - `lib/components/widgets/keypad/price_keypad.dart` → `test/mock/components/widgets/keypad/price_keypad_mock.dart`
  - `test/mock/features/`: 페이지별 값. 폴더는 `lib/features/`와 같게
    - `lib/features/map/` → `test/mock/features/map/map_mock.dart`
  - `test/mock/shared/`: 그 밖에 여러 곳이 함께 쓰는 값 (매물·주소·거래 조건·금액·전화번호·날짜 표기, API 응답 JSON 등)
    - 예: `test/mock/shared/property_mock.dart`, `test/mock/shared/address_mock.dart`, `test/mock/shared/price_mock.dart`
- 파일 이름: `<대상>_mock.dart`
- **모두 public으로 쓰고**, 이름은 `mock` + 대상 + 내용 (한 파일로 모아도 겹치지 않게)
  - 값: `mockGangnamAddress`, `mockRentDeal`, `mockMapRentDeal`
  - 만드는 함수: `mockProperty({...})`, `mockMapProperty(...)`, `mockPropertyDetailProperty({...})` — 기본값을 두고 필요한 필드만 이름 있는 파라미터로 바꾼다
- **상태값마다 나눠 작성**: 위젯 코드나 사용자가 준 UI 이미지·CSS를 보고, 어떤 상태값에 따라 색상·레이아웃·표시 항목이 바뀌면 그 상태값마다 목업을 따로 만든다
  - 이름: `mock` + 대상 + 상태값 (예: `mockPropertyDetailRent`, `mockPropertyDetailJeonse`, `mockPropertyDetailBuy`)
  - 상태값은 enum 값 이름을 PascalCase로 쓴다 (`PropertyTransactionType.rent` → `Rent`)
  - 상태가 두 가지 이상 겹치면 바뀌는 조합만 나눈다 (`mockPropertyListEmpty`, `mockPropertyListRentFiltered`). 화면이 그대로인 조합은 만들지 않는다
  - 작성 전에 어떤 상태값이 화면을 바꾸는지 근거(위젯 분기 코드 위치, 이미지·CSS의 어느 부분)와 함께 목록으로 정리해 사용자에게 공유한다
  - 골든 이미지·상태별 화면 PNG의 상태값(`<페이지명>/<상태값>.png`)과 같은 단위로 맞춘다 (`mockPropertyDetailRent` → `property_detail/rent.png`)
  - 화면이 ViewState로 바뀌는 페이지·컴포넌트는 상태별 ViewState를 **상태 묶음**으로도 모은다 (아래 "4. 상태별 화면 테스트")
    - 이름: `mock` + 대상 + `States`, 타입은 `Map<String, ViewState>`
    - 키는 PNG 파일 이름이 되는 상태값(영문 snake_case), 값은 위에서 만든 상태별 목업
- 모음 파일: `test/mock/mock.dart`가 `test/mock/` 아래 모든 `*_mock.dart`를 `export`한다
  - 새 목업 파일을 만들면 `mock.dart`에 `export`를 추가한다
  - 테스트에서는 `import '../../mock/mock.dart';` 하나로 모든 목업 값을 쓴다
- 같은 값을 여러 페이지가 쓰면 `features/`가 아니라 `shared/`에 둔다
- **현재 상태**: 기존 테스트의 private 데이터(`_property()` 6개 파일 등)와 `test/helpers/fixtures.dart`는 아직 옮기지 않았다. 옮기는 작업은 `test/` 브랜치에서 따로 진행한다. 그 전까지 **새로 만드는 목업 데이터만** 이 규칙으로 작성한다

### fake
- mock 패키지(`mockito`·`mocktail`)는 쓰지 않는다. **domain 인터페이스를 `implements`한 fake**를 직접 만든다
- fake 작성 방식 (`fake_property_repository.dart` 참고)
  - 돌려줄 값은 public 필드로 둔다 (`property`, `controller`)
  - 호출 기록은 리스트 필드로 남긴다 (`saved`, `deletedIds`, `requests`)
  - 실패는 bool 필드로 켠다 (`shouldFailSave`) — 이름은 `.claude/rules/dart-style.md`의 bool 규칙을 따른다
  - 테스트에 필요 없는 메서드는 빈 구현으로 둔다
- 새 Repository 인터페이스를 추가하면 `test/helpers/fakes/`에 fake도 함께 추가한다
- Dio 요청은 `HttpClientAdapter`를 구현한 테스트용 어댑터로 바꿔 끼운다 (`in_flight_request_interceptor_test.dart`의 `_CountingAdapter`)
- 실제 서버는 부르지 않는다

### 앱 폰트·화면 크기
- 테스트 기본 폰트(Ahem)는 글자가 네모로 나오므로, 글자 모양이 결과에 영향을 주는 테스트는 앱 폰트 Pretendard(`assets/fonts/`)를 `FontLoader`로 불러온다
- **폰트는 디자인 스펙·상태별 화면·골든 테스트에서만 읽는다.** 유닛·통합 테스트는 읽지 않는다 (실행 시간)
- `test/helpers/golden.dart`의 `loadAppFonts()`를 필요한 테스트 파일의 `setUpAll`에서 부른다 (파일마다 한 번만 읽음). 테스트 파일 안에 폰트 로딩 함수를 따로 만들지 않는다
- 화면 크기는 `golden.dart`의 상수(`mobileSize` 390×844, `desktopSize` 1280×800, 세로로 긴 화면 `tallMobileSize`·`tallDesktopSize`)를 먼저 쓴다
- `test/flutter_test_config.dart`는 모든 테스트 앞에서 실행되므로 **폰트 로딩을 넣지 않는다** (골든 기준 폴더만 정함)
- 화면 크기를 바꾸면 `tester.view.physicalSize`·`devicePixelRatio`를 정하고 `addTearDown(tester.view.reset)`

```dart
void main() {
  setUpAll(loadAppFonts);

  testWidgets('기본 상태', (tester) async { ... });
}
```

### 실행
- 바꾼 영역만: `flutter test test/features/<기능>/`
- 커밋 전 전체: `flutter test` + `flutter analyze`
- 실패한 테스트는 지우거나 `skip`으로 넘기지 않는다. 원인을 고치거나 사용자에게 알린다

## 1. 유닛 테스트
대상 하나만 떼어 내고 의존성은 fake로 바꿔, 넣은 값에 대한 결과값을 확인한다.

### UseCase (`test/domain/usecase/`)
- fake Repository를 생성자로 직접 넣는다 (`PropertyUseCase(repository)`)
- 반환값과 fake에 남은 호출 기록을 함께 검사한다

```dart
setUp(() {
  repository = FakePropertyRepository();
  useCase = PropertyUseCase(repository);
});
```

### 데이터 변환 (`test/data/mapper/`)
JSON → DTO 변환(`fromJson`)과 DTO → 도메인 모델 변환(`lib/data/mapper/`)을 한 폴더에서 테스트한다. `fromJson`은 `lib/data/remote/<api>/dto/`에 있지만 변환 테스트끼리 모으려고 이 폴더에 둔다.

- 파일
  - JSON → DTO: `<dto 파일 이름>_test.dart` (`juso_response_dto.dart` → `test/data/mapper/juso_response_dto_test.dart`)
  - DTO → 도메인: `<mapper 파일 이름>_test.dart` (`juso_mapper.dart` → `test/data/mapper/juso_mapper_test.dart`)
- 입력 JSON은 실제 API 응답 모양 그대로 `test/mock/shared/`에 둔다 (`juso_response_mock.dart`의 `mockJusoResponseJson`, 오류 응답은 `mockJusoErrorJson`)
  - 실제 응답을 복사할 때 개인정보·키 값은 지우고 가짜 값으로 바꾼다
  - 응답 예시 출처(API 문서 버전, 받은 날짜)를 `///` 주석으로 남긴다
- 확인할 것
  - 정상 응답: 모든 필드가 DTO에 맞게 들어가는지
  - 값이 없거나 `null`·빈 문자열·빈 배열인 필드
  - 숫자가 문자열로 오는 필드(좌표 등), 타입이 다른 값이 왔을 때 동작
  - API 오류 응답 형식 (도로명주소 `errorCode` 등)

### VM (`test/features/<기능>/viewmodel/`)
- `ProviderContainer`에 `overrides`로 fake를 넣는다. 덮어쓰는 대상은 `lib/core/di/providers.dart`의 provider
  - **Repository provider만 fake로 덮는다.** UseCase provider는 덮지 않아서 VM → UseCase → fake Repository 흐름을 그대로 탄다
  - 기본값이 `throw UnimplementedError()`인 provider(`imageDirectoryProvider` 등, 앱 시작 때 값을 넣는 것)는 그 provider를 읽는 VM 테스트에서 **반드시 덮는다**. 빠뜨리면 테스트가 예외로 멈춘다
  - 이미 만든 값을 넣을 때는 `overrideWithValue(값)`, 생성할 때 `ref`가 필요하거나 Notifier provider를 바꿀 때는 `overrideWith((ref) => ...)`를 쓴다
- `tearDown`에서 `container.dispose()`
- 상태는 `container.read(xxxVMProvider)`로 읽는 helper(`state()`)를 둔다
- 비동기 로딩이 있는 VM은 `container.listen`으로 provider를 살려 둔 뒤 한 번 기다린다
- 상태 변경은 화면과 같게 **Action으로만** 호출한다

```dart
void action(EditPropertyAction action) => container.read(editPropertyVMProvider('a').notifier).action(action);
```

```dart
setUp(() {
  repository = FakePropertyRepository();
  container = ProviderContainer(
    overrides: [
      propertyRepositoryProvider.overrideWithValue(repository),
      imageDirectoryProvider.overrideWithValue(Directory('images')),
    ],
  );
});

tearDown(() => container.dispose());

Future<void> load() async {
  container.listen(propertyDetailVMProvider('a'), (_, _) {});
  await Future<void>.delayed(Duration.zero);
}
```

- debounce가 있는 VM은 `fixtures.dart`의 `afterDebounce`만큼 기다린다 (실제 debounce 값이 바뀌면 이 상수도 바꿈)

### ViewState (`test/features/<기능>/presentation/view_state/*_view_state_test.dart`)
- 파생 getter(`isCompleted` 등)와 `copyWith` 리셋(`() => null`)을 검사한다

### 공용 컴포넌트 동작 (`test/components/widgets/`)
- Flutter에서는 위젯 테스트(`testWidgets`)로 쓰지만, 컴포넌트 하나만 띄워 탭·입력에 대한 콜백 결과를 보므로 유닛 테스트로 다룬다
- `MaterialApp` + `Scaffold`로 감싸 `pumpWidget`, 값은 `viewState`로 넣고 콜백 결과를 리스트에 모아 검사한다 (`price_keypad_test.dart`)
- 글자 모양·여백은 보지 않는다 (디자인 스펙 테스트에서 봄)

## 2. 통합 테스트
실제 의존성과 함께 돌려 레이어 사이 연결을 확인한다.

### Repository 구현체 (`test/data/repository/`)
- 로컬 DB: 실제 Drift·SQLite를 메모리 DB로 띄우고 매 테스트 닫는다

```dart
setUp(() {
  db = AppDatabase(NativeDatabase.memory());
  repository = PropertyRepositoryImpl(db);
});

tearDown(() => db.close());
```

- Drift Row ↔ 도메인 모델 변환, 저장 후 조회·검색 조건·소프트 삭제 같은 쿼리 결과를 함께 확인한다
- 원격 API: 실제 서버 대신 테스트용 어댑터나 fake API로 응답을 정하고, Repository → API → mapper 연결을 확인한다
- 테이블을 바꾸면(`schemaVersion` 증가) 마이그레이션 전후 데이터가 유지되는지 확인한다

## 3. 디자인 스펙 테스트
Figma에 적힌 값(글자·색·크기·여백·모서리)과 코드가 그린 위젯의 값이 같은지 숫자로 비교하는 위젯 테스트. 골든 테스트(이전 앱 화면과 비교)와 다르게 **Figma가 기준**이다. `task-feature` 2-2에서 쓴다.

- 디자인 값 받기
  - Figma MCP를 쓸 수 있으면 MCP로 해당 프레임의 값을 읽는다 (디자인을 코드로 옮길 때는 `figma:figma-design-to-code` skill을 먼저 불러옴)
  - MCP를 쓸 수 없으면(인증 안 됨 등) 사용자에게 Figma 데이터를 요청한다
    - 받을 수 있는 형식: Figma 프레임 링크, Dev Mode의 CSS, 프레임 PNG·SVG 내보내기, 값을 적은 표
    - `.fig` 파일은 Figma 전용 바이너리라 읽지 않는다. 링크나 CSS로 달라고 요청한다
  - 읽은 값은 `lib/components/font.dart`·`color.dart`를 보고 토큰 이름(`AppFontStyle.header1`, `TextColor.dark` 등)에 맞춘다. 대응 토큰이 없으면 hex·숫자를 쓰고 사용자에게 알린다
- 비교 항목과 방법
  - 글자: `tester.widget<Text>(...).style`의 `fontSize`·`height`·`fontWeight`·`color`
  - 크기·위치: `tester.getSize()`, `tester.getTopLeft()`로 너비·높이·여백 계산
  - 색·모서리·그림자: `Container`·`DecoratedBox`의 `decoration` 값
  - 상태값마다 바뀌는 화면은 상태별 목업(`mockPropertyDetailRent` 등)으로 각각 확인한다
- 파일: `lib/` 경로를 따르고 이름은 `<대상>_design_test.dart` (예: `test/features/property_detail/presentation/screens/property_detail_design_test.dart`)
- `setUpAll(loadAppFonts)`로 앱 폰트를 읽고, 화면 크기는 Figma 프레임과 같게 맞춘다
- 실패하면 테스트 기대값을 바꾸지 않는다. 코드를 디자인에 맞추고, 디자인 쪽이 틀려 보이면(같은 요소인데 값이 다름 등) 사용자에게 알린다

## 4. 상태별 화면 테스트
상태값(거래 유형 미선택·전세·월세·매매 선택 등)에 따라 바뀌는 화면을 목업으로 그려 상태마다 PNG로 남긴다. AI가 PNG를 열어 Figma 시안과 비교해 1차 검토 기록을 남기고, 사용자가 PNG와 기록을 보고 확인한다. 숫자 비교는 디자인 스펙 테스트가, 눈으로 보는 비교는 이 테스트가 맡는다. `task-feature` 2-2에서 쓴다.

- 시뮬레이터·앱을 띄우지 않고 `flutter test`가 그린 화면을 저장한다. `lib/`에 목업 진입점을 두지 않기 때문이다
- 진행 순서
  1. 화면을 바꾸는 상태값 목록을 근거와 함께 사용자에게 공유한다 ("목업 데이터 > 상태값마다 나눠 작성")
  2. 상태별 ViewState 목업과 상태 묶음 `mock<대상>States`를 만든다
  3. 상태별 화면 테스트를 실행해 PNG를 만든다
  4. PNG를 하나씩 열어 Figma 시안과 비교하고 `review.md`를 쓴다
  5. 사용자에게 PNG 폴더와 `review.md` 경로를 알려 주고 확인을 받는다. 사용자가 고칠 점을 말하면 고친 뒤 3부터 다시 한다
- 테스트 파일: `lib/` 경로를 따르고 이름은 `<대상>_state_test.dart` (예: `test/features/apply_property/presentation/screens/apply_property_mobile_state_test.dart`)
  - 상태 묶음을 돌며 상태마다 `testWidgets` 하나를 만든다. 테스트 이름은 상태값 그대로 쓴다
  - 상태를 하나 더 보려면 **목업 묶음에 한 줄만 추가**하고 테스트 코드는 고치지 않는다
- 상태 넣는 방법: 화면이 `ref.watch(xxxVMProvider)`로 상태를 읽으므로, VM provider를 **받은 ViewState만 돌려주는 VM**으로 덮는다
  - `test/helpers/fakes/fixed_<VM 파일 이름>.dart`에 `FixedXxxVM extends XxxVM`을 두고 `build()`에서 받은 ViewState를 돌려준다
  - 버튼을 눌러 상태를 바꾸지 않는다. 탭 → Action → ViewState 흐름은 "1. 유닛 테스트 > VM"에서 확인한다
  - 공용 컴포넌트는 VM이 없으므로 `viewState`에 목업을 바로 넣는다
- PNG 저장: `test/helpers/screenshot.dart`의 `saveScreenshot(tester, '<페이지명>/<상태값>.png')`
  - **환경 변수 `SCREENSHOTS=1`일 때만 파일을 쓴다** (`Platform.environment['SCREENSHOTS'] == '1'`). 없으면 그리기만 하고 저장하지 않는다
  - 위젯을 `RepaintBoundary`로 감싸 그리고, `tester.runAsync` 안에서 `toImage()` → PNG 바이트로 바꿔 파일로 쓴다
  - 이미지 에셋·파일 이미지는 `runAsync` 안에서 `precacheImage`로 먼저 읽는다 (안 읽으면 빈칸으로 찍힘)
  - 없으면 처음 상태별 화면 테스트를 만드는 작업에서 함께 만든다
- PNG 위치: `test/screenshots/mock/` (gitignore 대상, 커밋하지 않고 PR 전 삭제)
  - 페이지: `test/screenshots/mock/<페이지명>/<상태값>.png` (예: `test/screenshots/mock/apply_property_type/jeonse.png`)
  - 공용 컴포넌트: `test/screenshots/mock/components/<컴포넌트명>/<상태값>.png`
  - 페이지명·상태값은 "5. 골든 테스트"의 이미지 위치 규칙과 같다. 데스크톱 레이아웃은 `<상태값>_desktop.png`
- `setUpAll(loadAppFonts)`로 앱 폰트를 읽고, 화면 크기는 Figma 프레임과 같게 맞춘다
- 실행: `SCREENSHOTS=1 flutter test <파일>` (Windows PowerShell은 `$env:SCREENSHOTS=1; flutter test <파일>`, 끝나면 `Remove-Item Env:SCREENSHOTS`). 실행할 때마다 PNG를 덮어쓴다. 비교 기준이 없으므로 예외 없이 그려지면 통과이고, 맞는지는 `review.md`와 사용자 확인으로 정한다
  - 평소 전체 `flutter test`·CI에서는 `SCREENSHOTS`가 없어 PNG가 생기지 않는다. 그래서 PR 전에 기록 파일을 지운 뒤 테스트를 다시 돌려도 PR 생성이 막히지 않는다
- 테스트에서 그려지지 않는 것: 네이티브 지도·웹뷰(빈칸), OS 상태바·키보드. `review.md`의 "확인하지 못한 것"에 적고 2-4 화면 기록에서 확인한다

### 검토 기록 (`review.md`)
PNG와 같은 폴더에 둔다 (`test/screenshots/mock/<페이지명>/review.md`). "6. 화면 기록"도 같은 형식으로 `test/screenshots/<페이지명>/review.md`에 쓴다.

```markdown
# <페이지명> 상태별 화면 검토 (<yyyy-MM-dd>, <브랜치명>)

| 상태값 | PNG | Figma와 다른 점 | 판정 |
|---|---|---|---|
| none | none.png | 없음 | 통과 |
| jeonse | jeonse.png | 버튼 사이 간격 8 → Figma 12 | 확인 필요 |

## 확인하지 못한 것
- 매물 위치 지도 (네이티브 지도, 2-4에서 확인)

## 사용자 확인
### 상태별 화면
- [ ] none — `none.png` (AI 판정: 통과)
- [ ] jeonse — `jeonse.png` (AI 판정: 확인 필요 — 버튼 사이 간격 8 → Figma 12)

### 그 밖에
- [ ] 화면을 바꾸는 상태값이 빠짐없이 있다 (빠진 상태가 있으면 알려 주기)
- [ ] 긴 주소·큰 금액·빈 값 같은 경계값 목업이 더 필요하지 않다
- [ ] 데스크톱 레이아웃 확인이 필요한지 정했다
- [ ] 대응 토큰이 없어 hex·숫자로 쓴 값을 확인했다
- [ ] "확인하지 못한 것"을 2-4에서 볼 목록으로 넘겨도 된다
```

- 판정은 `통과`·`확인 필요` 두 가지만 쓴다. 확인 필요는 다른 점을 숫자·토큰 이름으로 적는다 (hex 대신 `TextColor.medium` 등)
- "사용자 확인"은 같은 목록을 대화에도 보여 준다
  - 상태별 화면: 만든 PNG마다 한 줄씩, `mock<대상>States` 키 순서대로 쓴다. 형식은 `` - [ ] <상태값> — `<PNG 파일>` (AI 판정: <판정>[ — <다른 점>]) ``
  - 사용자는 PNG를 직접 보고 체크한다. `확인 필요`는 코드 수정·디자인 문제·의도한 차이 중 하나를 정해 줘야 체크한다
  - 그 밖에: 위 항목을 그대로 넣고, 해당 없는 항목은 지우지 않고 `(해당 없음)`을 붙인다
  - 2-4 화면 기록의 `review.md`는 PNG 파일에 플랫폼이 붙고(`rent_ios.png`), "그 밖에"의 마지막 항목 대신 `- [ ] 2-2에서 확인하지 못한 것을 실제 앱에서 확인했다`를 넣는다
- 비교할 Figma 시안이 없는 상태(loading·error 등)는 "Figma와 다른 점"에 `시안 없음`을 쓰고 판정은 `확인 필요`로 둔다

## 5. 골든 테스트
위젯을 그린 결과를 PNG(골든 파일)로 저장해 두고 다음 실행부터 픽셀 단위로 비교한다. 패키지 없이 `flutter_test`의 `matchesGoldenFile`을 쓴다. `task-refactor`의 UI 관련 리팩토링에서 **그 작업 동안 로컬에서만** 쓰고, 기능 추가 시 목업 화면 확인은 디자인 스펙 테스트·상태별 화면 테스트로 하고, 실제 앱 기록은 `task-feature` 2-4에서 한다.

- 이미지 위치: `test/goldens/` 한 곳에 모은다 (스크린샷 `test/screenshots/`, 영상 `test/recordings/`처럼 `test/` 바로 아래)
  - 페이지(`lib/features/<기능>/`): `test/goldens/<페이지명>/<상태값>.png`
    - 페이지명은 화면 파일 이름에서 `_screen`을 뺀 것 (`property_list_screen.dart` → `property_list`)
    - 예: `test/goldens/property_list/empty.png`, `test/goldens/property_list/filtered.png`
  - 공용 컴포넌트(`lib/components/`): `test/goldens/components/<컴포넌트명>/<상태값>.png`
    - 예: `test/goldens/components/price_keypad/default.png`
  - 상태값은 영문 snake_case로 화면 상태를 그대로 쓴다 (`loading`, `empty`, `loaded`, `error`, `selected`, `disabled`, 거래 유형별이면 `rent`·`jeonse`·`buy`)
  - 데스크톱 레이아웃처럼 크기가 다르면 상태값 뒤에 붙인다 (`loaded_desktop.png`)
- 테스트 파일은 `lib/` 경로를 따르고 이름은 `<대상>_golden_test.dart`
  - `test/features/property_list/presentation/screens/property_list_golden_test.dart`, `test/components/widgets/keypad/price_keypad_golden_test.dart`
- 경로 지정: `matchesGoldenFile`은 기본적으로 테스트 파일 기준 상대 경로라서, `test/flutter_test_config.dart`에서 비교 기준 폴더를 `test/goldens/`로 바꾼다. 그러면 테스트에서는 `matchesGoldenFile('property_list/empty.png')`처럼 `test/goldens/` 아래 경로만 쓴다
  - `goldenFileComparator = LocalFileComparator(Uri.file('${Directory.current.path}/test/goldens/flutter_test_config.dart'))` (파일 이름은 기준 폴더를 정하는 용도라 실제로 없어도 됨)
  - 이 파일과 `test/helpers/golden.dart`는 골든 외 테스트에도 영향이 없는 공용 도구라 git에 올려 둔다 (골든 PNG·`*_golden_test.dart`만 gitignore 대상). 골든 작업 때마다 다시 만들지 않는다
- 페이지·컴포넌트 골든은 `pumpGolden(tester, <위젯>, overrides: [...], size: desktopSize)`로 그린다
  - `ProviderScope(overrides)` + `MaterialApp(theme: Pretendard)`로 감싸고, 화면 크기 고정·`addTearDown(tester.view.reset)`·이미지 로딩 대기(`settleGolden`)까지 한다
  - 화면 이동·입력 뒤 다시 찍을 때는 `settleGolden(tester)`로 기다린 뒤 `matchesGoldenFile`을 부른다
- **골든은 git에 올리지 않는다.** 기준 이미지(`test/goldens/`)와 테스트 코드(`*_golden_test.dart`) 모두 gitignore 대상이다
  - 기준 PNG가 없으면 `matchesGoldenFile`이 실패하므로, 테스트 코드만 커밋되면 새로 clone한 폴더·CI의 `flutter test`가 깨진다. 그래서 코드도 함께 뺀다
  - 커밋 계획에 골든 파일을 넣지 않는다
- 기준은 리팩토링할 때마다 **코드를 바꾸기 전에 새로 만든다.** `test/goldens/`에 예전 기준이 남아 있으면 지우고 다시 저장한다 (오래된 main 기준과 비교하지 않게)
- `setUpAll(loadAppFonts)`로 앱 폰트를 읽고, 화면 크기를 고정한다
- 페이지 단위 골든은 `ProviderScope(overrides: [...])`로 fake 데이터를 넣는다. 덮는 규칙은 "1. 유닛 테스트 > VM"과 같다. 네이티브 지도·웹뷰처럼 테스트에서 그려지지 않는 위젯은 대상에서 뺀다
- **골든은 macOS에서만 만들고 비교한다.** OS·Flutter 버전·폰트 렌더링이 다르면 픽셀이 달라져 실패하므로, 기준 저장과 비교는 같은 컴퓨터·같은 Flutter 버전에서 한다
- 기준 저장: `flutter test --update-goldens <파일>` / 비교: `flutter test <파일>`
  - **비교에서 실패했을 때 `--update-goldens`로 덮어쓰지 않는다.** 실패 시 생기는 `test/goldens/failures/` 폴더의 diff 이미지로 원인을 찾고 사용자에게 알린다

## 6. 화면 기록 (스크린샷·영상)
실제 앱을 띄워 상태별 화면을 기록한다. `task-feature` 2-4, `task-refactor` 4-2·4-3, `task-perf` 3-2·3-5에서 쓴다.

- **지금 작업 중인 컴퓨터에서 실행할 수 있는 환경만 기록한다.** 실행할 수 없는 플랫폼은 기록하지 않고, 사용자에게 "이 플랫폼은 확인하지 못함"이라고 알린다
- 시작 전에 OS를 확인하고 기록할 대상을 사용자에게 알린다 (`uname -s`: `Darwin` = macOS, Windows에서는 PowerShell `$env:OS`)

| 작업 컴퓨터 | 기록 대상 | 기록하지 않음 |
|---|---|---|
| macOS | macOS 앱, iOS 시뮬레이터, Android 에뮬레이터 | Windows |
| Windows | Windows 앱, Android 에뮬레이터 (설치돼 있을 때) | macOS, iOS |

- 위치·이름
  - 스크린샷: `test/screenshots/<페이지명>/<상태값>_<플랫폼>.png`
  - 영상: `test/recordings/<페이지명>/<상태값>_<플랫폼>.<mp4|mov>`
  - gitignore 대상, PR 전 삭제. `test/screenshots/mock/`은 "4. 상태별 화면 테스트" 전용이라 여기에 쓰지 않는다
  - 페이지명·상태값은 "5. 골든 테스트"의 이미지 위치 규칙과 같다. 플랫폼은 `ios`·`android`·`macos`·`windows`
  - 예: `test/screenshots/property_detail/loaded_ios.png`, `test/recordings/property_detail/loaded_android.mp4`
  - 리팩토링 비교 영상은 상태값 자리에 `before`·`after`를 쓴다 (`test/recordings/property_detail/before_ios.mp4`)
    - before·after는 같은 폴더의 `scenario.md`대로 같은 입력값으로 녹화한다 (작성 방법은 `task-refactor` 4-2·4-3)
  - 아래 명령의 `<이름>`은 `<페이지명>/<상태값>_<플랫폼>`이다. 폴더가 없으면 `mkdir -p`로 먼저 만든다
- 영상 비교 (macOS, Xcode의 Swift 사용, 추가 설치 없음)
  - `swift -suppress-warnings tool/video_frames.swift <영상> <출력 폴더> [멈춘 시간=0.05] [프레임 너비=360]`
  - 영상의 실제 프레임을 모두 읽어, 화면이 `멈춘 시간`(초) 이상 유지되고 직전에 저장한 화면과 다를 때만 저장한다. 가만히 있는 구간과 같은 화면 반복은 빠진다
  - 출력: `001.png`… 프레임, `index.tsv`(파일·영상 시각), `sheet_01.png`…(프레임 24장씩 번호·시각을 붙인 한 장 이미지)
  - 출력 폴더는 `<scratchpad>/frames/<페이지명>_<before|after>`로 두고, before·after의 `sheet_*.png`를 나란히 읽어 비교한다. 자세히 볼 프레임만 개별 PNG를 연다
  - 빠르게 연속 탭한 중간 화면이 빠지면 `멈춘 시간`을 줄이고, 프레임이 너무 많으면 늘린다
  - 긴 영상(수 분)은 1분 넘게 걸릴 수 있어 백그라운드로 실행한다
- 기록을 남기면 "4. 상태별 화면 테스트 > 검토 기록"과 같은 형식으로 `test/screenshots/<페이지명>/review.md`를 쓴다
- macOS에서
  - iOS 시뮬레이터 스크린샷: `xcrun simctl io booted screenshot test/screenshots/<이름>.png`
  - iOS 시뮬레이터 영상: `xcrun simctl io booted recordVideo test/recordings/<이름>.mp4` (끝낼 때 Ctrl+C)
  - macOS 앱 스크린샷: `screencapture -x test/screenshots/<이름>.png` (전체 화면)
  - macOS 앱 영상: `screencapture -x -v -V <초> test/recordings/<이름>.mov`
  - `screencapture`는 터미널에 화면 기록 권한(시스템 설정 → 개인정보 보호 및 보안 → 화면 기록)이 필요하다. 권한이 없어 검은 화면이 찍히면 사용자에게 권한을 요청한다
- Windows에서
  - 스크린샷: PowerShell에서 `System.Windows.Forms`·`System.Drawing`으로 전체 화면을 캡처해 `test/screenshots/<이름>.png`에 저장
  - 영상: 기본 명령줄 도구가 없으므로 사용자에게 녹화를 요청한다 (Win+Alt+R, Xbox Game Bar)
- Android 에뮬레이터 (macOS·Windows 공통)
  - SDK 위치: macOS `~/Library/Android/sdk`, Windows `%LOCALAPPDATA%\Android\Sdk`. `adb`·`emulator`가 PATH에 없으면 SDK의 `platform-tools/adb`, `emulator/emulator` 전체 경로로 부른다
  - AVD 목록: `emulator -list-avds` → 띄우기: `emulator -avd <이름>` (Android Studio를 켜지 않아도 됨). AVD가 없으면 사용자에게 Android Studio Device Manager에서 만들어 달라고 요청한다
  - 스크린샷: `adb exec-out screencap -p > test/screenshots/<이름>.png`
  - 영상: `adb shell screenrecord /sdcard/record.mp4` (최대 3분, 끝낼 때 Ctrl+C) → `adb pull /sdcard/record.mp4 test/recordings/<이름>.mp4` → `adb shell rm /sdcard/record.mp4`
