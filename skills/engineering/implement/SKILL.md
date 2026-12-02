---
name: implement
description: "Implement a piece of work from a spec or a ticket, test-first, then review it. Use when the user passes a ticket or spec to build, or asks to implement one."
---

Implement the work described by the user in the spec or tickets.

If the user passes a ticket reference, fetch it from the issue tracker and state its title before starting. If the reference is ambiguous, ask.

Call the Skill tool with "schoon3r:tdd" where possible, at pre-agreed seams.

Run typechecking regularly, single test files regularly, and the full test suite once at the end.

Once done, commit your work to the current branch.

Then call the Skill tool with "schoon3r:review" to review the work. Commit any fixes on top.
