#!/bin/sh
# Bash 실행 전 금지 규칙 검사 (PreToolUse: Bash). 규칙: .claude/rules/git.md, dart-style.md
input=$(cat)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""')
session=$(printf '%s' "$input" | jq -r '.session_id // ""')

# 차단·확인 기록: <원래 폴더>/.claude/worklog/hook-events.tsv (시각, 세션 id, 결정, 규칙)
log_event() {
  dir=$(git -C "${CLAUDE_PROJECT_DIR:-.}" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || return 0
  log_dir="$(dirname "$dir")/.claude/worklog"
  mkdir -p "$log_dir" 2>/dev/null || return 0
  printf '%s\t%s\t%s\t%s\n' "$(date '+%Y-%m-%dT%H:%M:%S')" "$session" "$1" "$2" >> "$log_dir/hook-events.tsv" 2>/dev/null
}

respond() {
  log_event "$1" "$3"
  jq -n --arg d "$1" --arg r "$2" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: $d, permissionDecisionReason: $r}}'
  exit 0
}

has() {
  printf '%s' "$cmd" | grep -Eq "$1"
}

git_sub='git( +-C +[^ ]+)*'

secret_cmd=$(printf '%s' "$cmd" | sed -E 's/--dart-define-from-file[= ]+env\.json//g')
home_dir='(~|\$HOME|\$\{HOME\}|%USERPROFILE%|\$env:USERPROFILE|/Users/[^/[:space:]]+|/home/[^/[:space:]]+|[A-Za-z]:[\/]+Users[\/]+[^\/[:space:]]+|/[A-Za-z]/Users/[^/[:space:]]+)'
secret_dir="${home_dir}[\\/]+(Documents|Downloads)([^a-z0-9_]|$)"
secret_file='(^|[^A-Za-z0-9_.-])(env\.json|key\.properties)([^A-Za-z0-9_.-]|$)|\.(jks|keystore)([^A-Za-z0-9_]|$)|(^|[^A-Za-z0-9_])\.ssh([^A-Za-z0-9_]|$)|Library[\/]+Keychains|\.keychain(-db)?([^A-Za-z0-9_]|$)'
keychain_cmd='(^|[;&|(]|&&|\|\|)[[:space:]]*(sudo +)?security +(find-(generic|internet|certificate)-password|find-certificate|find-identity|dump-keychain|export|unlock-keychain|delete-[a-z-]+|add-[a-z-]+-password|set-keychain-[a-z-]+)'

if printf '%s' "$secret_cmd" | grep -Eiq "$secret_dir" || printf '%s' "$secret_cmd" | grep -Eq "$secret_file" || has "$keychain_cmd"; then
  respond deny "민감 파일·폴더 접근 금지: env.json, 서명 키(key.properties·*.jks), ~/.ssh, ~/Documents, ~/Downloads, 키체인(Library/Keychains, security 명령). 내용이 필요하면 사용자에게 대화창에 붙여 넣어 달라고 요청할 것 (CLAUDE.md \"하지 말아야 할 것\")" secret-path
fi

del_sub='(^|[;&|(]|&&|\|\|)[[:space:]]*(sudo +)?(rm|rmdir|mv)( +[^;&|]*)? +'
del_end='[\/]?["'"'"']?( |;|&|\||\)|$)'

if has "${git_sub} +clean( +[^;&|]*)? +-[A-Za-z]*[xX]" \
  || has "${del_sub}[\"']?(\.\.?[\/])*(key|android)${del_end}" \
  || has "${del_sub}[\"']?${home_dir}${del_end}" \
  || { has "find .*(-delete|-exec +rm)" && has "\.(properties|json)"; }; then
  respond deny "서명 키·env.json이 들어 있는 폴더나 gitignore 파일을 지우는 명령 금지 (git clean -x, key·android 폴더, 홈 폴더, find -delete). 지워야 하면 사용자에게 직접 요청할 것 (CLAUDE.md \"하지 말아야 할 것\")" secret-delete
fi

if has "${git_sub} +add( +[^;&|]*)? +(-A|--all|\.)( |;|&|\||$)"; then
  respond deny "git add -A / --all / . 금지. 커밋할 파일을 하나씩 지정해 add할 것 (.claude/rules/git.md)" git-add-all
fi

if has "gh +pr +merge"; then
  respond deny "PR merge는 사용자가 직접 함. AI는 merge하지 않음 (.claude/rules/git.md)" gh-pr-merge
fi

if has "${git_sub} +merge( |$)"; then
  respond ask "git merge 실행 전 사용자 확인 필요 (.claude/rules/git.md)" git-merge
fi

if has "dart +format"; then
  respond deny "dart format 금지. 사용자 파일 스타일이 바뀜 (.claude/rules/dart-style.md)" dart-format
fi

if has "${git_sub} +commit( |$)"; then
  dir=$(printf '%s' "$cmd" | sed -nE 's/.*git +-C +([^ ]+).*/\1/p')
  [ -z "$dir" ] && dir="${CLAUDE_PROJECT_DIR:-.}"
  if git -C "$dir" diff --cached --name-only | grep -q '\.dart$'; then
    out=$(cd "$dir" && flutter analyze 2>&1)
    if [ $? -ne 0 ]; then
      respond deny "flutter analyze 실패로 커밋 차단. 오류를 고친 뒤 다시 커밋할 것:
$(printf '%s' "$out" | tail -n 30)" analyze-fail
    fi
  fi
fi

if has "gh +pr +create"; then
  root="${CLAUDE_PROJECT_DIR:-.}"
  left=$(find "$root/test/screenshots" "$root/test/recordings" "$root/test/perf" -type f ! -name '.DS_Store' 2>/dev/null)
  if [ -n "$left" ]; then
    respond deny "PR 전 기록 파일을 지울 것 (.claude/rules/git.md \"PR 생성\"):
$left" pr-record-files
  fi
fi

exit 0
