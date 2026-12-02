---
name: setup
description: "Configure this repo for the engineering skills: issue tracker, triage labels, domain docs, a seeded glossary, coding standards and a development workflow. Run once before first use of the other engineering skills."
disable-model-invocation: true
---

# Setup

Scaffold the per-repo configuration that the engineering skills assume:

- **Issue tracker**: where issues live (GitHub by default; local markdown is also supported out of the box)
- **Triage labels**: the strings used for the five canonical triage roles
- **Domain docs**: where `GLOSSARY.md` and decision records live, and the consumer rules for reading them
- **Glossary**: a `GLOSSARY.md` seeded with the repo's core terms. Mandatory.
- **Coding standards**: a `CODING_STANDARDS.md`. Mandatory.
- **Development workflow**: a `## Development workflow` section in the agent instructions, filled in from a **workflow preset**. `start` reads its five headings (Branches, Gates, Landing, Finish, Stops) and refuses to run without them.

This is a prompt-driven skill, not a deterministic script. Explore, present what you found, confirm with the user, then write.

## Process

### 1. Explore

Look at the current repo to understand its starting state. Read whatever exists; don't assume:

- `git remote -v` and `.git/config`: is this a GitHub repo? Which one?
- `AGENTS.md` and `CLAUDE.md` at the repo root: does either exist? Is there already an `## Agent skills` section in either?
- `GLOSSARY.md` and `GLOSSARY-MAP.md` at the repo root, and the legacy `CONTEXT.md` / `CONTEXT-MAP.md`. If a legacy file exists, offer to `git mv` it to its `GLOSSARY` name and rewrite those names in `docs/agents/domain.md`.
- `docs/adr/` and any `src/*/docs/adr/` directories, or a `docs/architecture/` folder that holds decisions edited in place
- `CODING_STANDARDS.md`, `CONTRIBUTING.md`, or a coding-guidelines section inside `AGENTS.md` / `CLAUDE.md`
- An existing workflow section in `AGENTS.md` / `CLAUDE.md` (branches, reviews, deploy), and which of the presets below it is closest to
- The language and its tooling (`go.mod`, `package.json`, `pyproject.toml`, linter and formatter configs), and the test, typecheck and lint commands the repo actually uses
- Branch shape: does a `dev` or `develop` branch exist beside `main`? Is there a deploy workflow, and what triggers it?
- `docs/agents/`: does this skill's prior output already exist?
- `.scratch/`: a sign that a local-markdown issue tracker convention is already in use
- Is the `triage` skill installed? (a `triage` skill folder alongside this one, or `triage` in your available skills.) This decides whether Section B runs at all.
- Monorepo signals: a `pnpm-workspace.yaml`, a `workspaces` field in `package.json`, or a populated `packages/*` with its own `src/`. These are present only in a genuinely large multi-package repo; their absence means single-context, which is almost every repo.

### 2. Present findings and ask

Summarise what's present and what's missing. Then take the sections in order. One section, one answer, then the next.

Lead each section with the recommended answer so the user can accept it in a word. Give a one-line explainer only when the choice genuinely branches; skip the section entirely when exploration already settled it (Section B when `triage` isn't installed, Section C when there's no monorepo).

**Section A: Issue tracker.**

> Explainer: The "issue tracker" is where issues live for this repo. Skills like `tickets`, `triage`, and `spec` read from and write to it. They need to know whether to call `gh issue create`, write a markdown file under `.scratch/`, or follow some other workflow you describe. Pick the place you actually track work for this repo.

Default posture: these skills were designed for GitHub. If a `git remote` points at GitHub, propose that. If a `git remote` points at GitLab (`gitlab.com` or a self-hosted host), propose GitLab. Otherwise (or if the user prefers), offer:

- **GitHub**: issues live in the repo's GitHub Issues (uses the `gh` CLI)
- **GitLab**: issues live in the repo's GitLab Issues (uses the [`glab`](https://gitlab.com/gitlab-org/cli) CLI)
- **Local markdown**: issues live as files under `.scratch/<feature>/` in this repo (good for solo projects or repos without a remote)
- **Other** (Jira, Linear, etc.): ask the user to describe the workflow in one paragraph; the skill will record it as freeform prose

Record the choice in `docs/agents/issue-tracker.md`. The GitHub and GitLab templates carry a "PRs as a request surface" flag, defaulted **off**. Leave it off and don't raise it: a user who wants external PRs in the triage queue can flip the flag in the file later.

A GitHub or GitLab tracker needs a reachable repo. When the user picks one and no `git remote` points at that host, get the repo URL from them and wire it up (`git init` if needed, `git remote add origin <url>`) before going further. Done when `gh repo view` / `glab repo view` prints the project from inside this directory; if it can't, stop and tell the user what's missing.

**Section B: Triage label vocabulary.** Skip this section entirely if the `triage` skill isn't installed (exploration told you), since an uninstalled skill needs no labels.

If it is installed, ask exactly one question:

> Do you want to keep the default triage labels? (recommended: **yes**)

The defaults are the five canonical roles, each label string equal to its name: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. On **yes**, write them as-is. Only if the user says no, usually because their tracker already uses other names (e.g. `bug:triage` for `needs-triage`), collect the overrides so `triage` applies existing labels instead of creating duplicates.

**Section C: Domain docs.** Default to **single-context** (one `GLOSSARY.md` + `docs/adr/` at the repo root). This fits almost every repo; write it without asking.

Offer **multi-context** (a root `GLOSSARY-MAP.md` pointing to per-context `GLOSSARY.md` files) only when exploration found monorepo signals. Then confirm which layout they want.

Decision records default to numbered ADRs in `docs/adr/`. When exploration found decisions kept in `docs/architecture/` (edited in place), propose that instead. Record the choice in `docs/agents/domain.md`.

**Section D: Glossary.** Always runs. Call the Skill tool with "schoon3r:domain-modeling" for the glossary format and rules. When `GLOSSARY.md` is missing, read the README, the main modules and the issue tracker's recent issues, and draft 5 to 15 core domain terms in that format, each with an _Avoid_ line where the code or issues use a synonym. Show the draft; the user confirms, renames or drops terms. When `GLOSSARY.md` exists, keep it and offer only terms it lacks. Done when `GLOSSARY.md` exists with at least the confirmed terms.

**Section E: Coding standards.** Always runs. Start from [coding-standards.md](./coding-standards.md). Fill in the language's canonical style guide from what exploration found. When the repo already has standards (a `CODING_STANDARDS.md`, a `CONTRIBUTING.md`, or a guidelines section in `AGENTS.md` / `CLAUDE.md`), merge them with the template, keep every repo rule that conflicts with it, and move a guidelines section into `CODING_STANDARDS.md`, leaving a one-line pointer where it was. Done when `CODING_STANDARDS.md` exists.

**Section F: Development workflow.** Always runs. Offer the three presets, leading with the one exploration matched:

- **`solo`** ([workflow-solo.md](./workflow-solo.md)): one owner, one branch per piece of work, deployed before it merges to `main`.
- **`team`** ([workflow-team.md](./workflow-team.md)): two or more people, a `dev` branch that deploys itself to a dev environment, peer-approved PRs, releases tagged on `main`.
- **`github-flow`** ([workflow-github-flow.md](./workflow-github-flow.md)): the most common GitHub convention. `main` is always deployable; short-lived branches reach it through a reviewed PR.

Fill every `<...>` slot from exploration: branch names, gate commands, the dev stack, the deploy. Ask only for what the repo cannot tell you (who approves, what must wait for a person). When the repo already has a workflow section, map it onto the five headings instead, keeping its rules; show the result as a diff against the current section. Done when the section has all five headings and no `<...>` slot is left. Patterns in `{braces}`, such as branch names, stay as written: they describe a shape, not a value.

### 3. Confirm and edit

Show the user a draft of:

- The `## Agent skills` block to add to whichever of `CLAUDE.md` / `AGENTS.md` is being edited (see step 4 for selection rules)
- The contents of `docs/agents/issue-tracker.md`, `docs/agents/domain.md`, and `docs/agents/triage-labels.md` (the last only when `triage` is installed)
- `GLOSSARY.md`, `CODING_STANDARDS.md`, and the `## Development workflow` section (as a diff when one already exists)

Let them edit before writing.

### 4. Write

**Pick the file to edit:**

- If `CLAUDE.md` exists, edit it.
- Else if `AGENTS.md` exists, edit it.
- If neither exists, ask the user which one to create; don't pick for them.

Never create `AGENTS.md` when `CLAUDE.md` already exists (or vice versa); always edit the one that's already there.

If an `## Agent skills` block already exists in the chosen file, update its contents in-place rather than appending a duplicate. Don't overwrite user edits to the surrounding sections.

The block:

```markdown
## Agent skills

### Issue tracker

[one-line summary of where issues are tracked]. See `docs/agents/issue-tracker.md`.

### Triage labels

[one-line summary of the label vocabulary]. See `docs/agents/triage-labels.md`.

### Domain docs

[one-line summary of layout: "single-context" or "multi-context", and where decisions are recorded]. See `docs/agents/domain.md`.

### Coding standards

`CODING_STANDARDS.md`: read before writing or reviewing code.
```

Write the `## Development workflow` section into the same file, above `## Agent skills`, replacing any existing workflow section only after the user approved the diff.

Include the `### Triage labels` sub-block, and write `docs/agents/triage-labels.md`, only when `triage` is installed and Section B ran. When it isn't, both are omitted.

When Section B ran on GitHub or GitLab, create each configured label the tracker lacks (`gh label create` / `glab label create`).

Then write the docs files using the seed templates in this skill folder as a starting point:

- [issue-tracker-github.md](./issue-tracker-github.md): GitHub issue tracker
- [issue-tracker-gitlab.md](./issue-tracker-gitlab.md): GitLab issue tracker
- [issue-tracker-local.md](./issue-tracker-local.md): local-markdown issue tracker
- [triage-labels.md](./triage-labels.md): label mapping (only if `triage` is installed)
- [domain.md](./domain.md): domain doc consumer rules + layout
- [coding-standards.md](./coding-standards.md): the `CODING_STANDARDS.md` template
- [workflow-solo.md](./workflow-solo.md), [workflow-team.md](./workflow-team.md), [workflow-github-flow.md](./workflow-github-flow.md): the workflow presets

For "other" issue trackers, write `docs/agents/issue-tracker.md` from scratch using the user's description.

### 5. Done

Tell the user the setup is complete and which engineering skills will now read from these files. Mention they can edit `docs/agents/*.md` directly later; re-running this skill is only necessary if they want to switch issue trackers, change workflow preset, or restart from scratch. Point them at `/schoon3r:start` for their next feature.
