# 작업 기록 규칙

메인·서브 세션이 실제로 일한 방식을 남겨, 문서(CLAUDE.md·rules·skill)에 없는데 반복되는 패턴을 찾는다. 분석과 문서 반영은 `task-harness`(6. 에이전트 규칙 업데이트 및 하네스 엔지니어링)에서 사용자가 승인할 때만 한다.

## 위치
- 원래 저장소 폴더의 `.claude/worklog/` (gitignore, 이 컴퓨터에만 있음)
- 메인 세션(원래 폴더에서 일하는 세션)은 여기에 바로 쓴다
- worktree 세션도 같은 곳에 먼저 써 본다. 경로는 아래 명령으로 구한다
  - `echo "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/.claude/worklog"`
- 서브 세션(다른 세션이 시작한 사이드 세션)과, 권한 때문에 여기에 쓰지 못하는 worktree 세션은
  - 앱의 사이드 세션 노트 폴더에 남긴다: `~/Library/Application Support/Claude/side-session-notes/<앱 세션 id>/` (macOS, 폴더 이름은 `local_…` 형식으로 front matter의 `session_id`와 다름)
  - 파일 이름은 `sessions/` 규칙 그대로 쓰고, 앞에 주석·접두어를 붙이지 않는다
  - 마지막 보고에 그 파일 경로를 적는다
  - 메인 세션 또는 다음 세션이 파일을 `sessions/`로 옮기고 "패턴 집계"대로 `patterns.md`에 반영한다
- 구성
  - `sessions/<yyyyMMdd-HHmm>_<skill>_<주제>.md`: 세션 하나당 기록 1개 (skill 없이 진행했으면 `none`, 주제는 영문 kebab-case)
  - `patterns.md`: 문서에 없는 작업 방식과 반복 횟수 표
  - `hook-events.tsv`: `pre_bash.sh`·`pre_skill.sh`가 막거나(`deny`) 확인을 요청한(`ask`) 기록. hook이 자동으로 쓰며 직접 고치지 않음
    - 열: 시각 / 세션 id / 결정 / 규칙 (`git-add-all`, `gh-pr-merge`, `git-merge`, `dart-format`, `analyze-fail`, `pr-record-files`, `secret-path`, `secret-delete`, `mixed-task-skill`)
    - 세션 id는 대화 기록 파일 이름(`<세션 id>.jsonl`)과 같음
  - `session-skills/<세션 id>`: 세션에서 처음 부른 `task-*` skill. `pre_skill.sh`가 쓰고, 같은 세션에서 다른 `task-*`를 부르면 새 세션으로 분리하라고 확인을 요청함 (사용자가 `/task-*`로 직접 부른 경우는 hook에 잡히지 않음)

## 기록 시점
- `task-*` skill의 마무리 단계, skill 없이 진행한 세션은 작업을 끝낼 때
- `task-feature`·`task-perf`·`task-refactor`·`task-release`는 작업마다 **새 세션**에서 진행하므로 세션 하나 = 기록 하나다. 마무리 단계에서 아래 "세션 지표 수집"으로 숫자를 뽑아 front matter에 넣는다
- 서브 세션도 마지막 보고 전에 남긴다. 단 `sessions/`·`patterns.md`에 직접 쓰지 않고 "위치"의 노트 폴더에 남기며, 옮기기와 패턴 집계는 메인 세션이 한다
- 기록은 짧게 쓰고, 사용자에게 보여 주지 않아도 된다 (3회 알림만 전달)

## 세션 기록 형식

```markdown
---
session_id: <세션 id, 모르면 비움>
started: <yyyy-MM-ddTHH:mm>
ended: <yyyy-MM-ddTHH:mm>
skill: <task-* 또는 none>
outcome: <done / stopped / reworked>
corrections: <사용자가 고쳐 준 횟수>
analyze_first_pass: <true / false / none>
<"세션 지표 수집" 명령 출력 줄을 그대로 붙여 넣음: tokens_input ~ hook_asks>
---

# <yyyyMMdd-HHmm> <skill> <주제>

- 세션: 메인 / 서브 (시작한 세션 이름)
- 브랜치: <브랜치 또는 worktree 경로>

## 진행한 순서
- skill 단계대로 진행한 것, 건너뛰거나 순서를 바꾼 것

## 문서에 없는 방식
- 사용자가 요청했거나 고쳐 준 방식 중 CLAUDE.md·rules·skill·ui-patterns에 없는 것 (한 줄씩, 없으면 "없음")

## 사용자가 고쳐 준 것
- `[분류]` 지적·수정 요청 한 줄 (없으면 "없음", 줄 수가 `corrections`와 같아야 함)
```

## 세션 지표 (front matter)
하네스를 바꾸기 전·후를 비교하는 값. `task-harness` 6-1에서 집계한다.

### 직접 쓰는 값
- `session_id`: 새 채팅 시작 때 SessionStart hook이 알려 준 `[세션 id]`. 사이드 세션처럼 알 수 없으면 비움 (집계 때 시각 범위로 찾음)
- `started`·`ended`: 세션에서 이 작업을 시작·마친 시각 (대화 기록과 맞추는 기준)
- `outcome`
  - `done`: 목표까지 끝남 (PR 생성 또는 사용자가 끝났다고 함)
  - `stopped`: 사용자가 중단했거나 다음 세션으로 넘김
  - `reworked`: 끝냈다고 보고한 뒤 사용자가 다시 하게 함
- `corrections`: 사용자가 결과·방식을 지적하거나 고치라고 한 횟수. 단순 선택(버튼·질문 답)과 새 요청은 세지 않음
- `analyze_first_pass`: 이 세션에서 처음 실행한 `flutter analyze`가 바로 통과했는지. Dart 코드를 안 바꿨으면 `none`
- 수정 분류 (`사용자가 고쳐 준 것`의 `[분류]`)
  - `규칙 위반`: 문서에 있는 규칙을 어김
  - `문서 없음`: 문서에 없던 방식을 사용자가 알려 줌
  - `범위 이탈`: 요청하지 않은 작업·변경
  - `잘못 이해`: 요청·맥락을 다르게 받아들임
  - `품질`: 동작·코드 품질 문제
- 숫자는 사실대로 쓴다. 좋게 보이려고 줄이지 않는다

### 대화 기록에서 뽑는 값 (직접 세지 않음)
- 수집: `dart run tool/harness_eval.dart session <세션 id>` → 출력 줄을 front matter에 그대로 붙여 넣는다
  - 세션 id를 모르면 인자 없이 실행 (이 저장소 대화 기록 중 가장 최근에 바뀐 파일 = 지금 세션). 첫 줄의 `session_id`가 맞는지 확인한다
  - 대화 기록(`~/.claude/projects/<폴더>/<세션 id>.jsonl`)은 Claude Code가 오래되면 지우므로, 마무리 때 숫자로 남겨 두는 것이 이 값의 원본이 된다
- `tokens_input`: 입력 토큰 합 (캐시 쓰기·읽기 포함)
- `tokens_output`: 출력 토큰 합 (thinking 포함)
- `active_minutes`: 진행한 시간. 대화 사이 공백이 10분을 넘는 구간은 뺌
- `elapsed_minutes`: 첫 메시지부터 마지막 메시지까지 걸린 시간 (자리를 비운 시간 포함)
- `cost_usd`: 토큰 × 모델 단가로 계산한 비용
- `tool_calls`: 도구 호출 수
- `approvals`: 사용자가 권한 요청에서 허락한 횟수 (이번만·항상 허락, 계획 승인 포함)
- `rejections`: 사용자가 권한 요청을 거절한 횟수 (계획 거절 제외)
- `plan_revisions`: 계획 모드에서 사용자가 계획(`ExitPlanMode`)을 거절하고 수정을 요청한 횟수
- `auto_runs`: 자동 모드(auto)에서 실행된 도구 호출 수
- `hook_denies`·`hook_asks`: `hook-events.tsv`에서 이 세션이 막히거나 확인 요청받은 횟수
- skill이 정한 "사용자가 확인한 뒤 다음 단계" 같은 대화 속 승인은 권한 요청이 아니라서 `approvals`에 들어가지 않는다

## 지표 집계 (`tool/harness_eval.dart`)
- 실행: `dart run tool/harness_eval.dart` (원래 폴더·worktree 어디서든, 결과는 화면에 markdown 표로 출력)
- 읽는 것: `sessions/*.md` front matter, `hook-events.tsv`, 이 저장소(원래 폴더·worktree) 대화 기록 `~/.claude/projects/*/<세션 id>.jsonl`
- 구간: `harness/vX.Y` 태그가 붙은 커밋 시각마다 나눔 (태그 규칙은 `task-harness`의 "하네스 버전 태그"). 첫 태그 전은 기준선. 태그가 하나도 없으면 `harness:` 커밋 시각으로 나눔
- 출력: 구간별 세션 수·완료율·재작업·수정/세션·analyze 첫 통과율·hook 차단/확인·시간·입력/출력 토큰·도구 호출·비용·허락·계획 수정·자동 실행, 수정 분류별 횟수, 확인 필요 목록
- front matter에 수집한 값이 있으면 그 값을 쓰고, 없으면(이전 기록·사이드 세션) 대화 기록에서 `started`~`ended`로 다시 계산한다. 이때 허락·계획 수정·자동 실행은 `-`
- 한계
  - 비용은 응답별 토큰 × 스크립트의 `modelPrices` 단가표로 계산. 가격이 바뀌거나 새 모델을 쓰면 단가표를 고침 (표에 없는 모델은 "확인 필요"에 나옴)
  - 대화 기록에 남지 않는 보조 요청이 있어 계산 비용은 Claude Code 실제 비용보다 약 9% 작게 나옴 (구간끼리 비교에는 영향 적음). 차이가 15%를 넘으면 "확인 필요"에 나옴
  - `session_id`가 없으면 같은 시간대 다른 세션의 토큰·hook 기록이 섞일 수 있음
  - `corrections`·`outcome`은 자가 기록이라 `task-harness` 6-1에서 대화 기록과 대조한다
  - 세션 수가 적은 구간은 경향으로만 본다

## 패턴 집계 (`patterns.md`)
- 기록을 남긴 뒤 "문서에 없는 방식" 항목을 `patterns.md` 표와 비교한다
  - 같은 방식이 있으면 횟수를 1 올리고 세션 기록 파일명을 추가, 없으면 새 줄로 추가 (횟수 1)
  - 문구가 달라도 같은 행동이면 같은 패턴으로 본다
- 상태
  - `관찰 중`: 3회 미만
  - `알림함`: 3회가 되어 사용자에게 알림
  - `문서화됨`: `task-harness`로 문서에 반영됨
  - `보류`: 사용자가 문서화하지 않기로 함 (다시 알리지 않음)
- **횟수가 3 이상이고 상태가 `관찰 중`이면** 그 세션 마무리에서 사용자에게 알리고 상태를 `알림함`으로 바꾼다
  - 알림 내용: 패턴, 횟수, 해당 세션, 반영 후보 위치(CLAUDE.md·rules·skill·hook)
  - "`/task-harness`로 문서화할 수 있다"고만 제안하고, **직접 문서를 고치지 않는다**

```markdown
| 패턴 | 작업 타입 | 횟수 | 세션 기록 | 상태 |
|---|---|---|---|---|
```
