# The sequencing plan

Tickets run one at a time, so the plan is an order plus the reason for it. It is the run's one approval, and it is posted on the spec issue so a resumed run can find it.

## Finding collisions

For each pair of tickets, ask what both will touch that their blocking links do not show:

- **Files and modules.** From each ticket's acceptance criteria and a read of the code, list the modules it will change. Two tickets that change one module collide.
- **Migrations.** Two tickets that each add a migration collide on numbering and on schema state.
- **Counts and inventory.** Two tickets that move one shared number collide: a count, a total, a quota, the list a test asserts the length of.
- **Fixtures and seed data.** Two tickets that change one fixture collide.

Each collision gets an order and a reason, and becomes a blocking link on the tracker.

## Template

Post this as a comment on the spec issue, headed so a resumed run finds it:

```markdown
## Sequencing plan (approved <date>)

Work branch: `<branch>` · base `<sha>` · gate baseline: <result>

| # | Ticket | Blocked by | Why here |
|---|---|---|---|
| 1 | #<n> <title> | none | <reason> |
| 2 | #<n> <title> | #<n> (link) · #<n> (collision: <resource>) | <reason> |

### Collisions found

- #<a> and #<b> both <touch what>. #<a> goes first because <why>. Added as a blocking link.

### Defaults taken while planning

- <decision> · <why>
```
