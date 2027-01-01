# Antigravity Setup Guide

> For the latest updates, always check the official docs — see [References](#references) at the bottom.

## 1. Install Antigravity

Install the **Google Antigravity** extension (`Google.google-antigravity`) from the [VS Code Marketplace](https://marketplace.visualstudio.com/items?itemName=Google.google-antigravity) — or download the standalone app/IDE from [antigravity.google](https://antigravity.google) — and sign in with your Google account (models are provided directly through the account, with no separate provider API keys to configure). In VS Code, the extension installs the local `agy` backend automatically on first launch.

In **Settings → Permissions**, review the execution posture:

- **Permission Preset**: keep **Request Review** (default — terminal sandbox enabled, sandboxed commands run without prompting, unsandboxed/external commands ask) or **Auto** (sandboxed by default, safe reversible host commands proceed automatically while risky ones ask) rather than **Turbo** (sandbox disabled, unrestricted).
- **Allow / Ask / Deny rules**: add targeted `read_file` / `write_file` rules for sibling repos (such as `~/gitlocal/<name>`) or trusted `command` / `mcp` rules rather than loosening the global preset.

> Antigravity shares global customizations under `~/.gemini/config/` across its desktop app, IDE, IDE extensions, and CLI surfaces.

## 2. Install skills

Personal skills (`zhtmike/skills`):

```bash
mkdir -p ~/gitlocal ~/.agents/skills
git clone https://github.com/zhtmike/skills ~/gitlocal/skills
ln -sfn ~/gitlocal/skills/code-review ~/.agents/skills/code-review
ln -sfn ~/gitlocal/skills/coding-style ~/.agents/skills/coding-style
ln -sfn ~/gitlocal/skills/spike ~/.agents/skills/spike
ln -sfn ~/gitlocal/skills/propose ~/.agents/skills/propose
ln -sfn ~/gitlocal/skills/commit-gate ~/.agents/skills/commit-gate
ln -sfn ~/gitlocal/skills/conversation-gate ~/.agents/skills/conversation-gate
ln -sfn ~/gitlocal/skills/survey ~/.agents/skills/survey
ln -sfn ~/gitlocal/skills/self-learn ~/.agents/skills/self-learn
```

> `~/.agents/skills/` is the cross-tool Agent Skills directory — Antigravity loads it globally across workspaces alongside other harnesses (progressive disclosure: only names and descriptions load upfront; full `SKILL.md` bodies load on activation). `~/.gemini/config/skills/` is the Antigravity-specific global directory and takes precedence over `~/.agents/skills/` when names match. Symlinks keep `git -C ~/gitlocal/skills pull --ff-only` as the single source of truth; skip the clone if `~/gitlocal/skills` already exists.
>
> Workspace-specific skills live under `<repo>/.agents/skills/<name>/SKILL.md` and take priority over global skills.

## 3. Install CLI tools

CLIs complement the MCP servers (step 4): help output is read on demand at zero upfront context cost. Install priority: homebrew → conda-forge → PyPI/npm.

```bash
brew install gh node ripgrep fd jq fzf tree ast-grep coreutils
conda install -c conda-forge huggingface_hub            # fallback: pip install huggingface_hub
```

> Toolbox: `rg` fast search · `fd` find · `jq` JSON · `fzf` fuzzy filter · `tree` directory overview · `ast-grep` structural search/replace · `timeout` (coreutils) bounds long-running commands.

Login each CLI (env vars are the non-interactive equivalent — enough to put the exports in `~/.zshrc`):

```bash
gh auth login           # or export GH_TOKEN="<YOUR_GH_TOKEN>"    (browser OAuth, or a read-only fine-grained PAT — see note)
hf auth login           # or export HF_TOKEN="<YOUR_HF_TOKEN>"    (huggingface.co/settings/tokens)
```

> `gh auth login`'s keyring credential is an OAuth token with account-wide scopes — the machine's write credential, working where organizations block classic PATs. Keep it on personal single-user machines only. Where shared servers and cluster nodes need `gh`, give it a read-only ceiling instead: `export GH_TOKEN="<YOUR_READONLY_PAT>"` with a fine-grained PAT scoped read-only to Contents, Issues, Pull requests, and Actions.

## 4. Add MCP servers

Add the eight Streamable HTTP servers — `gh` (GitHub read-only; [fine-grained PAT](https://github.com/settings/personal-access-tokens/new) scoped read-only to Contents, Issues, Pull requests, and Actions across All repositories), `context7` (library docs; [context7.com/dashboard](https://context7.com/dashboard)), `websearch` (Exa; [exa.ai](https://exa.ai)), `zai_search` / `zai_reader` / `zread` (Z.AI Coding Plan; [z.ai/manage-apikey/account](https://z.ai/manage-apikey/account)), `gh_grep` ([grep.app](https://grep.app), no auth), and `hf` (Hugging Face Hub; read token at [huggingface.co/settings/tokens](https://huggingface.co/settings/tokens)).

```bash
mkdir -p ~/.gemini/config
```

`~/.gemini/config/mcp_config.json`:

```json
{
  "mcpServers": {
    "gh": {
      "url": "https://api.githubcopilot.com/mcp/",
      "headers": {
        "Authorization": "Bearer <YOUR_GITHUB_PAT>",
        "X-MCP-Toolsets": "context,issues,pull_requests,repos,actions",
        "X-MCP-Readonly": "true",
        "Accept": "application/json, text/event-stream"
      }
    },
    "context7": {
      "url": "https://mcp.context7.com/mcp",
      "headers": {
        "Authorization": "Bearer <YOUR_CONTEXT7_API_KEY>",
        "Accept": "application/json, text/event-stream"
      }
    },
    "websearch": {
      "url": "https://mcp.exa.ai/mcp",
      "headers": {
        "Authorization": "Bearer <YOUR_EXA_API_KEY>",
        "Accept": "application/json, text/event-stream"
      }
    },
    "zai_search": {
      "url": "https://api.z.ai/api/mcp/web_search_prime/mcp",
      "headers": {
        "Authorization": "Bearer <YOUR_ZAI_API_KEY>",
        "Accept": "application/json, text/event-stream"
      }
    },
    "zai_reader": {
      "url": "https://api.z.ai/api/mcp/web_reader/mcp",
      "headers": {
        "Authorization": "Bearer <YOUR_ZAI_API_KEY>",
        "Accept": "application/json, text/event-stream"
      }
    },
    "zread": {
      "url": "https://api.z.ai/api/mcp/zread/mcp",
      "headers": {
        "Authorization": "Bearer <YOUR_ZAI_API_KEY>",
        "Accept": "application/json, text/event-stream"
      }
    },
    "gh_grep": {
      "url": "https://mcp.grep.app"
    },
    "hf": {
      "url": "https://huggingface.co/mcp",
      "headers": {
        "Authorization": "Bearer <YOUR_HF_TOKEN>",
        "Accept": "application/json, text/event-stream"
      }
    }
  }
}
```

```bash
chmod 600 ~/.gemini/config/mcp_config.json
```

> `~/.gemini/config/mcp_config.json` does **not** expand `${VAR}` in `headers` — literal placeholders fail auth (`401 Unauthorized` on `hf`, non-JSON-RPC auth error on Z.AI endpoints). Write resolved tokens locally and lock file permissions to `0600`.
>
> Restart Antigravity after editing `mcp_config.json` on disk so updated credentials reload cleanly. Antigravity caches discovered schemas under `~/.gemini/antigravity/mcp/<server>/` and lazy-loads MCP tools by default; `context7` is also available as a Marketplace plugin if you prefer UI-managed setup.
>
> `gh` keeps `X-MCP-Readonly: true` and `X-MCP-Toolsets: context,issues,pull_requests,repos,actions` so GitHub MCP stays read-only and scoped while writes remain gated via `gh` CLI. Keep `Accept: application/json, text/event-stream` on the authenticated endpoints (`hf` and `websearch` return HTTP 406 and the three Z.AI endpoints return HTTP 400 without it).
>
> Mainland Z.AI accounts use `open.bigmodel.cn` instead of `api.z.ai`. Z.AI endpoints rate-limit per account (`1302`/HTTP 429) independently of quota windows: single lookups only — parallel `/survey` fan-out stays on `websearch`.

## 5. Add global guidance

```bash
mkdir -p ~/.gemini/config/rules
```

`~/.gemini/config/rules/guidance.md`:

```markdown
---
trigger: always_on
---

# Guidance

When two loaded layers conflict, the nearer-the-work layer's policy wins; a farther layer's machine-capability facts are floors — a nearer layer may tighten them, never loosen; a standing conflict is a defect to fix at its owner.

## Tool selection order

1. Local codebase → the repo's typechecker/linter first for callers, types, dead code; then `rg`/`fd` + read; `ast-grep` for structural queries — scope searches to the repo or known subtrees; outside sweeps and unscoped globs are out.
2. Dependency internals → local-first: `~/gitlocal/<name>`; uncloned → `zread`, else `gh`.
3. Library docs → `context7`; usage examples → `gh_grep`; GitHub issues/PRs/CI → `gh`; papers and Hub lookups → `hf`.
4. Current/external → `websearch` for parallel fan-out, `zai_search`/`zai_reader` for single lookups and CN sources, else `search_web`.

## Delegation — subagents

- Localized edits with known targets stay inline; delegate self-contained exploration, broad surveys, and fresh reviews so the main session keeps judgment and clean context.
- Briefs carry goal, scope, deliverable, and exclusions; test subagents get only the covering subset; fast-tier subagents execute plans, not goals (decomposition and judgment stay in the brief).
- Tier by job: routine recon and mechanical checks use fast tier; substantive investigation, complex edits, and verdict-gating reviews (design-grade artifacts, unsettleable reads, blocking findings) use main tier.
- Research and review subagents stay read-only (`research`); parallel edits take a separate workspace (`share`/`branch`, not `inherit`) and never commit or push — the parent inspects, verifies, and lands the change.

## Workflow

Duties: plan, implement, verify. One session, one coherent change — no speculative scope or drive-by cleanups.

- Non-trivial work: write a plan artifact before editing — execution steps and pointers only; link an anchored design, never copy its contract.
- Stage flow: one task proceeds through its stages — investigate, design, prove, finish, gate each commit — without asking to continue between stages; the asks are design acceptance, external actions, and genuine unresolvable ambiguity.
- Ambiguity brake (main session): when ≥ 2 material design/scope forks survive one bounded recon pass, stop simulating unchosen paths in reasoning — state settled facts, each fork's one-line trade-off, and resolve in one check-in (recommendation first, or one plain question). Clear tasks keep full reasoning and recon.
- Stage completion is not task wind-down: wind down only when the task is settled — delivered and verified, nothing pending on the session — or when the session ends with it unmet.
- A session ends with its loops closed: every open item is done, blocked with the blocker named, or handed to the user as a decision — agent deferral without a blocker is not a finish.
- No preamble, no flattery, honest pushback — verdicts flip only on named new evidence, never on mere pushback; an owner's call gets at most one course-correction, then deference; "no action needed" is terminal — re-asking is not evidence.
```

> Rules under `~/.gemini/config/rules/*.md` use `trigger: always_on` frontmatter to load unconditionally across every workspace. Standalone `~/.gemini/GEMINI.md` is plain markdown with no frontmatter (Antigravity's `user_global` slot — reserved for machine profiles; see [machines/README.md](../machines/README.md)).
>
> Workspace rules (`GEMINI.md`, `AGENTS.md`, `.agents/rules/*.md`) walk up from the working directory to the repository root (`.git`) only — they do not walk up to `$HOME`.
>
> Trim payloads from contradicted and duplicated lines first — a line naming a concrete observed failure survives a trim; length alone is not the axis.

## 6. Verify

Start a new Antigravity conversation in any git workspace and verify:

1. Global rules loaded → `~/.gemini/config/rules/guidance.md` (`# Guidance`) and `~/.gemini/GEMINI.md` (if a machine profile is installed) both appear in active rules alongside the repo's own `AGENTS.md`/`GEMINI.md`.
2. Skills discovered → "List your non-builtin skills" reports all eight: `code-review`, `coding-style`, `spike`, `propose`, `commit-gate`, `conversation-gate`, `survey`, `self-learn`.
3. MCP servers connected → **Plugins → Installed → MCP Servers** (Antigravity App, under the **Software Engineering** layout), **... → MCP Servers** (Antigravity IDE side panel), or `/mcp` (CLI) shows all eight servers (`gh`, `context7`, `websearch`, `zai_search`, `zai_reader`, `zread`, `gh_grep`, `hf`) connected without errors, and all eight appear in the agent's MCP server listing.
4. CLI auth → `gh auth status` and `hf auth whoami` succeed (note that networked CLI calls request approval under **Request Review**).
5. Smoke test → invoke `/survey` on a small topic (parallel read-only `research` subagents, one synthesized answer) or ask to review a diff (single fresh read-only review subagent).

## References

- [Antigravity Docs](https://antigravity.google/docs)
- [VS Code Extension](https://antigravity.google/docs/ide/extensions/vscode)
- [Rules](https://antigravity.google/docs/rules)
- [Skills](https://antigravity.google/docs/skills)
- [MCP](https://antigravity.google/docs/mcp)
- [Context7](https://github.com/upstash/context7)
- [Exa](https://exa.ai)
- [GitHub MCP Server](https://github.com/github/github-mcp-server)
- [grep.app](https://grep.app)
- [Hugging Face MCP](https://github.com/huggingface/hf-mcp-server)
- [Z.AI MCP Docs](https://docs.bigmodel.cn/cn/coding-plan/mcp/search-mcp-server)
- [Skills Repo](https://github.com/zhtmike/skills)
