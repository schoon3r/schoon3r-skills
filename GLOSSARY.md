# schoon3r skills

A collection of agent skills (slash commands and behaviors) loaded by Claude Code, built on Matt Pocock's skills. Skills are organized into buckets and consumed by per-repo configuration emitted by `/schoon3r:setup`.

## Language

**Issue tracker**:
The tool that hosts a repo's issues: GitHub Issues, Linear, a local `.scratch/` markdown convention, or similar. Skills like `tickets`, `spec`, and `triage` read from and write to it.
_Avoid_: backlog manager, backlog backend, issue host

**Issue**:
A single tracked unit of work inside an **Issue tracker**: a bug, task, spec, or **Ticket**.

**Ticket**:
An **Issue** published by `tickets`: one tracer-bullet slice of a spec, with blocking links to the tickets that gate it.
_Avoid_: task, story, slice (as a noun for the published issue)

**Decision ticket**:
A `wayfinder` unit: a child **Issue** of a `wayfinder:map` holding a *question* whose resolution is a decision, not a slice of a build to execute. The **decision** qualifier is what keeps it distinct from an implementation ticket; `wayfinder` introduces the term, then uses "ticket".

**Triage role**:
A canonical state-machine label applied to an **Issue** during triage (e.g. `needs-triage`, `ready-for-agent`). Each role maps to a real label string in the **Issue tracker** via `docs/agents/triage-labels.md`.

### Repo setup

**Coding standards**:
The rules a repo's code is written and reviewed against, kept in `CODING_STANDARDS.md`. It is the Standards reviewer's rulebook.
_Avoid_: style guide (that is the language's own, which the standards link to)

**Development workflow**:
How work moves through a repo from idea to production, kept as a section of the repo's agent instructions under five headings: Branches, **Gates**, Landing, Finish and **Stops**.
_Avoid_: process, flow (alone)

**Workflow preset**:
A generic **Development workflow** the plugin ships (`solo`, `team` or `github-flow`). `setup` fills it in with one repo's specifics.
_Avoid_: template, profile

### Runs

**Run**:
One pass of `start`, from an idea to every ticket of its spec implemented, reviewed and closed. It then reviews the whole branch, and ends with the prompt for the session where the owner finishes the work.
_Avoid_: pipeline, autopilot

**Sequencing plan**:
The order a **Run** implements its tickets in, with the reason each pair runs in sequence. The owner approves it once, before any code is written.
_Avoid_: schedule, roadmap

**Collision**:
A resource two tickets share that their blocking links do not show: the same files, two migrations, or one count or inventory both tickets move. Each one found becomes a real blocking link.
_Avoid_: conflict (that is git's word for a failed merge)

**Ruling**:
A decision only the owner can make. A **Run** settles every ruling during grilling, before the **Sequencing plan**.
_Avoid_: owner input, sign-off

**Default**:
A choice an agent makes during a **Run** by taking its own recommendation, logged with its reason in the ticket's closing comment. A default that overrides the spec is flagged for the owner to confirm.
_Avoid_: assumption, guess

**Stop**:
A point where a **Run** pauses for the owner: an irreversible step (a deploy, deleted data, a force-push to a shared branch, secrets, a message to someone outside the run) or a **Dead end**.
_Avoid_: blocker, checkpoint

**Dead end**:
A ticket whose **Gates** are still red after its second **Fixer**, or whose **Implementer** reports it blocked. It is a **Stop**, not a **Ruling**.

**Gate**:
A check the repo's agent instructions name as required before work lands, such as the test suite or the typechecker.
_Avoid_: CI (CI is one place gates run, not the gates themselves)

**Implementer**:
The fresh subagent that builds one ticket test-first in its own worktree and commits it.

**Fixer**:
The fresh subagent that applies a ticket's review findings, given the original brief and every review report.

## Relationships

- A **Run** follows one **Sequencing plan**, which records every **Collision** it found
- During a **Run**, every choice is a **Default** unless it is a **Stop**
- An **Implementer** and then a **Fixer** work each ticket; the **Gates** decide whether it lands
- An **Issue tracker** holds many **Issues**
- An **Issue** carries one **Triage role** at a time
- A **Decision ticket** is an **Issue** (a child of a `wayfinder:map`)

## Flagged ambiguities

- "backlog" was previously used to mean both the *tool* hosting issues and the *body of work* inside it. Resolved: the tool is the **Issue tracker**; "backlog" is no longer used as a domain term.
- "backlog backend" / "backlog manager". Resolved: collapsed into **Issue tracker**.
