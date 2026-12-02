# Closing comments and the hand-off prompt

The tracker is the run's record. A ticket's closing comment is its decision log, the whole-branch review comment logs step 6, and the hand-off prompt points at those comments rather than repeating them.

## A ticket's closing comment

```markdown
Landed in `<sha>` on `<work branch>`.

**Gates at `<sha>`:** <each command and its pass/fail line>

| Review | Model | Verdict | Fixed | Skipped (why) |
|---|---|---|---|---|
| Standards | | | | |
| Spec | | | | |
| Adversarial | | | | |

**Defaults**

| Decision | Why | Evidence |
|---|---|---|
| | | `<sha>` / `file:line` |

**Overrides the spec:** <each default that departs from the spec, or "none">
**Gaps:** <each review that never returned, or "none">
```

## The whole-branch review comment

Post it on the spec issue at the end of step 6.

```markdown
Whole-branch review of `<work branch>` at `<reviewed sha>`, against `<target>`.

**Result:** complete at `<work branch tip sha>` | not complete: <each gap, or the red gate and the branch `review/<spec>-whole-branch` holding the unlanded fixes>

**Gates at `<tip sha>`:** <each command and its pass/fail line>

| Review | Model | Verdict | Fixed | Skipped (why) |
|---|---|---|---|---|
| Standards | | | | |
| Spec | | | | |
| Correctness | | | | |
```

## The hand-off prompt

Post it on the spec issue and give it to the owner. It starts a fresh session for the owner's part of the work.

```markdown
Finish spec #<n> on branch `<work branch>` (check it out; don't cut a new one).
Model: <the session model the repo's agent instructions name; when they name none, the model this run used>.

Follow the **Finish** heading of the Development workflow in `<CLAUDE.md | AGENTS.md>`.

- Spec: #<n>. Sequencing plan and per-ticket logs: the comments on #<n> and on each ticket.
- Tickets landed: #<n> `<sha>`, #<n> `<sha>`, …
- Gate baseline at `<tip sha>`: <each command and result>.
- <"Whole-branch review complete at `<tip sha>`." | "Whole-branch review not complete: <why>."> Details: the whole-branch review comment on #<n>.

## Attention

- **Confirm these defaults that override the spec:** <ticket, decision, why>, or "none".
- **Judgement findings the fixers skipped:** <ticket or "whole branch", finding, why>, or "none".
- **Gaps:** <reviews that never returned>, or "none".
- **Stops hit:** <what, and what the owner did>, or "none".
```
