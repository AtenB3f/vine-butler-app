# 공부 노트

`task-idea`(1. 아이디어 기획 및 사전조사) 1-1에서 사이드 채팅으로 설명한 내용을 모아 둔다. 나중에 같은 주제를 다시 볼 때 참고한다.

## 위치
- **원래 저장소 폴더**의 `.claude/docs/study/` (git에 올리지 않음, 이 컴퓨터에만 있음. 이 `README.md`만 git에 있음)
- worktree에서 일해도 같은 곳에 쓴다. 경로는 아래 명령으로 구한다
  - `echo "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/.claude/docs/study"`
- 노트: `<주제>/<질문>.md` (폴더·파일 이름은 영문 kebab-case). 예: `windows-auto-update/delta-package.md`
- 목록: `index.md` (주제 / 노트 / 날짜 표)

## 작성 규칙
- 사이드 채팅은 설명이 끝나면 노트를 남기고, 메인 채팅은 `index.md` 목록에 추가한다 (없으면 표 머리글과 함께 새로 만듦)
- 노트 형식
  - 첫 줄: `# 질문 한 줄`
  - `## 요약`: 답을 3줄 이내로
  - `## 설명`: 사용자에게 설명한 내용 (비교 코드·표 포함)
  - `## 출처`: 참고한 문서 링크
  - `## 관련`: 이 프로젝트의 관련 파일·ADR·버전 문서
