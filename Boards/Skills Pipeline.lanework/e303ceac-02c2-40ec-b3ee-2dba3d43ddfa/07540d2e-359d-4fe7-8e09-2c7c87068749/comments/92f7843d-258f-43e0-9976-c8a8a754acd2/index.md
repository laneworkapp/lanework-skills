---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:56:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Nothing is left to build: the guide floor refuses old boards and the old relation switch is gone, main at dd14bb2e.**

- `skills/discovery/scripts/file-record.sh`, guide missing or 110, with and without `--supersedes`: exit 1, nothing changed, `the board's guide line is 110, below 130: ...; nothing written`. Without the flag the card expected filing; the floor now refuses that too.
- Guide 131: `--supersedes` exits 0 with one relation; without it, 0 and none.
- Bad `--supersedes` (unknown uuid, not a uuid, a card outside Decisions): exit 1, `is not a lowercase full uuid of a card in Decisions`, board unchanged.
- `grep -rn relations_enabled skills docs tests`: no hits.
