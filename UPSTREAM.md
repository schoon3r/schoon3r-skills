# Upstream sync

This repository is an import of [mattpocock/skills](https://github.com/mattpocock/skills), with its history. The `upstream` remote points there (fetch only; its push URL is disabled). Once a month, merge upstream by hand.

## Procedure

1. `git fetch upstream`
2. `git log --oneline main..upstream/main` to read what changed. Skim `upstream`'s `CHANGELOG.md` and `.changeset/` for the why.
3. `git checkout -b sync/upstream-<date> && git merge upstream/main`
4. Resolve conflicts:
   * **A renamed skill** (see the map): git usually follows the folder rename. When it doesn't, apply upstream's change to the renamed file by hand.
   * **A new upstream skill**: decide whether to ship it. If yes, add it to `.claude-plugin/plugin.json` and the README, and namespace its Skill-tool calls.
   * **Files we own** (`README.md`, `CLAUDE.md`, `CONTRIBUTING.md`, `.claude-plugin/*`, `package.json`): keep ours, then port anything useful.
   * **Files we don't use** (`docs/engineering/*`, `docs/productivity/*`, `.changeset/*`, `CHANGELOG.md`, `agents/openai.yaml`): take upstream's.
5. Run `scripts/stale-names.sh`. It must print nothing.
6. Run `claude plugin validate .` (no errors; the root `CLAUDE.md` warning is expected) and `npm run check-frontmatter`.
7. Bump `version` in `.claude-plugin/plugin.json` and `package.json`, so installed copies update.
8. Open a PR, merge it, and record the upstream commit you merged up to below.

Upstream's `release.yml`, `needs-info.yml` and `triage-label.yml` workflows are disabled in this repo's GitHub settings (2026-12-02), not deleted, so syncs stay clean. Release would bump versions for upstream's changesets; the other two serve Matt's issue process. Only `check.yml` runs.

Last synced: upstream `fe3b143` (after v1.3.2), 2026-12-02.

## Rename map

Every skill in upstream's plugin as of `fe3b143`, and where it lives here. Skill-tool calls inside skill text use the `schoon3r:` namespace (`Call the Skill tool with "schoon3r:tdd"`).

| Upstream | Here | Why |
|---|---|---|
| `ask-matt` | `ask` | Named after Matt |
| `setup-matt-pocock-skills` | `setup` | Named after Matt; also seeds the glossary, coding standards and workflow |
| `to-spec` | `spec` | Shorter; now model-invoked so `start` can call it |
| `to-tickets` | `tickets` | Shorter; now model-invoked so `start` can call it |
| `code-review` | `review` | Clashes with Claude Code's built-in `/code-review` |
| `implement-spec` | `deprecated/implement-spec` | Replaced by `start`; its parallel worktrees collide on a single dev stack |
| `implement` | `implement` | Now model-invoked |
| `codebase-design` | `codebase-design` | |
| `diagnosing-bugs` | `diagnosing-bugs` | |
| `domain-modeling` | `domain-modeling` | Glossary is no longer lazy; decision-record location is a repo setting |
| `grill-with-docs` | `grill-with-docs` | |
| `improve-codebase-architecture` | `improve-codebase-architecture` | |
| `pr` | `pr` | |
| `prototype` | `prototype` | |
| `research` | `research` | |
| `retro` | `retro` | |
| `tdd` | `tdd` | |
| `triage` | `triage` | |
| `wayfinder` | `wayfinder` | |
| `wizard` | `wizard` | |
| `grill-me` | `grill-me` | |
| `grilling` | `grilling` | |
| `handoff` | `handoff` | |
| `teach` | `teach` | |
| `to-questionnaire` | `to-questionnaire` | |
| `wait-what` | `wait-what` | |
| `writing-for-agents` | `writing-for-agents` | |
| (none) | `start` | New: the orchestrator |
