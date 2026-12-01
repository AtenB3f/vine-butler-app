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
| 4. 골든 테스트 | 이전 앱 화면 이미지와 픽셀 단위로 같은지 비교 | 페이지, 공용 컴포넌트 | `task-refactor` UI 리팩토링 |

- 모두 `flutter test`로 실행한다. 실기기·시뮬레이터에서 앱 전체를 돌리는 Flutter `integration_test`는 지금 쓰지 않는다
- 새 UseCase·Repository 구현체·VM Action·ViewState getter는 테스트를 함께 작성한다
- 정상 경로 + 빈 값·실패(fake의 실패 플래그)·경계값을 한 개 이상 넣는다
- 버그를 고치면 그 버그를 재현하는 테스트를 먼저 추가한다

## 공통

### 파일 이름·위치
- `lib/` 경로를 그대로 옮기고 파일명 끝에 `_test.dart`
  - `lib/features/map/map_vm.dart` → `test/features/map/map_vm_test.dart`
  - `lib/domain/usecase/property_usecase.dart` → `test/domain/usecase/property_usecase_test.dart`
  - 예외: 데이터 변환 테스트는 `test/data/mapper/`에 모은다 (1. 유닛 테스트 "데이터 변환")
- 종류별 파일 이름: 디자인 스펙 `<대상>_design_test.dart`, 골든 `<대상>_golden_test.dart`, 나머지 `<대상>_test.dart`
- 목업 데이터(테스트에 넣는 값)는 `test/mock/`에 둔다 (아래 "목업 데이터")
- 테스트 도구(가짜 객체·대기 시간 등)는 `test/helpers/`에 둔다
  - `fakes/fake_<인터페이스 이름>.dart`: domain Repository 인터페이스의 fake 구현
  - 여러 테스트 파일이 함께 쓰는 값·함수는 **용도가 드러나는 이름**의 파일로 둔다 (예: 대기 시간 `afterDebounce` → `durations.dart`). `constants.dart`·`utils.dart`처럼 넓은 이름은 쓰지 않고, 목업 데이터는 넣지 않는다
  - `golden.dart`: 앱 폰트를 읽는 `loadAppFonts()` (아래 "앱 폰트·화면 크기")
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
  - 골든 이미지 상태값(`test/goldens/<페이지명>/<상태값>.png`)과 같은 단위로 맞춘다 (`mockPropertyDetailRent` → `property_detail/rent.png`)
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
- **폰트는 디자인 스펙 테스트·골든 테스트에서만 읽는다.** 유닛·통합 테스트는 읽지 않는다 (실행 시간)
- `test/helpers/golden.dart`의 `loadAppFonts()`를 필요한 테스트 파일의 `setUpAll`에서 부른다 (파일마다 한 번만 읽음). 없으면 처음 디자인 스펙·골든 테스트를 만드는 작업에서 함께 만든다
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

### VM (`test/features/<기능>/`)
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

### ViewState (`test/features/<기능>/*_view_state_test.dart`)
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
- 파일: `lib/` 경로를 따르고 이름은 `<대상>_design_test.dart` (예: `test/features/property_detail/property_detail_design_test.dart`)
- `setUpAll(loadAppFonts)`로 앱 폰트를 읽고, 화면 크기는 Figma 프레임과 같게 맞춘다
- 실패하면 테스트 기대값을 바꾸지 않는다. 코드를 디자인에 맞추고, 디자인 쪽이 틀려 보이면(같은 요소인데 값이 다름 등) 사용자에게 알린다

## 4. 골든 테스트
위젯을 그린 결과를 PNG(골든 파일)로 저장해 두고 다음 실행부터 픽셀 단위로 비교한다. 패키지 없이 `flutter_test`의 `matchesGoldenFile`을 쓴다. `task-refactor`의 UI 관련 리팩토링에서 쓰고, 기능 추가 시 목업 화면 확인은 디자인 스펙 테스트로 하고, 실제 앱 기록은 `task-feature` 2-4에서 한다.

- 이미지 위치: `test/goldens/` 한 곳에 모은다 (스크린샷 `test/screenshots/`, 영상 `test/recordings/`처럼 `test/` 바로 아래)
  - 페이지(`lib/features/<기능>/`): `test/goldens/<페이지명>/<상태값>.png`
    - 페이지명은 화면 파일 이름에서 `_screen`을 뺀 것 (`property_list_screen.dart` → `property_list`)
    - 예: `test/goldens/property_list/empty.png`, `test/goldens/property_list/filtered.png`
  - 공용 컴포넌트(`lib/components/`): `test/goldens/components/<컴포넌트명>/<상태값>.png`
    - 예: `test/goldens/components/price_keypad/default.png`
  - 상태값은 영문 snake_case로 화면 상태를 그대로 쓴다 (`loading`, `empty`, `loaded`, `error`, `selected`, `disabled`, 거래 유형별이면 `rent`·`jeonse`·`buy`)
  - 데스크톱 레이아웃처럼 크기가 다르면 상태값 뒤에 붙인다 (`loaded_desktop.png`)
- 테스트 파일은 `lib/` 경로를 따르고 이름은 `<대상>_golden_test.dart`
  - `test/features/property_list/property_list_golden_test.dart`, `test/components/widgets/keypad/price_keypad_golden_test.dart`
- 경로 지정: `matchesGoldenFile`은 기본적으로 테스트 파일 기준 상대 경로라서, `test/flutter_test_config.dart`에서 비교 기준 폴더를 `test/goldens/`로 바꾼다. 그러면 테스트에서는 `matchesGoldenFile('property_list/empty.png')`처럼 `test/goldens/` 아래 경로만 쓴다
  - `goldenFileComparator = LocalFileComparator(Uri.file('${Directory.current.path}/test/goldens/flutter_test_config.dart'))` (파일 이름은 기준 폴더를 정하는 용도라 실제로 없어도 됨)
  - 없으면 처음 골든을 만드는 작업에서 함께 만든다
- 골든 파일은 커밋해서 다음 리팩토링의 기준으로 다시 쓴다
- `setUpAll(loadAppFonts)`로 앱 폰트를 읽고, 화면 크기를 고정한다
- 페이지 단위 골든은 `ProviderScope(overrides: [...])`로 fake 데이터를 넣는다. 덮는 규칙은 "1. 유닛 테스트 > VM"과 같다. 네이티브 지도·웹뷰처럼 테스트에서 그려지지 않는 위젯은 대상에서 뺀다
- **골든은 macOS에서만 만들고 비교한다.** OS·Flutter 버전·폰트 렌더링이 다르면 픽셀이 달라져 실패한다. Flutter 버전을 올린 뒤에는 기준을 다시 만들지 사용자에게 묻는다
- 기준 저장: `flutter test --update-goldens <파일>` / 비교: `flutter test <파일>`
  - **비교에서 실패했을 때 `--update-goldens`로 덮어쓰지 않는다.** 실패 시 생기는 `test/goldens/failures/` 폴더의 diff 이미지로 원인을 찾고 사용자에게 알린다
  - `failures/` 폴더는 커밋하지 않는다

## 5. 화면 기록 (스크린샷·영상)
실제 앱을 띄워 상태별 화면을 기록한다. `task-feature` 2-4, `task-refactor` 4-2·4-3, `task-perf` 3-2·3-5에서 쓴다.

- **지금 작업 중인 컴퓨터에서 실행할 수 있는 환경만 기록한다.** 실행할 수 없는 플랫폼은 기록하지 않고, 사용자에게 "이 플랫폼은 확인하지 못함"이라고 알린다
- 시작 전에 OS를 확인하고 기록할 대상을 사용자에게 알린다 (`uname -s`: `Darwin` = macOS, Windows에서는 PowerShell `$env:OS`)

| 작업 컴퓨터 | 기록 대상 | 기록하지 않음 |
|---|---|---|
| macOS | macOS 앱, iOS 시뮬레이터, Android 에뮬레이터 | Windows |
| Windows | Windows 앱, Android 에뮬레이터 (설치돼 있을 때) | macOS, iOS |

- 위치·이름
  - 스크린샷: `test/screenshots/`, 영상: `test/recordings/` (gitignore 대상, PR 전 삭제)
  - 이름: `<yyyyMMdd>_<브랜치명>_<페이지명>_<상태값>_<플랫폼>.<확장자>` — 브랜치명의 `/`는 `-`로 바꿈, 플랫폼은 `ios`·`android`·`macos`·`windows`
  - 예: `20261130_feature-photo-viewer_property_detail_loaded_ios.png`
  - 리팩토링 비교 영상은 상태값 자리에 `before`·`after`를 쓴다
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
  - 영상: `adb shell screenrecord /sdcard/<이름>.mp4` (최대 3분, 끝낼 때 Ctrl+C) → `adb pull /sdcard/<이름>.mp4 test/recordings/` → `adb shell rm /sdcard/<이름>.mp4`
