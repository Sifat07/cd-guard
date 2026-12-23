#!/usr/bin/env bash
# Run: bash test.sh
H=$(dirname "$0")/cd-guard.sh pass=0 fail=0
t() { # allow|deny command [tool]
  local got=allow out
  out=$(jq -n --arg c "$2" --arg t "${3:-Bash}" '{tool_name:$t,tool_input:{command:$c}}' | bash "$H")
  [[ $(jq -r '.hookSpecificOutput.permissionDecision // empty' <<<"$out") == deny ]] && got=deny
  if [[ $got == "$1" ]]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL want $1, got $got: $2"; fi
}
t deny  'cd app && npm test'
t deny  'cd /srv/app; grep -r foo .'
t deny  '  cd "my app" && ls'
t deny  $'cd app\nnpm test'
t allow 'cd app'
t allow $'cd app\n'
t allow 'git -C app status'
t allow 'ls app && echo done'
t allow 'git commit -m "cd app && npm test"'
t allow '(cd app && npm test)'
t allow 'cdk deploy && echo ok'
t allow 'cd app && ls' Read
[[ -z $(echo 'not json' | bash "$H" 2>&1) ]] && pass=$((pass+1)) || { fail=$((fail+1)); echo 'FAIL bad input'; }
echo "$pass passed, $fail failed"; ((fail == 0))
