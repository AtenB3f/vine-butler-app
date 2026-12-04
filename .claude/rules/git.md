# Git 규칙

모든 작업 타입(`task-*` skill)이 공통으로 따르는 규칙. skill에는 작업별로 다른 부분(브랜치 접두어, PR 본문에 넣을 표 등)만 쓰고, 나머지는 이 문서를 따른다.

## 브랜치
- `main`에서 만든다
- 이름: `<접두어>/<주제>`, 주제는 영문 kebab-case (예: `feature/photo-viewer`, `perf/property-list-query`)
  - `feature/`: 기능 추가·수정 / `fix/`: 버그 수정 / `perf/`: 성능 개선 / `refactor/`: 리팩토링 / `chore/`: 설정·빌드 / `harness/`: 에이전트 규칙·하네스 / `test/`: 테스트 정리
- 만들기 전에 같은 작업물이 있는지 확인한다 (`git branch -a`, `git worktree list`, 커밋 안 한 변경)
- 다른 채팅이 같은 폴더를 쓰고 있으면 `git switch`·`git stash`·`git reset` 대신 `git worktree add`로 옆 폴더에 만들고 그 폴더에서 작업한다
  - `git worktree add -b <브랜치> ../vine-butler-app-<주제> origin/main`
  - upstream이 `origin/main`으로 잡히므로 `git branch --unset-upstream`으로 해제하고, 첫 push는 `git push -u origin <브랜치>`
- worktree를 새로 만들었으면 작업하는 폴더의 절대 경로를 사용자에게 알린다

## worktree에서 빌드·실행
- 원래 폴더에만 있는 gitignore 파일이 없어 빌드·실행이 안 될 수 있다. 빌드·실행 전에 확인한다
  - `.vscode/`(`launch.json`의 `--dart-define-from-file=env.json`): worktree에서 세션이 시작될 때 SessionStart hook(`session_start.sh`)이 원래 폴더에서 복사한다. 세션 도중 만든 worktree처럼 hook이 지나간 뒤에 없으면 AI가 복사한다
  - `env.json`, 릴리스 서명 파일(`android/key.properties`, `key/`): 민감 파일이라 AI가 복사할 수 없으므로 사용자에게 아래처럼 실행할 명령을 `bash` 코드 블록으로 준다 (경로는 실제 폴더로 채움, `env.json`이 없으면 SessionStart hook이 알려 줌)
    - `cp <원래 폴더>/env.json <worktree 경로>/`
    - 서명 파일은 `aab`·`apk` 빌드할 때만 필요
  - `flutter pub get`·빌드가 다시 만드는 파일(`android/local.properties`, `ios/Flutter/Generated.xcconfig` 등)은 복사하지 않는다
- 복사나 실행이 권한·hook에 막히면 우회하지 않고, 사용자가 터미널에서 실행할 명령을 준다
- worktree를 VS Code로 실행한 뒤 `pubspec.lock`·`.metadata`가 `pub upgrade`를 한 것처럼 바뀌거나, 잘못된 패키지 경로의 `MainActivity.kt`(`android/app/src/main/kotlin/com/atenb/vine_butler/`)가 생길 수 있다 (`flutter create .`와 같은 결과, 원인 미확인)
  - 이번 작업이 패키지를 바꾸지 않았으면 커밋하지 않는다. 사용자에게 알린 뒤 `git restore pubspec.lock .metadata`, 생긴 파일 삭제, `flutter pub get --enforce-lockfile` 후 다시 검증한다
  - 커밋 전 `git status`에서 이 파일들이 바뀌지 않았는지 확인한다
- worktree에서 빌드한 데이터(Xcode DerivedData)는 worktree 정리 때 함께 지운다 (`task-release` 5-6)

## 커밋
- 사용자가 승인한 커밋 계획대로만 커밋한다
- 메시지: `type: 한글 설명` 한 줄, 마침표 없음, 본문·`Co-Authored-By` 같은 trailer 없음
  - `type`: `feat` / `fix` / `perf` / `refactor` / `docs` / `test` / `chore` / `harness`
  - `harness`: 에이전트 규칙·하네스 변경 (`CLAUDE.md`, `.claude/`의 rules·skills·hooks·settings)
- Dart 코드를 바꿨으면 커밋 전 `flutter analyze` 통과
- 이번 작업에서 바꾼 파일만 `git add` 한다 (`git add -A`·`git add .` 금지)

## PR 생성
- 생성 전 임시 기록 파일을 지운다: `test/screenshots/`, `test/recordings/`, `test/perf/`
- push 후 `gh pr create --base main`
- 제목: `type: 한글 설명` (커밋 메시지와 같은 형식)
- 본문은 한국어로 아래 4개 섹션만 쓴다
  - `## 변경 내용`: 무엇을 왜 바꿨는지
  - `## 테스트`: 실행한 테스트와 결과 (skill이 정한 표가 있으면 여기에 넣음)
  - `## 관련 문서`: ADR, `docs/roadmap/v<버전>.md`
  - `## 확인 필요`: 사용자가 직접 확인할 항목 (실기기 테스트, 스토어 정책 등)
- **AI는 PR을 merge하지 않는다.** 머지는 사용자가 한다
- AI 작성 표시(`Generated with Claude Code` 등)를 넣지 않는다 (`.claude/settings.json`의 `attribution`으로도 꺼 둠)

## PR 머지 (사용자가 머지할 때)
- 머지 방식은 merge commit (squash·rebase 머지 사용 안 함)
- 머지 커밋 제목은 `type: 한글 설명 (#PR번호)` 형식, 본문은 비움
  - `type`·설명은 PR 제목과 같게 씀. 예: `feat: 매물 상세 사진 크게 보기 (#6)`
  - GitHub 기본값 `Merge pull request #N from ...` 그대로 머지하지 않음
- `gh`로 머지할 때: `gh pr merge <번호> --merge --subject "type: 한글 설명 (#번호)" --body ""`
- 웹에서 머지할 때: Merge pull request → 입력창 첫 줄을 위 형식으로 수정 → Confirm merge
- 이미 머지된 커밋 메시지는 고치지 않음 (main 기록 재작성·force push 필요)

## PR 머지 후
사용자가 "머지했어"처럼 머지를 알리면 진행한다 (머지는 GitHub에서 일어나 hook으로 감지할 수 없음)
- `gh pr view <번호> --json state,mergedAt`으로 실제로 `MERGED`인지 확인한다. 아니면 사용자에게 알리고 멈춘다
- 사용자가 남긴 코멘트를 읽는다 (봇 코멘트 제외)
  - 일반·리뷰 코멘트: `gh pr view <번호> --comments`
  - 줄 단위 리뷰 코멘트: `gh api repos/{owner}/{repo}/pulls/<번호>/comments`
- 코멘트 중 나중에 할 일만 추려 목록으로 보여 준다. 할 일이 없으면(승인·감사 인사 등) 기록하지 않고 끝낸다
- 넣을 버전은 **매번 사용자에게 묻는다**. 승인받으면 `docs/roadmap/v<버전>.md`에 `- [ ] 내용 (#PR번호)`로 추가한다
- 로드맵 수정을 어느 브랜치에 커밋할지(다음 작업 브랜치에 포함 / `docs/` 브랜치로 PR) 사용자에게 묻고, "커밋" 규칙대로 커밋한다 (`docs:`)
- 작업 브랜치·worktree와 worktree에서 빌드한 데이터 정리는 `task-release` 5-6을 따른다

## main 최신화
- 로컬 `main`은 `main`에서 `git pull`로 맞춘다
- 작업 브랜치·worktree를 최신 main으로 올릴 때는 `git pull --ff-only origin main`
- `git merge origin/main`처럼 로컬에서 merge 명령을 쓰지 않는다 (`--ff-only` 포함, 머지는 사용자가 GitHub에서 함)
- 커밋 안 한 변경과 겹쳐 pull이 막히면 stash하지 말고 사용자에게 알린다
