---
name: task-release
description: 작업 타입 5. git, 빌드 및 배포 관리. 버전 올리기, 플랫폼별 스토어 빌드(ipa·aab·apk·macos·windows), 스토어 업로드, Windows 태그 릴리스, GitHub Actions 확인, 머지된 브랜치·worktree 정리에 사용. 다른 작업 타입 안의 브랜치·커밋·PR 규칙은 이 skill이 아니라 .claude/rules/git.md
---

# 5. git, 빌드 및 배포 관리

## 진행 규칙
- 각 단계를 마치면 멈추고, 사용자가 확인한 뒤 다음 단계로 진행한다
- 브랜치·커밋·PR은 `.claude/rules/git.md`를 따른다
- 빌드 명령과 필요한 환경 변수는 `CLAUDE.md`의 "주요 명령어"를 따른다
- **되돌리기 어려운 동작은 실행 직전에 무엇을 하는지 말하고 승인받는다**: 태그 push, 스토어 업로드(`build.dart macos`), 원격 브랜치 삭제

## 5-1. 작업 범위 확인
- 무엇을 할지 묻는다: 버전 올리기 / 빌드 / 스토어 업로드 / Windows 릴리스 / Actions 확인·수정 / 브랜치·worktree 정리
- 대상 플랫폼과 버전을 확인한다 (iOS·Android·macOS·Windows)
- 해당 버전의 `docs/roadmap/v<버전>.md`에서 끝나지 않은 항목(`- [ ]`)을 보여 준다

## 5-2. 릴리스 전 점검
- `main`이 최신인지, 머지 안 된 PR이 있는지 확인한다 (`git fetch`, `gh pr list`)
- `flutter analyze`, `flutter test`를 실행하고 결과를 공유한다
- `env.json` 필수 키는 `tool/build.dart`가 검사한다. 빠진 키가 있으면 키 값은 묻지 않고 키 이름만 알린다

## 5-3. 버전 올리기
- `pubspec.yaml`의 `version: x.y.z+N`을 바꾼다
  - 빌드번호 `N`은 스토어에 올라간 번호보다 크게
- `CLAUDE.md`의 "현재 버전"을 같이 바꾼다
- 커밋 메시지: `chore: 버전 x.y.z+N으로 변경`

## 5-4. 빌드
- `dart run tool/build.dart <ipa|aab|apk|macos|windows>`
  - `aab`·`apk`는 `key.properties`가 없으면 멈춘다
  - `windows`는 Windows에서만 실행된다 → macOS에서는 5-5의 태그 릴리스를 쓴다
  - `macos`는 빌드 후 App Store Connect 업로드까지 한다 → 실행 전 승인
- 실패하면 로그에서 원인을 찾아 공유한다
  - macOS 앱이 까만 창이거나 const 관련 빌드 오류가 나면 오래된 dill이 원인일 수 있다: `build/*.dill`과 `.dart_tool/flutter_build` 삭제 후 다시 빌드

## 5-5. 배포
- iOS·Android: 빌드 산출물 경로를 알려 주고, 업로드와 심사 제출은 사용자가 콘솔에서 한다
- macOS: 5-4의 `build.dart macos`가 업로드한다. 심사 제출은 사용자가 한다
- Windows: 태그 push로 GitHub Actions가 빌드·S3 업로드
  - `git tag windows/v<버전> && git push origin windows/v<버전>` → **실행 전 승인**
  - `gh run list --workflow windows_release.yml`로 결과를 확인하고, 실패하면 `gh run view <id> --log-failed`로 원인을 공유한다
  - Setup.exe는 Actions 산출물로 1일 보관된다

## 5-6. 브랜치·worktree 정리
- 머지된 브랜치 목록을 보여 준다 (`git branch --merged main`, `git worktree list`)
- 사용자가 고른 것만 지운다: `git branch -d`, `git worktree remove`, 원격은 `git push origin --delete <브랜치>` (**실행 전 승인**)
- `git branch -D`, `--force`는 쓰지 않는다. 필요하면 이유를 말하고 사용자에게 맡긴다
- worktree를 지운 뒤 그 worktree에서 빌드한 Xcode DerivedData(`~/Library/Developer/Xcode/DerivedData/Runner-*`)를 정리한다 (macOS)
  - `dart run tool/clean_worktree_build.dart`로 지울 목록과 용량을 보여 준다
    - 지울 것: `info.plist`의 `WorkspacePath`가 없어진 worktree(`.claude/worktrees/<이름>/`)를 가리키는 폴더, `info.plist`가 없는 폴더
    - 남아 있는 worktree의 DerivedData도 지우려면 worktree 이름을 인자로 넘긴다 (여러 개 가능)
    - 원래 폴더를 가리키는 폴더는 목록에 나오지 않고 지우지 않는다
  - 사용자가 승인하면 같은 인자에 `--delete`를 붙여 지운다 (**영구 삭제, 실행 전 승인**)
  - 메인 세션이 사이드 세션 worktree 여러 개를 정리할 때도 worktree를 모두 지운 뒤 한 번만 실행한다
  - worktree의 `build/`·`.dart_tool/`은 worktree와 함께 지워진다. 남겨 둔 worktree의 것은 지우지 않는다
  - `~/.gradle`은 다른 프로젝트와 같이 쓰는 캐시라 정리 대상이 아니다

## 5-7. 마무리
- `docs/roadmap/v<버전>.md`에 배포한 항목을 체크(`- [x]`)한다
- `CLAUDE.md`의 "현재 상태"(플랫폼별 출시 상태)가 바뀌었으면 갱신한다
- 문서 변경 커밋은 `.claude/rules/git.md` 커밋 규칙대로 사용자 승인 후 진행한다
- `.claude/rules/worklog.md`대로 작업 기록을 남기고 반복 패턴을 집계한다 (문서에 없는 같은 방식이 3회 이상이면 사용자에게 알림)
  - 이 작업은 새 세션 하나에서 진행하므로, 기록 front matter에 `dart run tool/harness_eval.dart session <세션 id>` 출력(토큰·진행 시간·비용·허락·계획 수정·자동 실행 등)을 붙여 넣는다 (`.claude/rules/worklog.md`의 "대화 기록에서 뽑는 값")
  - 서브 세션(다른 세션이 시작한 사이드 세션)이면 `sessions/`·`patterns.md`에 직접 쓰지 않는다. 기록은 `.claude/rules/worklog.md`의 "위치"대로 노트 폴더에 남기고, `sessions/`로 옮기기와 패턴 집계는 메인 세션이 한다
