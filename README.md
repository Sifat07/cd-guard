# cd-guard

A small Claude Code hook that stops the agent from starting a command with `cd <dir> && ...`.

## Why

Claude Code can ask for permission on these commands, for example when `cd` is combined with `git` or leads outside the working folder. If nobody is at the keyboard, the agent waits. One of my helper agents sat for 59 minutes on a `cd` followed by a `grep`.

This hook refuses the command at once and tells the agent why, so it can retry with an absolute path or a flag such as `git -C <dir>`.

## Install

You need `bash` and `jq`. Without `jq`, the hook lets every command through.

1. Save `cd-guard.sh` as `~/.claude/hooks/cd-guard.sh`.
2. Add this to `~/.claude/settings.json`. If you already have a `PreToolUse` list, add just the object containing `"matcher"` to it.

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "bash ~/.claude/hooks/cd-guard.sh", "timeout": 10 }
        ]
      }
    ]
  }
}
```

## What it does

| Command | Result |
|---|---|
| `cd app && npm test` | refused |
| `cd app; npm test` | refused |
| `cd app` on one line, `npm test` on the next | refused |
| `cd app` | allowed |
| `git -C app status` | allowed |
| `(cd app && npm test)` | allowed |

It also refuses some commands that Claude Code would have run without asking, such as `cd` into a folder inside your project. That keeps the rule simple.

This is a convenience, not a security control: it only looks at how the command starts.

## Test

```
bash test.sh
```

## License

MIT. See `LICENSE`.
