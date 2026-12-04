---
paths:
  - "lib/features/**"
  - "lib/components/**"
  - "lib/core/router/**"
---

# UI 작업 패턴

새 화면을 만들 때 이 문서를 먼저 확인합니다. 색은 hex가 아니라 `lib/components/color.dart`의 토큰 이름으로 적습니다.

## 0. 기본 원칙

### 위젯
- 기본은 `StatelessWidget`, 상태가 필요하면 `ConsumerWidget`을 쓴다
- `StatefulWidget` + `setState`는 순수 UI 로컬 상태(애니메이션, 포커스, 컨트롤러)에만 쓴다
- 위젯 파일 하나에 public 위젯 하나를 원칙으로 한다

### 상태관리 (Riverpod)
- 비즈니스 로직은 반드시 Provider 안에 둔다 (위젯에 직접 쓰지 않음)
- `ref.watch`는 빌드(렌더링)에, `ref.read`는 이벤트 핸들러에, `ref.listen`은 네비게이션·스낵바·다이얼로그 같은 1회성 부수효과에 쓴다
- 전역 상태는 `NotifierProvider` / `AsyncNotifierProvider`를 우선한다

### 라우팅 (go_router)
- `build_runner` + `go_router_builder`(`GoRouteData`/`@TypedGoRoute`) 기반 typed route로 전체 라우트를 통일한다 (`lib/core/router/app_router.dart` + 생성된 `app_router.g.dart`). 문자열 기반 `GoRoute`/`context.push('/path')`는 쓰지 않는다
- 새 라우트도 `GoRouteData` 서브클래스 + `@TypedGoRoute`로 정의하고 `dart run build_runner build --delete-conflicting-outputs`로 코드를 생성한다
- id 같은 리소스 식별자는 path parameter로 넘긴다. `extra`는 이미 메모리에 있는 객체를 재직렬화 없이 그대로 넘길 때만 쓴다
- 네비게이션 실행 위치와 이벤트 처리는 5장

## 1. 화면 파일 구성

```
lib/features/<기능>/
  viewmodel/<기능>_vm.dart                            # Notifier + Action
  presentation/
    view_state/<기능>_view_state.dart                 # 화면이 그리는 값
    screens/<기능>_screen.dart                        # 화면 (public 위젯 하나)
```

- 여러 화면(라우트)으로 이어지는 흐름은 `<기능>/` 아래를 **단계별 폴더**로 나누고, 각 단계 폴더 안을 위 구성(`viewmodel/`, `presentation/view_state/`, `presentation/screens/`)으로 나눕니다
  - 각 단계의 VM·ViewState·화면과 그 단계에서만 쓰는 하위 위젯은 `<기능>/<단계>/`에 둡니다
  - 흐름의 첫 화면은 `<기능>/` 바로 아래 구성에 둘 수 있습니다 (`apply_property`). 이때 VM·ViewState 이름은 `<기능>_vm`·`<기능>_view_state`
  - 같은 화면을 데스크톱·모바일로 나눠 그리면 `<기능>_desktop_screen`·`<기능>_mobile_screen`(content·title도 같은 접두어)으로 두고, 둘이 함께 쓰는 content·그룹과 함께 `<기능>/presentation/screens/`에 둡니다
  - 단계 폴더 안 파일 이름은 `<기능>_<단계>_*`입니다

```
lib/features/apply_property/
  viewmodel/apply_property_vm.dart            # 첫 화면(거래·건물·금액) VM
  presentation/
    view_state/apply_property_view_state.dart
    screens/
      apply_property_desktop_screen.dart      # 데스크톱 화면 (라우트가 isDesktop으로 고름)
      apply_property_desktop_content.dart
      apply_property_desktop_title.dart
      apply_property_mobile_screen.dart       # 모바일 화면
      apply_property_mobile_content.dart
      apply_property_content.dart             # 데스크톱·모바일 공통 폼
      apply_property_transaction.dart         # 그룹
      apply_property_building.dart
      apply_property_price.dart
  address/
    viewmodel/apply_property_address_vm.dart
    presentation/
      view_state/apply_property_address_view_state.dart
      screens/
        apply_property_address_screen.dart
        apply_property_address_content.dart
        apply_property_address_input.dart     # address 단계 전용 위젯
        apply_property_address_detail.dart
  owner/ ...                                  # address/와 같은 구성
  extra/ ...

lib/features/edit_property/                   # 모든 단계를 폴더로 나눈 예
  basic/                                      # edit_property_basic_vm·_view_state·_screen …
  address/                                    # edit_property_address_vm·_view_state·_screen …
```

- 여러 기능이 같이 쓰는 화면 조각(필터·검색)은 별도 기능 폴더로 두고, 상태를 쓰는 기능 VM이 들고 있으면 `viewmodel/` 없이 `presentation/`만 둡니다 (`property_filter/`, `property_search/`)
- 화면은 `<화면>_screen.dart`(틀)와 `<화면>_content.dart`(내부 영역)로 나눕니다
  - screen에는 아래만 둡니다
    - 오버레이 UI (검색 오버레이, 떠 있는 버튼, dim 로딩, 팝업)
    - 상단 네비게이션 (`AppScaffold` 타이틀, `AppBndNormal`·`AppBndSearch` 배너)
    - 고정 하단 버튼 (금액 키패드 포함)
    - 스크롤 영역 (`AppKeyboardScrollView`·`SingleChildScrollView`): screen이 감싸고 content는 그 안의 `Column`이 됩니다. 그래서 `_focusedKey`·FocusNode·controller도 screen에 두고 content에는 파라미터·콜백으로 넘깁니다
    - VM 구독·이벤트 처리, 데스크톱 `DesktopSplitView` 틀과 side 패널
  - 상태·단계마다 스크롤·하단 버튼이 다르면 screen에서 상태를 switch해 필요한 상태에만 감쌉니다 (가운데 정렬 화면이 스크롤에 들어가지 않게)
  - 나머지 내부 영역은 모두 content로 옮기고, screen은 content만 씁니다
- content 안의 **그룹**은 `<화면>_<요소명>.dart`로 나누고 content가 순서대로 묶습니다
  - 그룹: content 페이지 `Column`에서 `spacing: 40`으로 나열된 각 요소
  - 여러 위젯을 조합한 요소(`Column`·`Row`·private build 메서드)만 파일로 나눕니다
  - 컴포넌트 하나나 텍스트 하나인 요소(`AppTextField`, `FillButton`, `ImageButton`, 제목 `Padding` + `header1`)는 content에 둡니다
  - 이미 그룹 파일인 위젯 안의 `spacing: 40`은 다시 나누지 않습니다
  - 그룹 파일끼리 같이 쓰는 작은 헬퍼(`_chip` 등)는 각 파일에 private으로 둡니다. 파일 안에서 한 번만 쓰는 묶음(`_group` 등)은 헬퍼로 빼지 않고 `build`에 바로 씁니다
- 단계·상태에 따라 바뀌는 본문은 content 한 파일에서 switch합니다. 단계·상태별 위젯 파일(`_input`, `_loading` 등)이 있으면 그 안은 다시 나누지 않습니다
- content와 그룹 파일은 같은 `screens/` 폴더에 둡니다 (단계별 폴더가 있으면 그 단계의 `screens/`)

```
address/presentation/screens/
  apply_property_address_screen.dart    # 앱바·하단 버튼·detail 단계 스크롤 + content 사용
  apply_property_address_content.dart   # 단계 switch
  apply_property_address_input.dart     # 단계: 주소 입력
  apply_property_address_detail.dart    # 단계: 상세 주소

extra/presentation/screens/
  apply_property_extra_screen.dart      # 앱바·저장 버튼·스크롤·메모 controller
  apply_property_extra_content.dart     # 제목 + 그룹 + 메모 입력
  apply_property_extra_options.dart     # 그룹: 보증보험·융자·주차
  apply_property_extra_move_in_date.dart
  apply_property_extra_room_count.dart
  apply_property_extra_furniture.dart
```

- 새 화면을 추가할 때 체크리스트
  1. view_state / vm / screen 3개 파일 생성
  2. `lib/core/router/app_router.dart`에 `@TypedGoRoute` + `GoRouteData` 서브클래스 추가
  3. `dart run build_runner build --delete-conflicting-outputs`
  4. 이전 화면 VM에서 `XxxRoute().location`을 `navigateTo`로 세팅 (5장 참고)
  5. `flutter analyze` + `flutter build bundle --debug`

## 2. 컴포넌트 사용 규칙

- **새 공용 위젯을 만들기 전에 `lib/components/widgets`의 기존 컴포넌트를 먼저 찾는다.** 패딩·색이 조금 달라도 새 컴포넌트를 만들지 않는다.
- 공용 컴포넌트는 `XxxViewState`(표시값) + 콜백으로 만든다. 라벨 이름은 `text`.
- 공용 컴포넌트는 디자인만 알고 도메인(전화번호 규칙 등)을 모른다. 포맷 같은 규칙은 컴포넌트 밖에 둔다.

| 용도 | 컴포넌트 | 메모 |
|---|---|---|
| 선택 버튼(거래 유형) | `OutlineButton(size: large)` | 높이 46. 선택 시 `primary`(월세) / `secondary`(전세) / `tertiary`(매매), 미선택 `gray`. 타입은 `type.buttonType` |
| 선택 버튼(건물 유형) | `FillButton(size: medium)` | 높이 46. 선택 `light`, 미선택 `gray` |
| 하단 버튼 | `FillButton(size: large)` | 높이 50 |
| 보조 작은 버튼 | `OutlineButton(type: gray, size: small)` | 높이 30. 가로로 늘어나지 않게 `IntrinsicWidth`로 감쌈 |
| 거래 유형 표시 | `LineTag` | 타입은 `type.tagType` |
| 텍스트 입력 | `AppTextField` | viewState에 `title`, `placeholder`, `keyboardType` |
| 금액 입력 | `PriceField` + `PriceKeypad` | 시스템 키보드·슬라이더 대신 사용 |
| 금액 슬라이더 | `AppSlider` | 필터 패널에서만 사용. VM과 양방향 동기화 필요 |
| 탭 가능한 영역 | `Pressable` | 눌림 효과 포함 |
| 아이콘 + 글자 버튼 | `IconButton` | SVG 아이콘, `iconColor`로 색 지정 |
| 이미지 + 글자 버튼 | `ImageButton` | 색을 바꾸지 않는 이미지 아이콘 (홈) |
| 정보 표시 태그 | `GrayTag` | 크기는 `GrayTagSize` |
| 켜고 끄는 필터 태그 | `IconTag` | `IconTagStatus.on/off` (매물 목록) |
| 숫자·짧은 값 입력 (제목·테두리 없음) | `BasicTextField` | `style`·`textAlign` 직접 지정. 제목 있는 입력은 `AppTextField` |
| 체크 표시 선택 | `AppToggleCheck` | 매물 등록·수정 옵션 |
| 체크박스 / 라디오 | `AppCheckbox` / `AppRadio` | status + `text` |
| 켜기·끄기 스위치 | `AppToggleSwitch` | |
| 목록에서 하나 고르기 | `AppDropdown` (펼침) / `AppBottomSheet` (모바일 시트) | `items` + `selectedIndex` |
| 확인·취소 팝업 | `AppAlertDialog` | `primaryText`, 취소 있으면 `secondaryText` |
| 짧은 알림 | `AppToast` | 종류는 `AppToastType` |
| 말풍선 안내 | `AppTooltip` | 방향은 `AppTooltipDirection` |
| 로딩 | `AppLoadingSpinner` | |
| 사진 넘겨 보기 | `AppImagePage` + `AppIndicator` | 사진 크게 보기 포함 |
| 구분선 | `AppDivider` | |
| 점·원 | `Circle` | 지도 핀·상태 표시 |
| 상단바 | `AppBndNormal` / `AppBndSearch` | 일반 / 검색창 포함 (`AppBndSearchStatus`) |
| 화면 기본 틀 | `AppScaffold` | 바깥 탭 시 키보드·키패드 닫힘 |
| 키보드에 가리지 않는 스크롤 | `AppKeyboardScrollView` | 입력 화면 본문 |
| 데스크톱 2열 | `DesktopSplitView` | 경계선 드래그로 너비 조절 |
| 모바일 하단 탭 / 데스크톱 탭 | `Tabbar` / `DesktopTabbar` | `MainShell`에서만 사용 |
| 지도 | `NativeMap` (iOS·Android) / `MacMap` / `WindowsMap` | 플랫폼별로 골라 씀, 값은 `NaverMapViewState` |

- 표에 없는 위젯이 필요하면 `lib/components/`에서 먼저 찾고, 맞는 게 없거나 후보가 여럿이면 새로 만들지 말고 사용자에게 묻는다.

## 3. 화면 내부 위젯 작성법

- 하위 UI는 별도 위젯 클래스를 만들지 않고 화면 클래스 안의 `Widget _xxx()` 메서드로 쪼갠다 (`PropertyDetailScreen`의 `_address()`, `_priceInfo()` 스타일).
- 메서드에 필요한 값은 **파라미터로 넘긴다**: `_address(context, ref, data, isMapVisible)`. `ConsumerWidget`은 불변 객체이고 `context`·`ref`는 그 `build()` 동안만 유효해서 인스턴스에 저장하지 않는다. 오래 붙잡은 `BuildContext`는 메모리 누수와 오래된 참조 버그의 원인이다.
- 컨트롤러·포커스 같은 UI 로컬 객체는 `StatefulWidget`에서 `initState`/`late final`로 만들고 `dispose()`에서 정리한다.

```
SwiftUI                               Flutter
var body: some View {                 Widget build(BuildContext context, WidgetRef ref) {
  header(title)  // 값을 전달            return _header(context, ref, data);
}                                     }
func header(_ t: String) -> some View Widget _header(BuildContext c, WidgetRef ref, Data data)
```

## 4. 상태·VM 패턴

### ViewState

- `presentation/*_view_state.dart`에 수기로 작성한 불변 클래스 + `copyWith` (freezed 사용 안 함)
- 리셋이 필요한 nullable 필드는 `T? Function()?`로 받는다: `copyWith(selected: () => null)`
- 초기값은 `factory ViewState.initial()`, 파생값은 getter (`isCompleted`, `midPrice`, `isMapVisible`)

### VM Action 작성 규칙

1. 상태를 바꾸는 진입점은 `void action(XxxAction action)` 하나이고 `switch`로 분기한다.
2. Action 하위 클래스는 **private**(`_Search`, `_Select` …)로 VM 파일 안에 둔다.
3. `sealed` 기반 클래스의 **`const factory` 생성자로 노출**한다. 다른 파일에서 하위 클래스를 직접 만들 수 없다.
4. factory 이름 규칙은 `.claude/rules/dart-style.md`의 "파일 / 네이밍"을 따른다 (간결한 동사원형).
5. **Screen에서 ViewModel을 호출할 때는 무조건 `~Action`을 통해 호출한다.** VM의 개별 public 메서드(`changeName()` 등)를 화면이 직접 호출하지 않는다. `navigate()`도 예외 없이 Action으로 호출하는 것이 규칙이다.
6. 값이 없는 액션은 `const XxxAction.next()`로 호출한다.
7. `action()`은 화면(사용자 입력)에서 VM으로 들어오는 진입점이다. VM 안에서 자기 메서드를 부르거나 다른 VM의 메서드를 부를 때(예: `EditPropertyAddressVM`이 `EditPropertyVM.saveAddress()`의 결과를 받음)는 Action 없이 직접 호출한다.
8. 네비게이션은 `XxxAction.navigate([String? path])` 하나로 처리한다. `null`이면 이동을 소비(리셋)하고, 경로가 있으면 그 경로로 이동한다.

```dart
// VM 파일
sealed class ApplyPropertyAddressAction {
  const ApplyPropertyAddressAction();

  const factory ApplyPropertyAddressAction.search(String query) = _Search;
  const factory ApplyPropertyAddressAction.select(AddressResultViewState address) = _Select;
  const factory ApplyPropertyAddressAction.next() = _Next;
}

class _Search extends ApplyPropertyAddressAction {
  final String query;

  const _Search(this.query);
}

class ApplyPropertyAddressVM extends Notifier<ApplyPropertyAddressViewState> {
  void action(ApplyPropertyAddressAction action) {
    switch (action) {
      case _Search(:final query):
        state = ...;
      case _Select(:final address):
        state = ...;
      case _Next():
        ...
    }
  }
}

// 화면 파일
onChanged: (query) => viewModel.action(ApplyPropertyAddressAction.search(query)),
onTap: () => viewModel.action(const ApplyPropertyAddressAction.next()),
```

```
Swift                                          Dart
enum AddressAction {                           sealed class AddressAction {
  case search(String)                            const factory AddressAction.search(String query) = _Search;
  case select(AddressResult)                     const factory AddressAction.select(AddressResult a) = _Select;
  case next                                      const factory AddressAction.next() = _Next;
}                                              }
vm.action(.search(query))                      vm.action(AddressAction.search(query))
// Dart 3.10 dot shorthand(.search(query))는 pubspec이 sdk ^3.9.2 라서 사용하지 않음
```

나쁜 예 → 좋은 예

```dart
viewModel.changeName(name);                                  // ✗ 개별 메서드 직접 호출
viewModel.action(ChangeName(name));                          // ✗ 전역 public 하위 클래스
viewModel.action(ApplyPropertyOwnerAction.changeName(name)); // ✓
```

### VM의 UseCase 사용

- VM이 쓰는 UseCase는 클래스 맨 위(`build()` 위, 생성자가 있으면 그 아래)에 `late final` 필드로 선언한다: `late final PropertyUseCase _propertyUseCase = ref.read(propertyUseCaseProvider);`
- 메서드 안에서 `ref.read(xxxUseCaseProvider)`를 매번 부르지 않고 필드를 호출한다 (`splash_vm.dart` 참고)
- UseCase가 없는 의존성(`imageStorageProvider`, `locationRepositoryProvider`, `appSettingsRepositoryProvider`)도 같은 방식으로 필드에 둔다
- 저장소 provider(`propertyRepositoryProvider` 등)는 `@visibleForTesting`이라 VM·화면에서 쓰면 analyze가 실패한다. 테스트의 `overrideWithValue`에서만 쓴다
- provider는 `lib/core/di/`에 기능별 `part` 파일(`property_providers.dart` 등)로 나누고, `providers.dart` 하나만 import한다

### 앱 전역 UI 상태 (AppState)

- 여러 화면이 함께 쓰는 UI 상태(데스크톱 사이드 너비 등)는 `lib/core/shared/app_state.dart`의 `AppState` 필드로 추가한다. 값마다 provider·VM을 따로 만들지 않는다
- 화면은 `appStateProvider.select((state) => state.필드)`로 필요한 값만 보고, `AppStateAction`으로 바꾼다 (`AppStateAction.windowSideWidth(width)`)
- 앱 시작 때 불러온 초기값은 `main()`에서 `initialAppStateProvider`를 override해서 넣는다
- `AppManager`에는 Riverpod 밖에서 써야 하는 값(`mapImagesReady` 등)만 둔다

## 5. 네비게이션 · 일회성 이벤트

- 화면 이동 실행(`context.push`/`pop`/`go`)은 항상 View에서 한다. VM은 라우터를 호출하지 않는다.
- 비즈니스 결과로 이동할 때: VM이 ViewState의 `navigateTo`에 `XxxRoute().location`을 세팅 → 화면이 `ref.handleEvent`로 감지해 이동 → 소비(`navigate()`)로 리셋.
- 이벤트 필드는 소비 후 반드시 리셋한다. 값 동등성을 쓰는 상태에서 같은 이벤트가 연달아 와도 다시 감지되게 하기 위해서다.
- 탭 전환·탭 루트 복귀처럼 화면 구조에 종속된 네비게이션은 View에 남긴다. 이 패턴은 비즈니스 로직이 정하는 이동에만 쓴다.
- 경로 문자열 리터럴은 쓰지 않는다 (`const ApplyPropertyOwnerRoute().location`).
- 토스트처럼 **다른 화면에서 온 일회성 이벤트**는 ViewState에 섞지 않고 이벤트 전용 VM(`PropertyListEventVM`)에 둔다.
- 감지·소비·처리 보일러플레이트는 `lib/shared/extensions/widget_ref_extension.dart`의 `ref.handleEvent`를 쓴다. `build()` 안에서 호출하고, 처음부터 세팅돼 있던 이벤트도 처리하며 처리는 한 프레임 뒤에 일어난다.

```dart
ref.handleEvent(
  applyPropertyOwnerVMProvider.select((state) => state.navigateTo),
  consume: () => viewModel.action(const ApplyPropertyOwnerAction.navigate()),
  onEvent: (location) => context.push(location),
);

ref.handleEvent(
  propertyListEventVMProvider.select((state) => state.registerId),
  consume: () => eventVM.action(const PropertyListEventAction.clearRegistration()),
  onEvent: (registerId) => showAppToast(context, const AppToastViewState(...), onTap: () => ...),
);
```

## 6. 작업·검증 체크리스트

- 구현 전에 계획을 세우고 승인받는다. 새 패키지, 기존 파일 구조를 크게 바꾸는 리팩터링은 먼저 묻는다.
- 요청하지 않은 기능 추가·리팩터링 금지. `// TODO`로 마무리하지 않는다.
- 검증: `flutter analyze`(필수) + `flutter build bundle --debug`(Dart 컴파일 확인). `task-feature`(2. 기능 추가 및 수정) 흐름에서는 AI가 먼저 확인하고(2-2는 목업으로 그린 PNG, 2-4는 실제 앱 스크린샷·영상. `.claude/rules/testing.md`의 "4. 상태별 화면 테스트"·"6. 화면 기록"), 최종 화면 동작 확인은 사용자가 한다.
- 일괄 치환에는 macOS `sed`가 `\b`(단어 경계)를 지원하지 않으므로 Python이나 `grep -E`를 쓰고, 치환 뒤에는 `grep`으로 잔여 여부를 확인한다.
- 라우트 수정 후에는 build_runner를 실행한다.
