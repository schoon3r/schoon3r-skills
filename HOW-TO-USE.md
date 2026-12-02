# How to use schoon3r

This file is only about using the plugin: what to type, what happens, where a run can pause, and how to pick it up again. For installing it, see `README.md`.

Every command is typed in Claude Code. `#N` means an issue number on the repo's tracker.

**In Claude Desktop, type the command in full.** The slash menu may not suggest `/schoon3r:` commands, because the plugin is installed locally rather than synced from claude.ai, but `/schoon3r:start` and the rest run when typed out and sent. A session picks up a newly installed plugin only when it starts, so start a new session after installing or updating, rather than reopening an old one.

## Before anything else, once per repo: `/schoon3r:setup`

It asks a few questions, one section at a time, and writes:

| It writes | What for |
|---|---|
| `docs/agents/issue-tracker.md` | Where issues live (GitHub, GitLab, local files) |
| `docs/agents/triage-labels.md` | The label strings `triage` applies |
| `docs/agents/domain.md` | Where the glossary and decision records live |
| `GLOSSARY.md` | The repo's domain terms, seeded from the code. You confirm each one. |
| `CODING_STANDARDS.md` | The rules every review checks code against |
| `## Development workflow` in `CLAUDE.md` / `AGENTS.md` | How work moves here, from a preset you pick: `solo`, `team` or `github-flow`. It has five headings: **Branches, Gates, Landing, Finish, Stops**. |

Skills it calls: `schoon3r:domain-modeling` (for the glossary format).

`/schoon3r:start` refuses to run until all of this exists. Re-run `setup` to change preset.

---

## The main entry point: `/schoon3r:start <idea | #issue | #spec>`

One **run** takes an idea to every ticket implemented, reviewed and closed. You take part in the first half (answering questions, approving the plan). After that it works on its own, and stops only for an irreversible step or a dead end.

### What it runs, end to end

| Step | What happens | Skills it calls | Who is involved |
|---|---|---|---|
| 1. Check | Confirms `setup` has run, cuts or checks out the work branch, records the gate baseline (a red baseline is a stop) | none | the agent |
| 2. Grill | Interviews you until every decision is made; writes new terms to `GLOSSARY.md` and decisions to the decision records | `schoon3r:grilling`, `schoon3r:domain-modeling`, `schoon3r:prototype` (for UI or state questions) | **you answer** |
| 3. Spec and tickets | Publishes the spec, then the tickets with blocking links, in the same context window | `schoon3r:spec`, `schoon3r:tickets` | **you confirm** the test seams and the breakdown |
| 4. Sequencing plan | Orders the tickets and finds **collisions** (two tickets touching the same files, migrations or counts), turning each into a blocking link | none | **you approve, once** |
| 5. Build, per ticket, one at a time | Implementer subagent builds it test-first in its own worktree → three reviews (Standards, Spec, adversarial) → fixer subagent → the agent re-runs the gates itself → lands it and closes the ticket with a log of every choice made | implementer: `schoon3r:tdd`; reviews: `schoon3r:review` plus an adversarial subagent | the agent |
| 6. Whole-branch review | Fresh reviewers check what the tickets add up to (Standards, Spec, correctness) → fixer subagent → the agent re-runs the gates itself → lands the fixes and posts the results on the spec issue | `schoon3r:review` plus a correctness subagent | the agent |
| 7. Hand off | Writes the prompt for the finishing session and posts it on the spec issue | none | the agent |

After the plan is approved, every choice the agent makes is a **default**: it takes its own recommendation and logs it in the ticket's closing comment. A default that departs from the spec is flagged for you to confirm in the finishing session.

### Breakpoints, and how to pick up from each

A run can stop at any of these points. To pick up, type `/schoon3r:start #<spec>`: it reads the tracker and resumes at the first step not yet done.

| Breakpoint | What it means | How to pick up | What runs after pick-up |
|---|---|---|---|
| **Setup missing, or a red baseline** | Step 1 found no glossary, standards or workflow section, or the gates already fail before any change | `/schoon3r:setup`, or fix the failing gates (or list them as known under **Gates**), then `/schoon3r:start` again | The whole run from step 1 |
| **Session ended while grilling** | Nothing is on the tracker yet. Terms and decisions already written are kept | `/schoon3r:start <idea | #issue>` | From step 1; grilling re-reads the glossary and decision records, so settled points go faster |
| **Spec published, no tickets** | Step 3 stopped halfway | `/schoon3r:start #<spec>` | `schoon3r:tickets`, then steps 4 to 7 |
| **Tickets published, no plan** | Step 4 not done or not approved | `/schoon3r:start #<spec>` | The plan for your approval, then steps 5 to 7 |
| **Plan approval** | The run's one designed pause | Approve it in the chat | Steps 5 to 7 with no further questions |
| **A stop**: deploy, deleting data, force-push, secrets, a message outside the run, or a stop your repo adds | The agent needs you for something irreversible. It comments on the ticket what it needs | Do or approve the thing, then `/schoon3r:start #<spec>` | Step 5 from the open ticket, then steps 6 and 7 |
| **A dead end** | A ticket's implementer reported it blocked, or its gates are still red after two fixers. Its branch and worktree are kept | Look at the ticket comment, fix or re-scope it, then `/schoon3r:start #<spec>` | That ticket from its review (5.3), then the remaining tickets and steps 6 and 7 |
| **Session ended mid-ticket** | The tracker shows which tickets are closed; the open one may have a worktree | `/schoon3r:start #<spec>` | Gates re-run at the branch tip, then that ticket (from review if its worktree exists), the rest, and steps 6 and 7 |
| **All tickets closed, no hand-off** | Step 6 or 7 not done | `/schoon3r:start #<spec>` | Step 6 from the start if its review comment is missing, then step 7 |
| **Run finished** | The hand-off prompt is on the spec issue | Open a **fresh session** and paste the prompt | The finishing session, below |

## The finishing session (paste the hand-off prompt)

Not a skill: a fresh session that follows the **Finish** heading of your repo's workflow. When the hand-off says the whole-branch review is complete at the branch tip, it skips straight past the review; a small fix from `/schoon3r:implement` gets the full review here. What it does depends on the preset:

| Preset | Finish |
|---|---|
| `solo` | Whole-branch review, unless already complete (`schoon3r:review` against `main` plus a cold reviewer) → fix → deploy → you smoke-test → merge → cleanup → offer `schoon3r:retro` |
| `team` | Whole-branch review against `dev`, unless already complete → fix → PR marked ready for the other person → they approve → merge (deploys to the dev environment) |
| `github-flow` | Whole-branch review against `main`, unless already complete → fix → PR ready → CI and approval → merge → deploy from `main` |

It starts by asking you to confirm any defaults that departed from the spec and any findings the fixers skipped.

Repos set up before plugin 0.2.0 have the old **Finish** wording, which reviews the whole branch every time. That is harmless. To stop the double review, copy step 1 of your preset's **Finish** heading (`skills/engineering/setup/workflow-<preset>.md`) into the repo's agent instructions.

---

## Other entry points

| Command | When | What it runs | Joins the main flow? |
|---|---|---|---|
| `/schoon3r:ask` | You don't know which skill fits | Reads the skills and recommends one | n/a |
| `/schoon3r:grill-with-docs` | Think something through without building it yet | `schoon3r:grilling` + `schoon3r:domain-modeling` | Yes: once the spec is published, `/schoon3r:start #<spec>` picks up at tickets |
| `/schoon3r:implement #T` | One small ticket or bug, no run needed | `schoon3r:tdd` → commit → `schoon3r:review` → fixes committed | No; then follow **Finish** yourself |
| `/schoon3r:review <base>` | Review any branch or PR since a fixed point | Standards and Spec reviewers in parallel | No |
| `/schoon3r:triage` | Issues someone else filed | Verifies, labels and briefs them; may grill | Yes: a `ready-for-agent` issue goes to `/schoon3r:implement` or `/schoon3r:start #issue` |
| `/schoon3r:diagnosing-bugs` | A hard bug: intermittent, a regression | A tight loop that goes red on the bug → fix → regression test | No; then **Finish**, then `/schoon3r:retro` |
| `/schoon3r:wayfinder` | A huge, foggy effort | A map of decision tickets, resolved one at a time | Yes: when the way is clear, `/schoon3r:spec`, then `/schoon3r:start #<spec>` |
| `/schoon3r:improve-codebase-architecture` | Upkeep | Finds deepening opportunities; grills the one you pick | Yes: the pick becomes an idea for `/schoon3r:start` |
| `/schoon3r:retro` | After a session, especially a rough one | Suggests new checks, standards and doc pointers | n/a |
