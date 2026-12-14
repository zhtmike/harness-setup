# Antigravity Setup Guide

> For the latest updates, always check the official docs — see [References](#references) at the bottom.

## 1. Install Antigravity

Download and install Antigravity from [antigravity.google](https://antigravity.google) and sign in with your Google account — models are provided directly through the account, with no separate provider API keys to configure.

In **Settings**, review the default execution posture:

- **Terminal Sandbox**: keep enabled so commands default to workspace-scoped isolation without prompting on routine local reads and checks.
- **Non-Workspace File Access**: set according to how you want sibling repos (such as `~/gitlocal/<name>`) accessed — `ask` prompts on demand, `allow` skips the prompt.
- **Tool Execution Policy**: keep approval-gated for unsandboxed or external actions rather than blanket auto-proceed.

> Antigravity shares global customizations under `~/.gemini/config/` across its desktop app, IDE, and CLI surfaces.

## 2. Install skills

Personal skills (`zhtmike/skills`):

```bash
mkdir -p ~/gitlocal ~/.gemini/config/skills
git clone https://github.com/zhtmike/skills ~/gitlocal/skills
ln -sfn ~/gitlocal/skills/code-review ~/.gemini/config/skills/code-review
ln -sfn ~/gitlocal/skills/coding-style ~/.gemini/config/skills/coding-style
ln -sfn ~/gitlocal/skills/spike ~/.gemini/config/skills/spike
ln -sfn ~/gitlocal/skills/propose ~/.gemini/config/skills/propose
ln -sfn ~/gitlocal/skills/commit-gate ~/.gemini/config/skills/commit-gate
ln -sfn ~/gitlocal/skills/conversation-gate ~/.gemini/config/skills/conversation-gate
ln -sfn ~/gitlocal/skills/survey ~/.gemini/config/skills/survey
ln -sfn ~/gitlocal/skills/self-learn ~/.gemini/config/skills/self-learn
```

> `~/.gemini/config/skills/` is Antigravity's global skills discovery directory (progressive disclosure — only names and descriptions load upfront; full `SKILL.md` bodies load on activation). Symlinks keep `git -C ~/gitlocal/skills pull --ff-only` as the single source of truth; skip the clone if `~/gitlocal/skills` already exists.
>
> Workspace-specific skills live under `<repo>/.agents/skills/<name>/SKILL.md` and take priority over global skills.

## 3. Install CLI tools

CLIs keep tool schemas out of the system prompt: help output is read on demand at zero upfront context cost. Install priority: homebrew → conda-forge → PyPI/npm.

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
>
> `gh`/`hf` CLIs plus Antigravity's built-in web search and browser automation already cover the baseline without extra server connections, tokens, or shared customization budget overhead. Add optional Streamable HTTP or Stdio MCP servers in `~/.gemini/config/mcp_config.json`, or install vetted integrations (such as Context7) from the Marketplace when needed.

## 4. Add global guidance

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
2. Dependency internals → local-first: `~/gitlocal/<name>`; uncloned → `gh` CLI (or `search_web` for public docs).
3. GitHub issues, PRs, CI → `gh` CLI; Hugging Face models, datasets, papers → `hf` CLI.
4. Everything else current/external → installed docs/MCP plugins first when available, else `search_web`.

## Delegation — subagents

- Localized edits with known targets stay inline; delegate self-contained exploration, broad surveys, and fresh-context reviews so the main session keeps judgment and clean context.
- Briefs carry goal, scope, deliverable format, and exclusions; test subagents get only the covering subset; fast-tier subagents execute plans, not goals (decomposition and judgment stay in the brief).
- Tier with the job: routine recon and mechanical checks use the fast tier; substantive investigation, complex implementation, and verdict-gating reviews (design-grade artifacts, unsettleable reads, or blocking findings) use the main tier.
- Research and review subagents stay read-only (`research`); parallel implementation takes a separate workspace (`share`/`branch`, not `inherit`) and never commits or pushes — the parent inspects, verifies, and lands the change.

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

## 5. Verify

Start a new Antigravity conversation in any git workspace and verify:

1. Global rules loaded → `~/.gemini/config/rules/guidance.md` (`# Guidance`) and `~/.gemini/GEMINI.md` (if a machine profile is installed) both appear in active rules alongside the repo's own `AGENTS.md`/`GEMINI.md`.
2. Skills discovered → "List your non-builtin skills" reports all eight: `code-review`, `coding-style`, `spike`, `propose`, `commit-gate`, `conversation-gate`, `survey`, `self-learn`.
3. CLI auth → `gh auth status` and `hf auth whoami` succeed (note that networked CLI calls request approval when Terminal Sandbox is on).
4. Smoke test → invoke `/survey` on a small topic (parallel read-only `research` subagents, one synthesized answer) or ask to review a diff (single fresh read-only review subagent).

## References

- [Antigravity Docs](https://antigravity.google/docs)
- [Rules & Workflows](https://antigravity.google/docs/rules-workflows)
- [Skills](https://antigravity.google/docs/skills)
- [MCP](https://antigravity.google/docs/mcp)
- [Skills Repo](https://github.com/zhtmike/skills)
