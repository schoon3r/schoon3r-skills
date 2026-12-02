# Working in this repo

This repo is the `schoon3r` Claude Code plugin: Matt Pocock's skills (imported with their history), renamed and extended with `start`. `AGENTS.md` is a symlink to this file.

## Credit

The credit block at the top of `README.md`, the copyright lines in `LICENSE` and every notice in `NOTICE.md` stay, in full, whatever else changes. Text adapted from another project carries its author's credit in the file and in `NOTICE.md`.

## Shipping a skill

* `.claude-plugin/plugin.json`'s `skills` array is the shipped set. A shipped skill also has a row in `README.md`'s skill tables, and a user-reachable one is mapped in `skills/engineering/ask/SKILL.md` and `HOW-TO-USE.md`. Change all of them in the same commit.
* Before writing or editing a skill, call the Skill tool with "schoon3r:writing-for-agents".
* Operative skill calls name the namespace: `Call the Skill tool with "schoon3r:tdd"`. A skill is user-invoked or model-invoked as [.agents/invocation.md](.agents/invocation.md) describes; a user-invoked skill can call only model-invoked ones.
* Repo specifics (gates, dev stack, deploy, people) belong in each target repo's agent instructions, never in a skill. Skills read them through the five headings in [ADR 0001](docs/adr/0001-start-reads-five-workflow-headings.md).
* Bump `version` in `.claude-plugin/plugin.json` and `package.json` for every change that should reach installed copies.

## Checks

Run all three after any change; each must pass:

* `scripts/stale-names.sh` prints nothing.
* `claude plugin validate .` reports no errors. Its warning that `CLAUDE.md` at the plugin root is not loaded as plugin context is expected: this file is for working on this repo.
* `npm run check-frontmatter`

## Upstream

[`UPSTREAM.md`](UPSTREAM.md) holds the rename map and the monthly sync procedure. Leave the files we don't use as upstream has them (`docs/engineering/`, `docs/productivity/`, `.changeset/`, `CHANGELOG.md`, `agents/openai.yaml`), so syncs stay clean.

## Domain docs

`GLOSSARY.md` holds the terms; decisions that are hard to reverse go in `docs/adr/`. Matt's own decisions stay in `.agents/adr/`.

## Prose

No em-dashes in this repo's prose. Rewrite the sentence with a comma, colon, period, parentheses or a conjunction.
