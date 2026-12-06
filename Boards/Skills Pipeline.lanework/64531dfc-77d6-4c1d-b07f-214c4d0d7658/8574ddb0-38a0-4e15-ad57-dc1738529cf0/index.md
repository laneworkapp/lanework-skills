---
schema: 1
kind: card
title: "lease.sh crashes on a card with a byte that is not UTF-8"
order: 7168
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T22:34:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:47:00Z}
---
`lease.sh` crashes on a card with a byte that is not UTF-8 in its frontmatter, and one such card breaks the lease listing for the whole board.

## What is wrong

Measured under `en_US.UTF-8` on a throwaway board:

- `check` and `release` exit 2 with only `awk: towc: multibyte conversion failure`.
- `list` exits 2 partway through, at the bad card. Under `LC_ALL=C` it succeeds.
- `post-comment.sh` turns it into `lease.sh check failed (exit 2); nothing written`.

The crash is in the awk in `read_claim`. The comment readers behind `newest()` in `post-ask.sh` have the same class of fault. Other scripts that call `lease.sh` were found by search and not run.

## Source

Split from [the post-ask card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc).
