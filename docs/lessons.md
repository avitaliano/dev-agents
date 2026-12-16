# Lessons loop

What a persona learns in one project should improve it in every later one, without leaking anything
private.

## 1. Capture

Each persona ends a task report with one or two lessons. Each lesson is marked:

- **generic**: true in any project (a method, a pitfall, a check worth running).
- **project**: depends on a project's stack, data, paths or people.

A lesson says what happened, what to do next time, and why. If unsure, mark it project.

## 2. Triage

The coordinator reads the reports and sorts the lessons. It drops duplicates and anything vague.

## 3. Promote, by pull request

| Marked | Goes to | Notes |
|---|---|---|
| project | `docs/personas/<role>.md` in that project | normal review in that project |
| generic | `agents/<role>.md`, **Lessons** section, in this repo | rewritten first; must pass `scripts/privacy-check.sh` |

Never promote by editing the installed copy in `~/.claude/agents/`; the next install overwrites it.

## 4. Lessons pass

At the end of each feature, or weekly, fold long Lessons sections into the persona's Method or
Standards. Merge overlapping lessons, delete ones that no longer hold, and keep Lessons for recent,
unproven items. Open it as a pull request like any other change.

## Checklist for a generic lesson

- [ ] Names no project, person, company, host, network, account or file path. Use `<owner>`, `<project>`, `<org>`.
- [ ] Holds without knowing the stack it came from; if it needs the stack, make it project.
- [ ] Written as an instruction ("Check X before Y"), not a story.
- [ ] One to three lines, with the reason.
- [ ] Not already covered by Method or Standards in the same file.
- [ ] Contains no secrets, URLs, tokens or example data from a real project.
- [ ] `scripts/privacy-check.sh` passes; never use `--no-verify`.
