# agent-personas

Generic Claude Code subagent personas, shared by every project. Each persona is one Markdown file in
`agents/` with a role, a method, standards, and a **Lessons** section of project-agnostic learnings.
Nothing here is specific to a project, person or machine.

The full design is in [docs/design.md](docs/design.md).

## Two layers

| Layer | Where | What it holds |
|---|---|---|
| Generic personas | this repo, `agents/<role>.md`, installed into `~/.claude/agents/` | role, method, standards, generic lessons |
| Project notes | each project, `docs/personas/<role>.md` | stack, data, paths, project-only lessons |
| Project-only specialists | each project, `.claude/agents/<own-name>.md` | a domain expert, with its own name |

Every generic persona starts by reading `docs/personas/<role>.md` in the current project, if it exists.

A project must never keep a same-named copy of a generic persona. Claude Code gives the project's
`.claude/agents/` priority over `~/.claude/agents/`, so a copy would shadow every later improvement.
Project-only specialists use their own names.

## Roster

Leads run as their own session and call personas as subagents.

| Name | Kind | Model | Runs |
|---|---|---|---|
| architect | lead | opus | builder, ux-specialist, data-specialist |
| growth | lead | opus | seo-specialist, content-specialist, plus the project's domain specialist |
| qa-security | lead | sonnet | e2e-tester, security-privacy-reviewer |
| builder | persona | sonnet | implements one task in its own git worktree |
| ux-specialist | persona | sonnet | interface and flow review |
| data-specialist | persona | sonnet | schemas, queries, data quality |
| seo-specialist | persona | sonnet | search audits and issues |
| content-specialist | persona | sonnet | drafts only; the owner approves publishing |
| e2e-tester | persona | sonnet | end-to-end and acceptance tests |
| security-privacy-reviewer | persona | sonnet | security and privacy review |

## Install

```sh
scripts/install.sh
claude --agent architect
```

The script copies `agents/*.md` into `${CLAUDE_AGENTS_DIR:-$HOME/.claude/agents}`. If an installed file
differs, it warns and keeps a `.bak` copy. Start any lead the same way: `claude --agent <lead>`.

## Lessons loop

Personas end each task report with one or two lessons, marked generic or project. The coordinator
triages them and promotes each by pull request. A periodic pass folds long Lessons sections into the
main rules. Details and the generic-lesson checklist: [docs/lessons.md](docs/lessons.md).

## Privacy

This repo is public, so it must contain no names of people, companies, hosts, networks, accounts,
paths or projects. Use `<owner>`, `<project>`, `<org>`.

`scripts/privacy-check.sh` runs as a pre-commit and pre-push hook. Enable it once per clone:

```sh
git config core.hooksPath .githooks
```

It runs gitleaks plus a private denylist kept outside the repo, and fails closed if either is missing.
Never bypass it with `--no-verify`.

## Licence

MIT. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
