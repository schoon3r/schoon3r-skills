## Development workflow

Two or more people, an integration branch that deploys itself, and released code on `main`. This section is the only source of truth for how work moves from idea to production; where an older doc disagrees, this section wins.

A feature runs through `/schoon3r:start`: grill, spec, tickets, a sequencing plan the owner approves once, then every ticket built, reviewed and closed. A small fix runs `/schoon3r:implement` on its branch, then **Finish**.

### Branches

| Branch or tag | Holds | Deploys to |
|---|---|---|
| `dev` | Everything merged and reviewed. The default branch. | `<dev environment>` |
| `main` | Only what has been released | `<production>` |
| `vX.Y.Z`, a tag on `main` | One release | n/a |

* One branch per issue, cut from `dev`: `{type}/{issue}-{name}`, where `{type}` is `bug`, `feature` or `task`.
* A ticket is built on its own branch in its own worktree, cut from the tip of the work branch.
* Nothing is pushed straight to `dev` or `main`: every change arrives through a PR.
* An urgent production fix branches from `main` and merges into `main` through a PR. In the same sitting, a second PR merges `main` into `dev`.

### Gates

* A fresh worktree is made runnable with: `<worktree setup: install dependencies, copy env files, point at the dev stack>`.
* While working: `<fast check: the tests of the package touched, or one spec file>`.
* Before a ticket lands: `<full gate: typecheck, lint and the tests the change can reach>`.
* Before a release: `<everything>`.
* The dev stack is shared: `<one test database, ...>`. Only one ticket runs gates at a time.

### Landing

When a ticket's gates pass at its tip:

1. Fast-forward the work branch to the ticket's commit, and push the work branch. If the work branch moved, rebase the ticket onto its new tip and run the full gate again first; a rebase conflict is a dead end.
2. Close the ticket with a comment naming the commit and listing its defaults.
3. After the first ticket lands, open a draft PR into `dev` that says `Closes #N` for the originating issue, the spec and every ticket.

### Finish

A fresh session, never the one that wrote the code. A `start` run hands it a prompt; a small fix starts it by hand.

1. Unless the hand-off prompt says the whole-branch review is complete at the current tip (`git rev-parse HEAD`), review the whole branch against `dev`: `/schoon3r:review dev` with the spec as its spec, plus a cold reviewer that reads the spec and the PR diff and hunts correctness bugs. Every subagent runs on `<model>`.
2. Fix what any review in step 1 finds, run the full gate, and paste its summary in the PR.
3. Mark the PR ready and ask `<the other person>` to review. A push after their approval needs a new approval.
4. When CI has passed and they have approved, merge with `<merge command, e.g. gh pr merge --merge --delete-branch>`. The merge deploys `dev` to `<dev environment>` by itself: check that run passed.
5. A **release** is a PR from `dev` into `main`, approved like any other and merged with a merge commit, then `main` is tagged `vX.Y.Z`.

### Stops

The plugin's stops apply, plus:

* Deploying to `<production or a customer instance>`, unless `<owner>` asked for it.
* Merging another person's PR.
* `<anything else in this repo that must wait for a person>`
