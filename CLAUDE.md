# Vine Butler — Claude Code 가이드

## 프로젝트 개요

- **앱 설명**
공인중개사를 위한 부동산 매물을 저장하고 원하는 조건대로 필터를 걸어 검색할 수 있는 어플리케이션.
전세 / 월세 / 매매 타입으로 구분하여 관리함.
지도 SDK를 연동하여 매물 주소와 연동되어 지도로 표시 가능하도록 함.
추후 백엔드를 연동할 경우 네이버 부동산에서 검색한 내용을 크롤링한 데이터도 표기 가능하도록 할 예정.

- **앱 이름**: 넝쿨집사 (번들 ID / 패키지명 `com.atenb.vinebutler`)
- **타겟 플랫폼**: iOS(iPhone 전용) / macOS / Windows / Android
- **최소 지원 버전**: iOS 15.0 / macOS 12.0 / Windows 10 / Android 7.0 (API 24, Flutter 기본값)
- **현재 버전**: 1.3.0+11 (스토어 업로드마다 빌드번호 증가)
- **현재 상태**: iOS 1.1.0 App Store 출시 / Android 1.1.0 비공개 테스트 중 / Windows·macOS 1.2.0 배포 준비

## 기술 스택

| 역할 | 라이브러리 | 버전 |
|---|---|---|
| 상태관리 | flutter_riverpod | ^3.2.1 |
| 라우터 | go_router + go_router_builder (typed route) | ^18.0.1 |
| 로컬 DB | drift + drift_flutter (SQLite), drift_dev (dev) | ^2.35.2 / ^0.3.1 / ^2.35.1 |
| UUID 생성 | uuid | ^4.6.0 |
| 도메인 모델 | freezed_annotation, freezed (dev) | ^3.1.0 / ^4.0.2 |
| 네트워크 | dio | ^5.11.1 |
| 지도 | flutter_naver_map (iOS/Android), webview_flutter (macOS), webview_windows (Windows) | ^1.4.4 / ^4.14.1 / ^0.4.0 |
| 사진 첨부·저장 | image_picker, path_provider | ^1.2.4 / ^2.1.6 |
| 아이콘 | flutter_svg | ^2.3.0 |
| 위치 | geolocator | ^14.1.2 |
| 데스크톱 창 | window_manager (velopack_flutter와 hooks 버전 충돌로 0.5 사용) | ^0.5.2 |
| 설정 저장 | shared_preferences | ^2.5.6 |
| 자동 업데이트 (Windows) | velopack_flutter (빌드 시 Rust 필요, macOS 빌드 포함) | ^0.3.3 |
| 외부 API | 도로명주소 API(주소 검색), 네이버 Geocode API(좌표 변환) | — |
| 백엔드 | [추후 연동] | — |

Dart SDK: `^3.9.2`

## 아키텍처 전략

클린 아키텍처를 단계적으로 도입합니다:

- **1단계 (현재)**: 구현체와 프로토콜 분리, Repository / UseCase 레이어 도입 (모듈화, 중앙제어 X)
- **2단계**: 중앙 제어 로직 추가
- **3단계**: 모듈화 및 의존성 관리 고도화

## 로드맵

- 1.0.0: 1~5단계(UI 컴포넌트, 뼈대 레이아웃, 세부 페이지, 로컬 저장, 지도 SDK) 완료, 6단계(스토어 배포)
- 1.1.0: 금액 입력 컴포넌트·키보드, 사진 크게 보기, 지도 현재 위치 기준 표시·화면 범위 안 매물만 zoom별 최대 개수로 표시
- 1.2.0: 데스크톱 UI, Windows 자동 업데이트, Windows·macOS 배포
- 1.3.0: 리팩터링·UI 개선 (전체 플랫폼)
- 2.0.0: 회원가입·로그인(관리자 권한), 기존 AI 블로그 글쓰기를 서버 API로 전환 (Windows·Android 비공개 테스터 배포)
- 2.1.0: 사진·녹음 파일 AI 매물 등록(데스크톱만·우선 Windows), 백엔드 CRUD, 로컬 데이터 동기화 (스토어·일반 배포 없이 내부 기능으로만)
- 2.2.0: 인앱결제, 개인정보·스토어, 1.3.0에서 넘어온 리팩터링·자잘한 항목
- 2.3.0: 2.0.0·2.1.0 AI 기능 모바일 적용
- 2.4.0: 마스터 권한용 크롤링 데이터 표기
- 버전별 상세 할 일은 `docs/roadmap/v<버전>.md`, 동기화 설계(`syncedAt`, UUID upsert, 충돌 처리)는 `docs/roadmap/v2.1.0.md` 참고

## 프로젝트 구조

Repository Pattern + MVVM 기반. 1단계에서는 모듈화 없이 단순한 구조로 유지.

```
lib/
  main.dart
  core/
    router/              # go_router 설정
    di/                  # Riverpod provider (DB, Repository 구현체를 인터페이스 타입으로 노출)
    network/             # dio 인스턴스, 인터셉터, API 키(api_env)
    shared/              # 앱 전체 싱글톤 상태 (AppManager)
  domain/                # 순수 Dart (Drift/Flutter 의존 금지)
    model/               # 도메인 모델(Freezed)
    exception/           # 도메인 예외 (ApiException, 권한 거부 등)
    repository/          # Repository 인터페이스
    usecase/             # UseCase
  data/
    local/
      app_database.dart  # Drift DB
      tables/            # Drift 테이블 정의
    remote/              # 외부 API (juso: 도로명주소, naver: Geocode) + dto
    storage/             # 이미지 파일 저장 구현체
    mapper/              # Drift Row / DTO / DioException <-> 도메인 모델
    repository/          # Repository 구현체
  features/
    apply_property/ edit_property/ find_property/ home/ map/ property_detail/ property_list/ property_filter/ property_search/ property_write/ splash/
      viewmodel/         # <기능>_vm.dart (Notifier + Action)
      presentation/      # view_state/, screens/ (domain 인터페이스만 참조)
      <단계>/            # 여러 화면으로 이어지는 흐름은 단계별로 같은 구성 (.claude/rules/ui-patterns.md 1장)
  components/            # 디자인 토큰(color/font/image), MainShell, 반응형 유틸
    widgets/             # 공통 재사용 위젯
  shared/
    extensions/          # 가격·전화번호·매물 유형 등 확장
    utils/               # 유틸 함수 (주소·면적·날짜 포맷터 등)
tool/
  build.dart             # 스토어 업로드용 빌드 스크립트
docs/
  adr/                   # 결정 기록 (MADR 형식, 작성 규칙은 docs/adr/README.md)
  roadmap/               # 버전별 할 일 체크리스트 (v<버전>.md)
```

### 레이어 의존성 규칙
- `presentation` → `domain` (인터페이스만 참조, 구현체 직접 참조 금지)
- `data` → `domain` (인터페이스를 구현)
- `presentation`이 `data`를 직접 참조하는 것 금지

### Repository 전환 전략
현재는 로컬 DB만 구현. 백엔드 연동 시 구현체만 수정하여 로컬/원격 전환 또는 동기화 로직 추가.

## 주요 명령어

```bash
# 앱 실행
flutter run

# 특정 디바이스 지정 실행
flutter run -d [device-id]

# API 키 주입 실행 (env.json에 NAVER_MAPS_CLIENT_ID / NAVER_MAPS_CLIENT_SECRET / JUSO_CONFM_KEY / SUPPORT_EMAIL 작성, Windows 빌드는 WINDOWS_UPDATE_URL도 필요, env.json은 gitignore)
flutter run --dart-define-from-file=env.json

# 개발 실행은 VS Code 실행(F5) 사용 — .vscode/launch.json에 --dart-define-from-file=env.json 포함

# 스토어 업로드용 빌드 스크립트 (env.json 필수 키 검사 후 --dart-define-from-file 자동 추가, Windows 포함)
dart run tool/build.dart ipa   # iOS .ipa
dart run tool/build.dart aab   # Android .aab (key.properties 없으면 중단)
dart run tool/build.dart apk   # Android 직접 설치용 .apk (key.properties 없으면 중단)
dart run tool/build.dart windows   # Windows Setup.exe·업데이트 파일 (Windows에서만, Rust·.NET SDK·vpk 필요)
dart run tool/build.dart windows --upload   # 위 빌드 + S3에서 이전 버전 받기·업로드 (환경 변수 VPK_BUCKET·VPK_KEY_ID·VPK_SECRET 필요)

# worktree에서 빌드한 Xcode DerivedData 정리 (목록만 출력, --delete로 삭제, 절차는 task-release 5-6)
dart run tool/clean_worktree_build.dart [worktree 이름...] [--delete]

# Windows 릴리스 (GitHub Actions에서 빌드·S3 업로드, Setup.exe는 Actions 산출물로 1일 보관, 키는 저장소 Secrets)
git tag windows/v1.2.5 && git push origin windows/v1.2.5

# 릴리즈 빌드 확인
flutter build apk --release
flutter build ios --release

# 테스트
flutter test
flutter test test/features/[기능명]/

# 정적 분석 (커밋 전 필수)
flutter analyze

# 의존성
flutter pub get
flutter pub upgrade

# 라우트 코드 생성 (app_router.dart 수정 후 실행)
dart run build_runner build --delete-conflicting-outputs

# PR CI (.github/workflows/pr_check.yml): main 대상 PR마다 analyze·test·생성 파일 최신 여부 검사 (생성 파일 바꾸면 build_runner 결과도 커밋)
```

## 코딩 규칙

Dart 코드를 작성·수정하기 전에 아래 문서를 확인할 것 (해당 경로 파일을 다룰 때 자동 로드되지만, 새 파일만 만들 때는 직접 읽기)
- `.claude/rules/dart-style.md`: 파일/네이밍, 상수·변수 위치, if문, 개행, 주석(작성 금지), 디버그 로그
- `.claude/rules/ui-patterns.md`: 위젯·상태관리(Riverpod)·라우팅(go_router) 원칙과 UI 작업 패턴 (화면 파일 구성, 컴포넌트, VM Action, 네비게이션)
- `.claude/rules/git.md`: 모든 작업 타입 공통 브랜치·커밋·PR 생성·머지 규칙
- `.claude/rules/testing.md`: 테스트 종류(유닛·통합·디자인 스펙·상태별 화면·골든)별 작성 방식과 화면 기록, 공통 파일 위치·목업 데이터·fake
- `.claude/rules/worklog.md`: 세션 작업 기록과 반복 패턴 집계 (모든 세션이 마칠 때 기록)

## 작업 타입

새 채팅(메인 세션)을 시작하면 첫 응답에서 아래 작업 타입 중 무엇을 할지 묻고, 고른 타입의 skill을 불러 그 순서대로 진행할 것
- 첫 메시지에 타입이 이미 드러나 있거나 `/task-*`를 불렀으면 묻지 않음
- 다른 세션이 시작한 사이드 세션(서브 세션)은 묻지 않고 받은 brief대로 진행
- 진행 중 다른 타입이 더 맞으면 전환할지 물어볼 것

| 번호 | 작업 타입 | skill | 상태 |
|---|---|---|---|
| 1 | 아이디어 기획 및 사전조사 | `task-idea` | 작성 |
| 2 | 기능 추가 및 수정 | `task-feature` | 작성 |
| 3 | 성능 개선 | `task-perf` | 작성 |
| 4 | 리팩토링 | `task-refactor` | 작성 |
| 5 | git, 빌드 및 배포 관리 | `task-release` | 초안 (사용자 검토 전) |
| 6 | 에이전트 규칙 업데이트 및 하네스 엔지니어링 | `task-harness` (사용자 호출 전용) | 작성 |
| 7 | 포트폴리오 | `task-portfolio` (로컬 전용, git 제외) | 작성 |
| 8 | 기타 | 없음 (자유 대화) | 흐름 없음 |

- 흐름 문서는 `.claude/skills/<skill>/SKILL.md`. 흐름을 고치거나 새 타입을 추가할 때는 이 표도 함께 갱신
- 8번 기타는 정해진 순서 없이 자유롭게 대화하고, 이 파일의 지침만 따름. 대화가 1~7번 작업으로 이어지면 그 타입으로 전환할지 물어볼 것
- 6번은 사용자가 `/task-harness`로 부르고 승인할 때만 진행. 다른 작업 중 반복 패턴을 발견하면 알리고 제안만 할 것
- 7번은 이 세션의 skill 목록에 `task-portfolio`가 있을 때만 진행. 없으면(worktree 등 skill이 없는 폴더) 진행하지 말고, 원래 저장소 폴더에서 새 채팅을 열어 달라고 안내할 것
- 사이드 채팅에서 공부한 내용은 원래 저장소 폴더의 `.claude/docs/study/`에 모음 (git 제외, 위치·형식은 그 폴더의 `README.md`)

### 항목이 여럿인 작업 (메인 세션 조율)
2번·4번에서 서로의 결과가 필요 없는 항목을 여러 개 한꺼번에 받으면(로드맵 한 버전의 항목들, 규칙 맞추기 A~F 등) 메인 세션은 코드를 고치지 않고 나눠서 조율만 한다
- 메인 세션은 skill의 첫 단계(2-1 개요·4-1 분석)까지만 진행
  - 항목마다 고칠 파일을 찾아 **파일이 겹치지 않게** 묶음을 나눈다 (같은 파일을 고치는 항목은 한 묶음)
  - 묶음 표(묶음 / 항목 / 고칠 파일)를 보여 주고 승인받는다
- 묶음마다 사이드 세션을 하나씩 시작한다 (`start_session`, 묶음마다 worktree)
  - brief: 묶음의 항목과 첫 단계에서 정한 내용, 고칠 파일, 건드리지 말 파일(다른 묶음 파일), 브랜치 이름, skill의 어느 단계부터 진행하는지
  - 사이드 세션은 그 skill 순서대로 PR까지 진행하고 기록은 노트 폴더에 남긴다 (`.claude/rules/worklog.md`의 "위치")
- 메인 세션은 조율만 한다
  - 사이드 세션이 다른 묶음 파일을 고쳐야 하면 사용자에게 묻고 맡을 세션을 정해 전달
  - 사용자가 머지했다고 알리면 `.claude/rules/git.md`의 "PR 머지 후"대로 확인
  - 모든 묶음이 머지되면 마무리 전에 원래 폴더 `main`에서 `git pull` 후 빌드한다: `flutter pub get --enforce-lockfile` → `flutter build macos --debug --dart-define-from-file=env.json`
    - 빌드가 실패하거나 macOS 앱이 까만 창이면 `build/*.dill`과 `.dart_tool/flutter_build`를 지우고 다시 빌드한다
    - 빌드 후 `git status`로 `pubspec.lock`·`.metadata`·`android/` 변경이 생기지 않았는지 확인한다 (`.claude/rules/git.md` "worktree에서 빌드·실행")
    - 빌드가 통과하면 사용자에게 알리고 아래 정리로 넘어간다
  - 모든 묶음이 끝나면 사이드 세션 기록을 `sessions/`로 옮겨 패턴을 집계하고, worktree·브랜치를 정리한다 (`task-release` 5-6)
- 메인 세션 기록은 조율한 내용으로 남긴다 (코드를 안 바꿨으면 `analyze_first_pass: none`)

## Claude에게 주는 지침

### 작업 전 확인 사항
- 새 패키지 추가 전에 반드시 먼저 나에게 물어볼 것
- 기존 파일 구조를 크게 바꾸는 리팩터링은 먼저 제안 후 승인받고 진행
- `flutter analyze` 통과 여부를 작업 완료 기준으로 삼을 것
- Drift 테이블 변경 시 `schemaVersion` 증가 + 마이그레이션 작성 필수 (출시 후 사용자 기기에 DB가 있어 누락 시 기존 데이터 손실)

### 하지 말아야 할 것
- 요청하지 않은 기능 추가 / 리팩터링 금지
- AI가 주석을 새로 쓰는 것 금지, 사용자가 쓴 기존 주석은 그대로 둠 (`.claude/rules/dart-style.md`의 "주석" 참고)
- `// TODO`, `// FIXME` 남기고 작업 마무리 금지
- 민감 파일·폴더 읽기·수정 금지: `env.json`, 서명 키(`key.properties`·`*.jks`·`*.keystore`), `~/.ssh`, `~/Documents`, `~/Downloads`, 키체인(`~/Library/Keychains`, `/Library/Keychains`, 비밀번호·인증서를 꺼내거나 바꾸는 `security` 명령)
  - `.claude/settings.json`의 `permissions.deny`(Read·Edit 도구)와 `pre_bash.sh`(Bash 명령에 경로가 들어가면 차단)로 막음
  - 앱 실행·빌드의 `--dart-define-from-file=env.json`과 `tool/build.dart`는 허용 (내용을 보지 않음)
  - 내용이 필요하면 사용자에게 대화창에 붙여 넣어 달라고 요청하고, worktree에 `env.json`을 복사하는 일도 사용자가 함
- 민감 파일을 통째로 지우는 명령 금지: `git clean -x`/`-X`, `key`·`android` 폴더 삭제·이동, 홈 폴더 삭제, `.properties`·`.json`을 지우는 `find -delete` (`pre_bash.sh`가 차단, 업로드 키스토어는 git에 없어 복구 불가)

### 응답 스타일
- 한국어로 응답
- 코드 변경 후 변경된 내용을 간결하게 요약
- 여러 파일을 수정할 경우 어떤 파일을 왜 수정했는지 알려줄 것

### 버전별 할 일 작성 (`docs/roadmap/v<버전>.md`)
- 사용자가 추후 작업해야하는 일을 투두리스트에 추가해달라고 하면 어느 버전에 넣을지 먼저 사용자에게 물어볼 것
- 정해진 버전의 `docs/roadmap/v<버전>.md`(예: `v1.2.0.md`)에 체크박스(`- [ ]`)로 작성하고, 파일이 없으면 `v1.2.0.md`와 같은 형식으로 새로 만들 것
- 작업을 진행 중에 버전별 문서에 적혀있는 내용이 현재 진행하는 것과 유사하다면 사용자에게 함께 수정할 것인지 물어보고 허락을 받은 뒤 진행

### 결정 기록 (ADR) 작성
- 성능·구조 개선처럼 이유와 근거를 남길 결정이 생기면 먼저 사용자에게 ADR 작성 여부를 물어보고, 허락받은 경우에만 작성할 것
- `docs/adr/adr-template.md`(MADR 형식)를 복사해 다음 번호로 작성하고 `docs/adr/README.md` 목록에 추가
- 채택(`accepted`)된 ADR은 본문을 고치지 않고, 결정이 바뀌면 새 ADR을 써서 대체할 것
