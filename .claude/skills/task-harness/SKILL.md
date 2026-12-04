---
name: task-harness
description: 작업 타입 6. 에이전트 규칙 업데이트 및 하네스 엔지니어링. 작업 기록(.claude/worklog)과 메모리를 분석해 문서에 없는데 반복되는 작업 방식을 찾고, 사용자가 승인한 항목만 CLAUDE.md·rules·skill·hook에 반영한다. 사용자가 /task-harness로 부를 때만 사용
disable-model-invocation: true
---

# 6. 에이전트 규칙 업데이트 및 하네스 엔지니어링

1~5번 작업을 여러 번 마친 뒤 마지막에 진행한다. 메인·서브 세션에서 드러난 사용자의 작업 방식과 메모리에만 있는 규칙을 찾아, 사용자가 원하면 문서로 옮긴다.

## 진행 규칙
- **사용자가 확인하고 승인한 것만** 작업한다. 분석 결과를 보여 주기 전에는 아무 파일도 바꾸지 않는다
- 각 단계를 마치면 멈추고, 사용자가 확인한 뒤 다음 단계로 진행한다
- 작업 기록 형식과 위치: `.claude/rules/worklog.md`

## 6-1. 기록 분석
- 지표 표를 가장 먼저 보여 준다
  - `dart run tool/harness_eval.dart`를 실행해 출력 표를 그대로 보여 준다 (방법·한계는 `.claude/rules/worklog.md`의 "지표 집계")
  - 지난 `harness:` 구간과 비교해 좋아지거나 나빠진 지표, 늘어난 수정 분류를 짚는다. 세션이 5개 미만인 구간은 "경향"이라고 밝힌다
  - `corrections`가 큰 세션 1~2개는 대화 기록과 대조해 자가 기록이 맞는지 확인하고, 다르면 사용자에게 알린다 (기록 파일은 사용자 승인 후 고침)
  - "확인 필요" 목록이 있으면 함께 보여 준다
- 읽을 것
  - `.claude/worklog/patterns.md`, `.claude/worklog/sessions/` (경로는 `.claude/rules/worklog.md`의 명령으로 구함)
  - 메모리: `~/.claude/projects/<폴더>/memory/` — 원래 폴더와 worktree 폴더마다 따로 있으므로 이 저장소에 해당하는 폴더를 모두 확인
  - 필요하면 원본 대화 기록 `~/.claude/projects/<폴더>/*.jsonl` (길어서 근거 확인용으로만)
- 비교 대상: `CLAUDE.md`, `.claude/rules/`, `.claude/skills/`, `.claude/rules/ui-patterns.md`, `.claude/settings.json`의 hooks
- 사용자에게 보여 줄 것
  - 반복 패턴 표: 패턴 / 횟수 / 근거 세션 / 반영 후보 위치 (CLAUDE.md·rules·skill·hook) / 추천 이유
  - 메모리에만 있는 규칙 목록: 저장소 문서로 옮길 후보
  - 문서와 실제 작업이 어긋난 곳: 문서가 낡았거나 지켜지지 않는 규칙
  - 지표로 본 우선순위: 많이 나온 수정 분류(예: `규칙 위반`이 많으면 hook 강제, `문서 없음`이 많으면 문서 추가)와 자주 막힌 hook 규칙
- 문서 대신 hook·스크립트로 강제하는 게 나은 항목은 따로 표시한다 (예: 매번 실행해야 하는 검사)

## 6-2. 반영할 항목 선택
- 사용자가 반영할 항목과 위치를 고른다
- 고르지 않은 항목은 `patterns.md` 상태를 사용자 뜻대로 `보류` 또는 그대로 둔다
- 반영할 항목이 없으면 여기서 끝낸다

## 6-3. 새 세션에 작업 전달
- 새 메인 세션을 만들어(`start_session`, `context: fresh`) 할 일을 전달한다
- brief에 넣을 것
  - 반영할 항목, 근거 세션, 고칠 파일과 위치
  - 새 세션이 `.claude/rules/git.md`의 "브랜치" 규칙대로 `harness/<주제>` 브랜치를 만들고 초안을 작성한 뒤 사용자에게 전달한다는 것
  - 이 skill의 6-4부터 진행한다는 것

## 6-4. 초안 작성 및 검토
- 브랜치를 만들고 문서·hook 초안을 작성한다
- 고친 파일과 이유를 사용자에게 알리고 검토를 받는다
- hook이나 스크립트를 추가했으면 직접 실행해 동작을 확인한다

## 6-5. 커밋 및 PR
- 커밋 계획을 세워 사용자 승인을 받은 뒤 `.claude/rules/git.md`의 "커밋" 규칙대로 커밋한다 (`harness:`)
- `.claude/rules/git.md`의 "PR 생성" 규칙대로 PR을 만든다 (merge 금지)

## 6-6. 마무리
- 반영한 패턴의 `patterns.md` 상태를 `문서화됨`으로 바꾼다
- `.claude/rules/worklog.md`대로 작업 기록을 남긴다
  - 서브 세션(다른 세션이 시작한 사이드 세션)이면 `sessions/`·`patterns.md`에 직접 쓰지 않는다. 기록은 `.claude/rules/worklog.md`의 "위치"대로 노트 폴더에 남기고, `sessions/`로 옮기기와 패턴 집계는 메인 세션이 한다
- 이번에 반영한 항목과 기대하는 지표 변화(예: `규칙 위반` 감소)를 사용자에게 알린다. 아래 태그를 붙인 커밋부터 다음 구간이 시작되고, 다음 `/task-harness`에서 6-1 표로 결과를 확인한다
- 사용자가 머지했다고 알리면 `.claude/rules/git.md`의 "PR 머지 후"대로 진행한 뒤, 아래 "하네스 버전 태그"를 붙이고 이 대화의 작업이 끝난 것으로 본다

### 하네스 버전 태그
하네스를 바꾼 PR이 머지될 때마다 `main`의 머지 커밋에 `harness/vX.Y` 태그를 붙인다. 앱 버전(`pubspec.yaml`)과는 따로 센다.
- 번호 규칙
  - `X`: 작업 흐름이 바뀜 (작업 타입 추가·삭제, skill 단계 순서 변경, hook이 새로 막는 규칙)
  - `Y`: 흐름은 그대로이고 규칙·문서만 추가·수정
  - 문구 정리·오타만 고친 PR은 태그를 붙이지 않는다
  - 첫 태그는 `harness/v1.0`
- 진행
  - 마지막 태그를 확인한다: `git fetch --tags && git tag -l 'harness/v*' --sort=-v:refname | head -1`
  - 머지 커밋을 확인한다: `git fetch origin main && git log origin/main -1 --format='%h %s'` (제목이 이번 PR의 머지 커밋인지 확인)
  - 다음 번호와 이유(`X`/`Y` 중 무엇에 해당하는지)를 사용자에게 제안하고 **승인받은 뒤** 실행한다
    - `git tag -a harness/vX.Y <머지 커밋> -m "<PR 제목> (#PR번호)"`
    - `git push origin harness/vX.Y`
- 이미 push한 태그는 지우거나 옮기지 않는다. 번호를 잘못 붙였으면 사용자에게 알리고 다음 PR에서 바로잡는다
