#!/bin/sh
# 새 채팅 시작 시 작업 타입 질문 지시와 세션 id 전달 (SessionStart: startup·clear)
session=$(jq -r '.session_id // ""')

jq -n --arg s "$session" '{
  hookSpecificOutput: {
    hookEventName: "SessionStart",
    additionalContext: ("[새 채팅 시작] 첫 응답에서 CLAUDE.md '\''작업 타입'\'' 표의 작업 타입 중 어떤 작업을 할지 사용자에게 묻고, 고른 타입의 skill을 불러 그 순서대로 진행할 것. 첫 메시지에 타입이 이미 드러나 있거나 /task-*를 불렀으면 묻지 않음. 다른 세션이 시작한 사이드 세션이면 묻지 않고 받은 brief대로 진행.\n[세션 id] " + $s + " (작업 기록 front matter의 session_id에 씀, .claude/rules/worklog.md)")
  }
}'
