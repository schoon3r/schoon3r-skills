# Reviewing and fixing a ticket, and the whole branch

Three reviews run in parallel on every ticket, then one fixer applies them. Every reviewer is fresh and never wrote the code. A cheap reviewer agrees with the claim it was handed, so reviewers get the code and the spec, never your conclusion. Reviewers run on the model the repo's agent instructions name for reviews, `opus` when they name none.

## The reviews

Start all three in one message.

**Standards and Spec.** From the main checkout, call the Skill tool with "schoon3r:review", with the base SHA as the fixed point, the ticket's SHA as the tip, and the ticket as the spec. It runs both axes as its own subagents; pass each the reviewer model. Its report has a `## Standards` and a `## Spec` section: record each axis as `PASS` when its section has no findings, `ISSUES` otherwise. The SHA rule below applies to the reviewers you brief yourself, not to this skill's output.

**Adversarial.** Create a throwaway worktree of the ticket's commit: `git worktree add --detach <repo>/.worktrees/<ticket>-adv <ticket-sha>`, and run the worktree setup command inside it. Start a fresh subagent with this brief, filling in the paths:

> Read `<absolute path to WORKER.md>`. You are the adversarial reviewer for ticket `<ref>` at `<ticket-sha>`, against base `<base-sha>`, working only in `<absolute adversarial worktree path>`. Read the ticket and `git diff <base-sha>...<ticket-sha>`. Break the code: for each behaviour the ticket adds and each guard it relies on, make the smallest change that should make a test fail (flip a condition, drop a check, return early, skip a write), run the tests that should catch it, and restore the code. Every mutation the tests miss is a finding: name the mutation, the file:line, and the test that should have caught it. Also report any input that breaks the behaviour. You are the only reviewer using the dev stack. Leave the worktree clean.

**Collect.** A reviewer you briefed that returns without its SHA or its method gets one fresh re-run; if it is still missing, record it as a gap. A gap is not a pass: the ticket's closing comment names it.

## The fixer

Start one fresh fixer subagent in the ticket's worktree. Give it:

- the implementer's original brief;
- every review report;
- these rules.

It must fix every **hard** finding: a spec requirement missing or wrong, a documented standard broken, a mutation the tests missed (fixed by adding the test that catches it). It may fix a **judgement** finding when it agrees; when it doesn't, it reports a default saying why. It commits on the ticket branch, runs the gates, and reports per WORKER.md.

There is no second review round. Step 6 reviews the whole branch once every ticket has landed.

Record each review's verdict, model, and what was fixed or skipped in the closing comment's review table ([HANDOFF.md](HANDOFF.md)).

## The whole-branch review

Step 6 runs two reviews on the whole branch, from the reviewed SHA back to the branch the work merges into (the **target**). The ticket reviews already ran a mutation pass on every change, so the whole branch gets none. Start both in one message, on the review model.

**Standards and Spec.** From the main checkout, call the Skill tool with "schoon3r:review", with the target as the fixed point, the reviewed SHA as the tip, and the spec as the spec. Record each axis as for a ticket.

**Correctness.** Start a fresh subagent with this brief, filling in the paths:

> Read `<absolute path to WORKER.md>`. You are the cold correctness reviewer for spec `<ref>` at `<reviewed-sha>`, against `<target>`. Your worktree is the main checkout `<absolute repo path>`, which is at `<reviewed-sha>`; read it and change nothing. Read the spec and `git diff <target>...<reviewed-sha>`. Hunt correctness bugs, above all where one ticket's change meets another's: a value one ticket writes and another reads, an order two tickets both assume, a case the spec names that no ticket owns. Every finding names the file:line, the input or state that triggers it, and the wrong result.

**Collect** as for a ticket: a missing report gets one fresh re-run, then counts as a gap. A gap leaves the review not complete.

**Fix.** One fresh fixer in the whole-branch worktree, given the spec in place of an implementer's brief, every review report, and the fixer rules above. It commits on the whole-branch branch.

Record each review's verdict, model, and what was fixed or skipped in the whole-branch review comment ([HANDOFF.md](HANDOFF.md)).

_The review contract (standalone briefs, the exact SHA, every provable issue, a missing result is a gap) is adapted from the `swarm` skill in Lauren Tan's pstack (MIT)._
