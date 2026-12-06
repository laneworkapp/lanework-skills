---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:53:27Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:53:27Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: red cases first in `sec_start_card`, then one `cat` of `--comment` into a `mktemp` copy after the readable check; the START test and `post-comment.sh --body` read the copy.**

- **Tests** (one contiguous block, case 17, end of the section): `--comment` through process substitution, `/dev/stdin` from a file and from a pipe, a small and a 64 KB-plus START each, compared byte for byte with what a file lands; a directory; a piped non-START (pin); no `start-card-comment.*` left after a success, a refusal, a failed stake, a TERM during the stake and a TERM during the record.
- **Code**: `COPY=$(mktemp .../start-card-comment.XXXXXX)`, an EXIT trap set with it, `cat -- "$COMMENT" >"$COPY" 2>/dev/null` else the unreadable refusal (exit 1, the caller's path). `cleanup` replaces the trap and removes the copy after its `wait`. The copy's name does not match `start-card.*`, so the existing `sctrap` glob is unaffected.
- **Docs**: the `--comment F` row in `docs/scripts/work.md` and the script header.
