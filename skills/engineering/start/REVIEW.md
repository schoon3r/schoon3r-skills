# Reviewing and fixing a ticket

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

There is no second review round. The finishing session reviews the whole branch.

Record each review's verdict, model, and what was fixed or skipped in the closing comment's review table ([HANDOFF.md](HANDOFF.md)).

_The review contract (standalone briefs, the exact SHA, every provable issue, a missing result is a gap) is adapted from the `swarm` skill in Lauren Tan's pstack (MIT)._
