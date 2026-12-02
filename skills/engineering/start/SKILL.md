---
name: start
description: "One run from an idea to implemented tickets: grill, spec, tickets, a sequencing plan you approve once, then each ticket built, reviewed, fixed and closed, one at a time, and the whole branch reviewed."
disable-model-invocation: true
---

# Start

A **run** takes an idea to every ticket of its spec implemented, reviewed and closed, reviews the whole branch, and ends by writing the prompt for the session where the owner finishes the work. You are the **orchestrator**: you talk to the owner during the thinking phase, then drive fresh subagents through the tickets. A subagent cannot start subagents, so every implementer, reviewer and fixer is started by you. You stay in the main checkout on the work branch throughout; run anything inside a ticket's worktree as `(cd <worktree> && <command>)` or `git -C <worktree> ...`.

The argument is an idea, an issue reference, or a spec reference. A spec reference resumes a run: do step 1, then read the spec issue, its tickets and its comments, and jump to the first step not yet done.

| The spec has | Resume at |
|---|---|
| No tickets | Step 3, part 2 (tickets) |
| Tickets, no approved plan comment | Step 4 (plan) |
| An approved plan, open tickets | Step 5, at the first open ticket in plan order, classified as below |
| Every ticket closed, no whole-branch review comment | Step 6 (whole-branch review), after removing any leftover whole-branch worktree and its branch |
| A whole-branch review comment, no hand-off comment | Step 7 (hand off) |

Classify a resumed open ticket before building it:

- its commit is already in the work branch: it landed but wasn't closed. Run the full gate at the tip, then close it with what you can recover, naming the missing review results as gaps;
- its branch exists: recover the base SHA with `git merge-base <ticket-branch> <work-branch>`, reuse or re-add its worktree (no `-b`), and resume at its review (5.3);
- otherwise build it from 5.1.

## Rulings, defaults and stops

Grilling settles every **ruling**: a decision only the owner can make. After the owner approves the sequencing plan, every other choice is a **default**: take your own recommendation, act on it, and log it with its reason in the ticket's closing comment. A default that overrides the spec is also flagged in the hand-off prompt, so the finishing session asks the owner to confirm it.

The run pauses only at a **stop**: one of those listed under _Stops_ in [WORKER.md](WORKER.md), one under the **Stops** heading of the repo's workflow, or a **dead end** (a ticket whose implementer reports `BLOCKED`, or whose gates are still red after its second fixer). At a stop, leave the branch and worktree in place, comment on the ticket what is blocked and what the owner must do, tell the owner, and end the run. Everything else proceeds without asking.

## Subagents

Pass `model` explicitly on every subagent, as the repo's agent instructions say. When they say nothing, use `opus` for anything that decides (writing code, every review, breaking code to prove a test) and `sonnet` only for mechanical work. Say which subagent got which model each time you dispatch one.

Every brief stands alone. Its first line tells the subagent to read WORKER.md by its absolute path (this skill's folder), then names the ticket, the absolute worktree path, the ticket branch, the exact base SHA, and the report to return. Point at the spec, ticket and files; don't paste them.

## Steps

### 1. Check the repo and the branch

Read the repo's agent instructions (`CLAUDE.md` or `AGENTS.md`). The run needs all of these:

- `GLOSSARY.md` and `CODING_STANDARDS.md`;
- `docs/agents/issue-tracker.md`;
- a `## Development workflow` section with the five headings **Branches**, **Gates**, **Landing**, **Finish** and **Stops**.

If any is missing, tell the owner to run `/schoon3r:setup` and end the run.

Follow **Branches** to check out the work branch, or cut it. When its name needs an issue number and there is none yet, use the idea's slug in its place, and rename the branch (`git branch -m`) once the spec exists, before its first push.

Run the full gate at the work branch tip and record the result as the baseline. A red baseline is a stop, unless every failure is one the **Gates** heading lists as known; then the known failures stay the bar every ticket is compared against.

Done when the work branch is checked out and its baseline is recorded.

### 2. Grill

Call the Skill tool twice, for "schoon3r:grilling" and "schoon3r:domain-modeling", and grill the idea with the owner. Read the code before asking: ask only what the code cannot answer. For any UI or state question that talk cannot settle, call the Skill tool with "schoon3r:prototype". Push every ruling the build will need into this step: data shape, naming, scope edges, migration strategy, what "done" looks like to a user.

Done when the frontier is empty and the owner confirms the shared understanding. Commit what grilling wrote (glossary terms, decision records).

### 3. Spec and tickets

Keep steps 2 to 4 in this one context window, with no `/clear` between them:

1. Call the Skill tool with "schoon3r:spec". When the work started from an issue, the spec names it.
2. Call the Skill tool with "schoon3r:tickets". Each ticket's acceptance criteria follow the verification rules in `CODING_STANDARDS.md`.

Rename the work branch now if step 1 left it waiting on an issue number, then push it. Done when the tickets are published with their blocking links and the branch is pushed.

### 4. Sequencing plan

Write the plan before any code, using [PLAN.md](PLAN.md). Hunt for **collisions**: resources two tickets share that their blocking links do not show (the same files or modules, two migrations, one count or inventory both tickets move). Each collision becomes a real blocking link on the tracker, so the tracker shows the true order.

Show the plan to the owner. This is the run's one approval. When they approve, post it as a comment on the spec issue. Done when the plan comment is posted and every collision is a blocking link.

From here on, the tracker and git hold the run's state. Between tickets, compaction loses nothing; within a ticket, the resume rules above recover it.

### 5. Build each ticket, one at a time, in plan order

The dev stack is shared, so only one ticket is in flight. For each open ticket, in plan order:

1. **Worktree.** Record the work branch tip as the ticket's base SHA. Add `.worktrees/` to `.git/info/exclude` once, then `git worktree add <repo>/.worktrees/<ticket> -b ticket/<ticket>-<slug> <base-sha>`, and run the worktree setup command the **Gates** heading names inside it.
2. **Implement.** Start a fresh implementer subagent. Its brief: read WORKER.md, fetch the ticket and the spec, work only inside the worktree, call the Skill tool with "schoon3r:tdd" to build the ticket at the seams the spec agreed, run the gates **Gates** names, commit on the ticket branch, and report. A `BLOCKED` report is a dead end. Any other report goes to review with the SHA it names.
3. **Review.** Start the three reviews in one message, per [REVIEW.md](REVIEW.md).
4. **Fix.** When any review returned `ISSUES`, start one fresh fixer subagent per REVIEW.md. When all three returned `PASS`, go straight to 5.5.
5. **Prove.** Run the full gate yourself at the ticket's tip: `(cd <worktree> && <full gate>)`. A subagent's "green" is not proof. If it is red, start one more fresh fixer with the gate output. If it is still red, that is a dead end.
6. **Land.** Follow the **Landing** heading, from the main checkout. The closing comment uses the template in [HANDOFF.md](HANDOFF.md). Remove the ticket's worktrees (`git worktree remove`) and delete its branch.

Done when every ticket in the plan is closed with a closing comment naming its commit.

### 6. Review the whole branch

Each ticket was reviewed alone; this step reviews what the tickets add up to, so the owner's session starts from a reviewed branch. The fixed point is the branch the work merges into: the one **Landing** opens the draft PR into.

1. **Review.** Record the work branch tip as the reviewed SHA. Start both reviews in one message, per the whole-branch section of [REVIEW.md](REVIEW.md).
2. **Fix.** When either returned `ISSUES`, run `git worktree add <repo>/.worktrees/whole-branch -b review/<spec>-whole-branch <reviewed-sha>`, run the worktree setup command inside it, and start one fresh fixer per REVIEW.md. When both returned `PASS`, go straight to 6.4.
3. **Prove and land.** Run the full gate yourself at the fixer's tip. If it is red, start one more fresh fixer with the gate output. Green: fast-forward the work branch to the fixer's commit and push it, as **Landing** does for a ticket, then remove the worktree and delete its branch. Still red: leave the worktree and branch in place and go on; the hand-off names them under **Attention**, and the finishing session takes over from there.
4. **Record.** Post the whole-branch review comment on the spec issue, using the template in [HANDOFF.md](HANDOFF.md).

The review is **complete** when both reviews returned and the full gate is green at the work branch tip after any fixes landed. Only a complete review lets the finishing session skip its own.

Done when the comment is posted, naming the tip the review completed at, or why it is not complete.

### 7. Hand off

Write the next session's prompt with the template in [HANDOFF.md](HANDOFF.md), post it as a comment on the spec issue, and give it to the owner. That session follows the **Finish** heading: the owner confirms what **Attention** lists, then deploys, smoke-tests and merges as the repo's workflow says. It is a fresh session so the owner's part runs in a clean context rather than at the end of this one. Done when the prompt is posted and shown to the owner.
