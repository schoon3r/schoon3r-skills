# `start` reads the repo's workflow through five fixed headings

`start` takes an idea all the way to tickets that are implemented and closed. But every repo lands, finishes and deploys work differently. One team repo opens a PR into `dev` that needs a second person's approval. A solo repo deploys before it merges to `main`. To keep repo specifics out of the plugin, the plugin ships only generic **workflow presets**. `setup` writes the chosen preset into the repo's `CLAUDE.md` or `AGENTS.md` as a `## Development workflow` section with exactly five headings: **Branches**, **Gates**, **Landing**, **Finish** and **Stops**. `start` reads those five headings and refuses to run when any is missing.

## Considered Options

- **Free prose that `start` interprets.** Rejected: the same run would land a ticket differently from one session to the next, and a missing deploy rule would go unnoticed until the finishing session.
- **A config file (YAML or JSON) per repo.** Rejected: it duplicates what the agent instructions already have to say for people, and the two would drift apart.
- **Workflow logic inside the plugin, one mode per preset.** Rejected: every repo's gates, deploy and stops are its own. The decision from 2026-12-02 is that repo specifics never live in the plugin.

## Consequences

Renaming or removing one of the five headings breaks `start` in every repo set up from this plugin. Change the heading names together: in the presets, in `start`, and in each repo, by re-running `setup` there.
