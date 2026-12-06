---
schema: 1
kind: comment
created:  {at: 2026-12-06T04:36:48Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "https://claude.ai/code/session_01FdLtFSJuw6eAb8BWKt5HYi"}}
modified: {at: 2026-12-06T04:36:48Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "https://claude.ai/code/session_01FdLtFSJuw6eAb8BWKt5HYi"}}
---
**Verdict: APPROVE.** The code does what the card asks, with one note on a pre-existing neighbouring gap.

- **Stance**: standard
- **Round**: 1
- **Card**: [Not-UTF-8 card in post-ask](../..)
- **Branch**: `fix-utf8` at `96329180`

**Blocking**: none.

**Notes**

1. `skills/work/scripts/post-ask.sh` @ 96329180 "SINCE=$(sed -n 's/^created:": a bad byte in the ask's own `--body` file, on a board below guide v130 (the old form, body copied byte for byte), under a UTF-8 locale: the comment lands, `sed` dies `illegal byte sequence`, exit 1, `waiting` unset, no set-by-hand message. Same on the merge-base, so not caused here. On v130 boards `lint-ask.sh` refuses it first. A `utf8_free "$BODY"` beside the card check would close it; the lead may file it.

**Checked**: all nine items walked, one departs from a clean pass. [The walk](attachments/517260e8-c26a-41d2-9f7c-0bfcff8fe010/blob.md).

- **Own run**: reproduced the refusals and the valid-CJK pass on throwaway boards; the failing-restamp case reproduces as exit 1 with the existing message, and exit 2 with no message on the merge-base. Not the fixer's PASS-AFTER, which is not yet posted ([plan record](../11a68757-0042-4687-97a5-012dac553c33)).
- **Fail-before**: the red log stops at the first failing block, so the valid-CJK and restamp cases are not in it; the restamp case is my own run, the CJK case REASONED.
- **Not run**: smoke.sh in any section (shared lock).
