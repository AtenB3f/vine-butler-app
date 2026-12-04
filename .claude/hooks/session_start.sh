#!/bin/sh
# 새 채팅 시작 시 작업 타입 질문 지시와 세션 id 전달 (SessionStart: startup·clear)
# worktree에서 시작하면 원래 폴더의 .vscode를 복사하고, env.json이 없으면 사용자에게 복사 명령을 주라고 알림
session=$(jq -r '.session_id // ""')

dir=${CLAUDE_PROJECT_DIR:-$(pwd)}
worktree_note=""
git_dir=$(git -C "$dir" rev-parse --path-format=absolute --git-dir 2>/dev/null)
common_dir=$(git -C "$dir" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
if [ -n "$git_dir" ] && [ "$git_dir" != "$common_dir" ]; then
  origin=$(dirname "$common_dir")
  if [ ! -f "$dir/.vscode/launch.json" ] && [ -f "$origin/.vscode/launch.json" ]; then
    mkdir -p "$dir/.vscode"
    cp -n "$origin"/.vscode/* "$dir/.vscode/" 2>/dev/null
    worktree_note="\n[worktree] 원래 폴더($origin)의 .vscode를 이 worktree로 복사함"
  fi
  if [ ! -f "$dir/env.json" ]; then
    worktree_note="$worktree_note\n[worktree] env.json 없음. 빌드·실행 전에 사용자에게 'cp $origin/env.json $dir/' 명령을 bash 코드 블록으로 줄 것 (.claude/rules/git.md \"worktree에서 빌드·실행\")"
  fi
fi

jq -n --arg s "$session" --arg w "$worktree_note" '{
  hookSpecificOutput: {
    hookEventName: "SessionStart",
    additionalContext: ("[새 채팅 시작] 첫 응답에서 CLAUDE.md '\''작업 타입'\'' 표의 작업 타입 중 어떤 작업을 할지 사용자에게 묻고, 고른 타입의 skill을 불러 그 순서대로 진행할 것. 첫 메시지에 타입이 이미 드러나 있거나 /task-*를 불렀으면 묻지 않음. 다른 세션이 시작한 사이드 세션이면 묻지 않고 받은 brief대로 진행.\n[세션 id] " + $s + " (작업 기록 front matter의 session_id에 씀, .claude/rules/worklog.md)" + ($w | gsub("\\\\n"; "\n")))
  }
}'
