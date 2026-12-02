# Coding standards

Read these before writing code, and review every diff against them. They apply to every session and every subagent. The `review` skill reads this file for its **Standards** axis.

Mechanical rules (formatting, import order, banned APIs) belong in tooling: a linter, a formatter or a pre-commit hook. This file holds the judgement calls a reviewer has to make.

For everything this file doesn't cover, follow `<the language's canonical style guide, e.g. Effective Go, PEP 8, the TypeScript handbook>`.

## Coding guidelines

Adapted from guidelines built on Andrej Karpathy's observations about how coding agents go wrong. They favour caution over speed; use judgement on trivial tasks.

**Think before coding.** Don't assume, and don't hide confusion.
* State your assumptions explicitly.
* If a request can be read more than one way, lay out the readings; don't pick one silently.
* If a simpler approach exists, say so, and push back when warranted.
* If something is unclear, read the code first, then ask only what the code cannot answer.

**Simplicity first.** Write the least code that solves the problem.
* No features beyond what was asked.
* No abstractions for code used once.
* No flexibility or configurability nobody requested.
* No error handling for impossible cases.
* If 200 lines could be 50, rewrite it.

**Surgical changes.** Touch only what you must, and clean up only your own mess.
* Don't "improve" adjacent code, comments or formatting.
* Match the existing style.
* Mention unrelated dead code; don't delete it.
* Remove the imports, variables and functions that your change left unused, and nothing else.

Every changed line should trace back to the request.

**Use the glossary.** Name domain concepts as `GLOSSARY.md` defines them in new code, tests, UI copy, issues and commit messages, and don't use the words it lists under _Avoid_. Names that predate the glossary stay until a ticket renames them; a reviewer flags only names the diff introduces.

## Verification

Define what success looks like, then loop until it is verified.

* Turn each task into a verifiable goal:
  * "add validation" becomes "write tests for invalid inputs, then make them pass";
  * "fix the bug" becomes "write a test that reproduces it, then make it pass";
  * "refactor X" becomes "the tests pass before and after".
* Every ticket's acceptance criteria read `<behaviour> → verify: <check>`.
* Write the test first, and watch it fail for the right reason.
* **Every guard is proven by mutation.** Break the code, watch the test fail, restore it, watch the test pass.
* For a bug, fix the root cause rather than the symptom, and keep the reproducing test.
* Never say "done", "passing" or "fixed" without the command output that shows it.
