## Development workflow

One owner, one branch per piece of work, deployed before it merges. This section is the only source of truth for how work moves from idea to production; where an older doc disagrees, this section wins.

A feature runs through `/schoon3r:start`: grill, spec, tickets, a sequencing plan the owner approves once, then every ticket built, reviewed and closed. A small fix runs `/schoon3r:implement` on its branch, then **Finish**.

### Branches

* One branch per piece of work: `{type}/{name}-{author}-{date}`, where `{type}` is `bug`, `feature` or `task`.
* Cut it from `main` when grilling starts. Keep it through the deploy. A fresh session checks out the existing branch.
* A ticket is built on its own branch in its own worktree, cut from the tip of the work branch.

### Gates

* A fresh worktree is made runnable with: `<worktree setup: install dependencies, copy env files, point at the dev stack>`.
* While working: `<fast check: the tests of the package touched, or one spec file>`.
* Before a ticket lands: `<full gate: typecheck, lint and the whole test suite>`.
* The dev stack is shared: `<one test database, one object store, ...>`. Only one ticket runs gates at a time.

### Landing

When a ticket's gates pass at its tip:

1. Fast-forward the work branch to the ticket's commit, and push the work branch. If the work branch moved, rebase the ticket onto its new tip and run the full gate again first; a rebase conflict is a dead end.
2. Close the ticket with a comment naming the commit and listing its defaults.
3. After the first ticket lands, open a draft PR into `main` that says `Closes #N` for the originating issue, the spec and every ticket.

### Finish

A fresh session, never the one that wrote the code. A `start` run hands it a prompt; a small fix starts it by hand.

1. Unless the hand-off prompt says the whole-branch review is complete at the current tip (`git rev-parse HEAD`), review the whole branch against `main`: `/schoon3r:review main` with the spec as its spec, plus a cold reviewer that reads the spec and `git diff main...HEAD` and hunts correctness bugs. Every subagent runs on `<model>`.
2. Fix what any review in step 1 finds, then run the full gate.
3. Mark the PR ready.
4. Deploy: `<deploy command or skill>`, then the owner smoke-tests.
5. Merge the PR into `main` (`<merge command>`), then clean up: `<post-deploy cleanup>`.
6. Offer `/schoon3r:retro`.

### Stops

The plugin's stops apply, plus:

* `<anything else in this repo that must wait for the owner>`
