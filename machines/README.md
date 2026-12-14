# Machine profiles

One payload doc per machine — the machine-scoped agent guidance that every harness on that machine should carry. The payload is harness-agnostic wording and loads into agent context verbatim, so install notes and local state live here, never in the payload.

## MacBook (macOS) — [macbook.md](macbook.md)

pi reads `AGENTS.md` from the working directory's ancestors up to the filesystem root, merging every level found, so one symlink covers every workspace under `$HOME`:

```bash
ln -sfn ~/gitlocal/harness-setup/machines/macbook.md ~/AGENTS.md
```

Antigravity's workspace rule walk stops at the repository root (`.git`) rather than `$HOME`, so global machine guidance symlinks to its plain-markdown `user_global` slot:

```bash
mkdir -p ~/.gemini
ln -sfn ~/gitlocal/harness-setup/machines/macbook.md ~/.gemini/GEMINI.md
```

Non-default local state (default values are never recorded):

- pi `~/.pi/agent/settings.json` carries `hideThinkingBlock: true` beyond the guide payload.
- `~/.ssh/config` routes `github.com` through `ssh.github.com:443` — this network blocks ssh port 22, so every git push fails without the reroute.

## Support scripts

`scripts/git-pull-all.sh` pulls every git repo directly under a base dir (default `~/gitlocal/`) to its remote default branch, preferring the `official` remote over `origin` and skipping dirty trees. Install so the canonical invocation path keeps working:

```bash
ln -sfn ~/gitlocal/harness-setup/scripts/git-pull-all.sh ~/gitlocal/git-pull-all.sh
```
