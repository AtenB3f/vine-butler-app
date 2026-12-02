#!/bin/sh
# 한 세션에서 서로 다른 task-* skill 호출 확인 (PreToolUse: Skill). 규칙: CLAUDE.md "작업 타입", .claude/rules/worklog.md
input=$(cat)
skill=$(printf '%s' "$input" | jq -r '.tool_input.skill // ""' | sed 's/.*://')
session=$(printf '%s' "$input" | jq -r '.session_id // ""')

case "$skill" in
  task-*) ;;
  *) exit 0 ;;
esac

[ -z "$session" ] && exit 0

dir=$(git -C "${CLAUDE_PROJECT_DIR:-.}" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || exit 0
worklog="$(dirname "$dir")/.claude/worklog"
state_dir="$worklog/session-skills"
state="$state_dir/$session"
mkdir -p "$state_dir" 2>/dev/null || exit 0

if [ ! -f "$state" ]; then
  printf '%s\n' "$skill" > "$state"
  exit 0
fi

first=$(head -n 1 "$state")

[ "$first" = "$skill" ] && exit 0

printf '%s\t%s\t%s\t%s\n' "$(date '+%Y-%m-%dT%H:%M:%S')" "$session" ask mixed-task-skill >> "$worklog/hook-events.tsv" 2>/dev/null

jq -n --arg r "이 세션은 ${first}로 시작했음. ${skill} 작업은 섞지 말고 새 세션에서 진행할 것 (세션 하나 = 작업 하나, .claude/rules/worklog.md). 그래도 여기서 하려면 허락" \
  '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "ask", permissionDecisionReason: $r}}'
