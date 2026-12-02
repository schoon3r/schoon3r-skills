#!/usr/bin/env bash
# Prints every place a shipped skill still uses an upstream name or an
# un-namespaced Skill-tool call. Run after each upstream sync: it must print nothing.
set -euo pipefail
cd "$(dirname "$0")/.."

dirs=(skills/engineering skills/productivity .claude-plugin README.md HOW-TO-USE.md GLOSSARY.md)
status=0

# Old skill names (word-bounded, so `spec` and `review` alone don't match).
if grep -rnE '(^|[^a-z-])(ask-matt|setup-matt-pocock-skills|to-spec|to-tickets|code-review|implement-spec)([^a-z-]|$)' "${dirs[@]}" \
  | grep -vE 'Claude Code.s built-in `/code-review`|`code-review` \| `review`'; then
  status=1
fi

# Skill-tool calls must name `schoon3r:<skill>`.
if grep -rnE 'Skill tool[^.]*["`][a-z-]+["`]' skills/engineering skills/productivity \
  | grep -vE 'Skill tool[^.]*["`]schoon3r:' | grep -vE 'wayfinder:<type>'; then
  status=1
fi

exit $status
