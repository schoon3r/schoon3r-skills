# schoon3r skills

> ## Credit where it is due
>
> **This plugin stands on the work of two people. Almost everything good in it is theirs.**
>
> - **[Matt Pocock](https://github.com/mattpocock)** wrote the skills this repository is built from: [mattpocock/skills](https://github.com/mattpocock/skills). Grilling, domain modelling, spec and ticket flows, TDD, code review, and the thinking behind them are his. This repository is an import of his, with his full git history. Join his [newsletter](https://www.aihero.dev/s/skills-newsletter) to follow the originals.
> - **[Lauren Tan](https://github.com/poteto)** wrote [pstack](https://github.com/cursor/plugins/tree/main/pstack). The way `start` keeps agents unblocked, makes them prove their work, and runs its reviewers comes from her principles: *never block on the human*, *prove it works*, *show me your work*, and the `swarm` review contract.
>
> Both are MIT-licensed. Their copyright notices are kept in [`LICENSE`](LICENSE) and [`NOTICE.md`](NOTICE.md). This is a personal remix, **not affiliated with or endorsed by either of them**. If something here is broken, it is my change that broke it: report it here, not to them.

## What this is

Matt Pocock's engineering skills, as one Claude Code plugin named `schoon3r`, with three changes:

1. **`/schoon3r:start`**, a new orchestrator. One run takes an idea through grilling, a spec and tickets, a sequencing plan you approve once, and then every ticket built test-first, reviewed three ways, fixed and closed by fresh subagents, one at a time, then the whole branch reviewed and fixed the same way. It pauses only for irreversible steps, and ends by writing the prompt for the session where you smoke-test and ship it.
2. **`/schoon3r:setup` does more.** Every repo gets a seeded `GLOSSARY.md`, a `CODING_STANDARDS.md`, and a development workflow from one of three presets: `solo`, `team` or `github-flow`.
3. **Five skills are renamed**, and the skill calls inside skill text are namespaced (`schoon3r:tdd`), so a built-in or another plugin never captures them. See [`UPSTREAM.md`](UPSTREAM.md) for the full map.

**How to use it:** [`HOW-TO-USE.md`](HOW-TO-USE.md) lists every entry point, what each one runs end to end, where a run can pause, and how to pick it up again.

## Install

In Claude Code:

```
/plugin install schoon3r --marketplace schoon3r/schoon3r-skills
```

Or from a terminal:

```bash
claude plugin marketplace add schoon3r/schoon3r-skills
```

```bash
claude plugin install schoon3r@schoon3r
```

If you also have Matt's plugin installed, uninstall it, or you will see most skills twice:

```bash
claude plugin uninstall mattpocock-skills@claude-plugins-official
```

Then, once per repo, run `/schoon3r:setup`.

## The skills

**User-invoked** (you type them):

| Skill | What it does |
|---|---|
| `start` | One run from an idea to implemented, reviewed, closed tickets and a reviewed branch |
| `setup` | Configure a repo: tracker, labels, glossary, coding standards, workflow preset |
| `ask` | Which skill or flow fits your situation |
| `grill-with-docs` | A relentless interview that also writes the glossary and decision records |
| `triage` | Move incoming issues through triage roles |
| `wayfinder` | Chart a huge, foggy effort as a map of decision tickets |
| `improve-codebase-architecture` | Find deepening opportunities in a codebase |
| `retro` | Suggest environment improvements after a session |
| `grill-me`, `handoff`, `teach`, `to-questionnaire`, `wait-what` | Productivity skills, unchanged from Matt's |

**Model-invoked** (the agent reaches for them, and so can you):

| Skill | What it does |
|---|---|
| `spec` | Turn the conversation into a spec on the issue tracker |
| `tickets` | Break a spec into tracer-bullet tickets with blocking links |
| `implement` | Build a ticket test-first, then review it |
| `tdd` | Red-green-refactor, one vertical slice at a time |
| `review` | Two-axis review of a diff: Standards and Spec |
| `grilling`, `domain-modeling`, `codebase-design` | The interview and vocabulary layers underneath |
| `diagnosing-bugs`, `prototype`, `research`, `pr`, `wizard`, `writing-for-agents` | Unchanged from Matt's |

## Staying in sync with Matt's skills

Once a month the upstream changes are merged by hand. [`UPSTREAM.md`](UPSTREAM.md) has the procedure and the rename map.

## License

MIT. See [`LICENSE`](LICENSE) and [`NOTICE.md`](NOTICE.md).
