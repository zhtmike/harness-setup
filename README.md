# zhtmike/harness-setup

Personal setup guides for the coding-agent harnesses I run — one `<harness>/README.md` per directory. This is the standing home: a new harness gets a new directory; a retired harness's directory gets deleted.

The workflow's layers, each repo self-contained: this repo (environment setup — installs and wires the rest, carries the agent-context payloads), `zhtmike/skills` (portable judgment and best practices — installed on every harness), `pi-kit` (personal hard-boundary tools and a public Buildkite build reader — pi-only, git-installed, never published), `pi-minimal-dispatch` (public dispatch extension — npm, pi-only). Pi's guide wires the two extensions; the shared skills step installs the skills everywhere; all four are usable by anyone.

The guides share a deliberate spine (install → providers → MCP servers → AGENTS.md guidance → skills → verify) and diverge in harness specifics.

## Guides

| Harness | Guide |
|---|---|
| `antigravity` | [antigravity/README.md](antigravity/README.md) |
| `pi` | [pi/README.md](pi/README.md) |

## Machine profiles

Machine-scoped agent guidance, one payload doc per machine — [machines/](machines/README.md).

## Checks

`scripts/check-markdown.sh` lints the markdown for the three defects guide edits accumulate — blockquote paragraphs fused by consecutive `> ` lines (a bare `>` line must separate them), tab characters, trailing whitespace. Run it over the edited files before committing; no arguments checks every tracked `*.md`. CI runs it on every push.

```bash
scripts/check-markdown.sh                 # every tracked *.md
scripts/check-markdown.sh pi/README.md
```

## Provenance

Imported 2026-10-05 from three gists, byte-identical, histories squashed (gist commits carry no messages). Source gists deleted after import; this table is the surviving record:

| Harness | Source gist | Commits | Active |
|---|---|---|---|
| `pi` | `5a52e694b1be4f5d9617e368688167f5` | 10 | 2026-09-23 → 2026-10-02 |
| `opencode` | `88c16407234edfb9d50bcf4f119e8569` | 31 | 2026-07-28 → 2026-10-02 |
| `zcode` | `fdf7ba806c7b47c4e334495f0e9e4a06` | 5 | 2026-08-27 → 2026-10-02 |
