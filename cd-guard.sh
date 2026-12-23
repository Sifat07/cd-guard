#!/usr/bin/env bash
# Claude Code PreToolUse hook (Bash): refuse commands that start with `cd <dir> && ...`,
# so the agent retries with absolute paths instead of stopping at a permission prompt.
# Needs bash 3.2+ and jq. If jq is missing or the input can't be read, the command is allowed.
cmd=$(jq -r 'select(.tool_name == "Bash") | .tool_input.command // empty' 2>/dev/null) || exit 0

# `cd`, a directory, then `;`, `&&` or a new line with more to run. A lone `cd <dir>` is fine.
re=$'^[[:space:]]*cd[[:blank:]]+[^;&|\n]+(;|&&|\n)[[:space:]]*[^[:space:]]'
[[ $cmd =~ $re ]] || exit 0

jq -n '{hookSpecificOutput: {
  hookEventName: "PreToolUse",
  permissionDecision: "deny",
  permissionDecisionReason: "Blocked: do not start a command with `cd <dir> &&`, `cd <dir>;` or a `cd` line. Run it with absolute paths, or use the tool'"'"'s own directory flag (`git -C <dir>`, `pnpm --dir <dir>`, `make -C <dir>`)."
}}'
