---
paths:
  - "lib/**/*.dart"
  - "test/**/*.dart"
  - "tool/**/*.dart"
---

# Dart 코딩 규칙

## 파일 / 네이밍
- 파일명: `snake_case.dart`
- 클래스명: `PascalCase`
- 변수·함수명: `camelCase`
- 상수: `camelCase` (Dart 관례 따름, `SCREAMING_SNAKE` 사용 안 함)
- bool 변수·필드·getter: `is~`로 통일 (`can~`·`has~`·`should~` 대신)
  - 예: `canResize` → `isResizable`, `isVisible`, `isCompleted`
- VM Action factory 이름
  - 동작: 간결한 동사원형, 필요하면 동사원형 + 명사
    - 예: `search`, `select`, `next`, `reset`, `addImages`
    - 명사형·진행형 금지 (`filtering` → `filter`)
  - ViewState 값 하나를 바꾸는 Action: 바꾸는 값 이름만 쓰고 `select`·`change`·`toggle` 접두어를 붙이지 않음
    - 예: `changePrice` → `price`, `selectTransactionType` → `transactionType`, `toggleFurniture` → `furniture`
    - private 하위 클래스도 같게 씀 (`_Price`, `_TransactionType`)
  - Action 구조(sealed·private 하위 클래스·factory)는 `.claude/rules/ui-patterns.md` 4장

## 상수·변수 위치
- 클래스 안 **두 곳 이상의 메서드에서 함께 쓰는 값만** 클래스 필드(`static const`/`static final` 등)로 꺼냄
- 한 메서드에서만 쓰는 값(정규식, 코드 집합, 메시지 등)은 그 메서드의 지역변수로 작성
  - 예: `_filterKeyword`에서만 쓰는 `RegExp` → 함수 안 `final blockedCharacters`, `search()`·`_handleError()`가 함께 쓰는 `_emptyPage` → 클래스 필드

## if문
- 본문이 문장 하나면 한 줄로 쓰고 중괄호는 유지 (`if (x) return;`처럼 중괄호 생략 금지)
  - 줄이 길어져도 한 줄 유지
- 본문이 두 문장 이상이면 여러 줄로 작성
- 한 줄 if 앞뒤에는 빈 줄을 둬서 다른 로직과 구분
  - 연속된 guard는 빈 줄 없이 묶음, 블록 마지막 줄이면 뒤 빈 줄 생략
- `dart format`은 한 줄 블록을 여러 줄로 펼치므로 파일 전체에 실행하지 않음

```dart
final keyword = _filterKeyword(query);

if (keyword.isEmpty) { return _emptyPage; }

final response = await _jusoApi.search(keyword: keyword, page: page);

if (!response.isOk) { throw ApiException.badRequest(response.errorMessage); }
if (response.addresses.isEmpty) { return null; }

return ...;
```

## 개행
- switch문(`case X:` 형태)은 case 블록 사이마다 빈 줄을 둠
  - `case A:` 바로 아래 `case B:`가 붙는 fall-through 묶음, `switch (...) {` 바로 다음 첫 case는 예외
  - switch 식(`=>` 화살표 형태)은 해당 없음
- 지역 변수 선언 뒤 다른 코드가 오기 전에 빈 줄을 둠
  - 연속된 선언은 빈 줄 없이 한 묶음 (`final address` / `final latitude` / `final longitude`)
  - 블록 마지막(`}` 바로 앞)이면 생략

```dart
switch (action) {
  case _Furniture(:final option):
    final options = {...state.furnitureOptions};

    if (!options.remove(option)) { options.add(option); }

    state = state.copyWith(furnitureOptions: options);

  case _Save():
    final mockPropertyId = ref.read(propertyListVMProvider).items.length;

    ref.read(propertyListEventVMProvider.notifier).action(PropertyListEventAction.register(mockPropertyId));
    state = state.copyWith(navigateTo: () => const PropertyListRoute().location);

  case _PopNavigation():
    state = state.copyWith(navigateTo: () => null);
}
```

## 주석
- AI는 코드를 작성·수정할 때 주석을 새로 쓰지 않음 (`//`·`///` 모두). 의미는 이름으로 드러냄
- 필요한 설명(외부 API 오류 코드, 매직 넘버, 구현 방식 등)은 주석 대신 답변으로 함
- 예외: 동작에 필요한 지시문만 허용 (`// ignore: <린트>`, `// ignore_for_file: <린트>`)
- 사용자가 쓴 기존 주석은 지우거나 고치지 않고 그대로 둠 (사용자가 요청할 때만 수정)

## 디버그 로그
- 로그가 필요한 클래스(예: `GeocodeApi`)에서 `debugPrint('[태그] ...')`를 직접 호출하고 `if (kDebugMode)`로 감쌈
  - `debugPrint`는 릴리즈 빌드에서도 출력되므로 `kDebugMode` 가드 필수
  - 태그는 대문자 (예: `[API]`, `[PERF]`, `[UPDATE]`)
- dio `LogInterceptor`, 로그 함수 주입 파라미터, 별도 로거 클래스는 만들지 않음

```dart
if (kDebugMode) { debugPrint('[API] geocode: $query'); }
```

