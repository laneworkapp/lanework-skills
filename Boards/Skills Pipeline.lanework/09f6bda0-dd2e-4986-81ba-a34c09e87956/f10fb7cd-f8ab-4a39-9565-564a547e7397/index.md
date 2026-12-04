---
schema: 1
kind: card
title: "Writers ignore the guide's version gates for the ask key and for waiting lists"
order: 9216
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T01:00:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:29:59Z
---
This card makes the writers hold the two version gates the in-board guide sets: the `ask` key only from the key's guide on, and a `waiting.for` list only from the list's guide on.

## What is wrong

The guide sets two gates the scripts do not hold:

1. The `ask` key is written only on a board whose guide line reads v130 or later. `migrate-asks.py` has no version check (`skills/migrate/SKILL.md` gates it in prose only), and `post-comment.sh --ask` has none either.
2. A `waiting.for` list is written only on a board at v105 or later, because an older build reads a list as no one and never clears it. `post-ask.sh` writes a list on any board.

Repro: on a board whose `CLAUDE.md` line 1 reads `lanework-agent-guide v129`, `migrate-asks.py --dry-run` prints `would convert 1` and exits 0, and `post-comment.sh --ask K` writes `ask:` with exit 0. On boards stamped v100, v104, v110 and v129, `post-ask.sh ... --for kim --for bob --option 'A: x' --option 'B: y'` writes `waiting: {for: [kim, bob], ...}` with exit 0 on all four.

## Proposal

Both gates become refusals, read from `skills/lanework/scripts/lib.sh` so each number lives in one place. A board with no readable stamp passes both, as [88adebf6](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63) decides.

- `post-comment.sh --ask` refuses unless `key_only_asks` holds: exit 1, nothing written, one line naming the board's guide number and the gate's. `post-ask.sh` and `file-question.sh` only pass `--ask` at the gate, so neither changes.
- `migrate-asks.py` asks `lib.sh` itself (`bash -c '. lib.sh; key_only_asks <board>'`, so the number is not copied into Python). Below the gate it refuses: exit 1, nothing written, the same kind of line. `--dry-run` still prints its plan and adds one stderr note that applying would refuse, as it already does for uncommitted files. No override flag: it would write what the guide forbids. The remedy is opening the board once in the current app, which rewrites the guide.
- `lib.sh` gains `WAITING_LIST_GUIDE=105` and `waiting_lists_ok <board>` beside `ASK_KEY_ONLY_GUIDE`, same no-stamp reading. `post-ask.sh` with two or more `--for` handles on a board below it refuses: exit 1, nothing written, "ask one handle, or anyone". Writing one handle silently was rejected: it would drop people the caller named.
- Comments name no guide version string (smoke's `names_guide_version` scan stays clean).

## Files

- `skills/lanework/scripts/lib.sh`: `WAITING_LIST_GUIDE`, `waiting_lists_ok`.
- `skills/work/scripts/post-comment.sh`: the `--ask` gate, header line.
- `skills/work/scripts/post-ask.sh`: the list gate, header exit list.
- `skills/migrate/scripts/migrate-asks.py`: the gate in `main()`, header refusals.
- `skills/migrate/references/rules.md` § Refusals: the guide-version refusal and the dry-run note.
- `skills/migrate/SKILL.md`: flow step 1 and step 4 name the refusal and its remedy (open the board in the app).
- `skills/work/references/writing.md` § The ask: one clause on `post-ask.sh` refusing several handles below the list gate.
- `tests/smoke.sh`: the cases below.

## Verification

Smoke cases, each on both sides of its number (boards stamped with `mkguide`):

- `post-comment.sh --ask`: at 129 exit 1 and no comment written; at 130 the key lands.
- `migrate-asks.py`: at 129 exit 1, the board byte for byte as before, the line names 129; `--dry-run` at 129 exits 0 with the note; at 130 and with no stamp it converts.
- `post-ask.sh` with `--for kim --for bob`: at 104 exit 1, card and comments unchanged; at 105 the list lands. At 104 one `--for kim` still posts.

Then `tests/smoke.sh` whole, and the repro above rerun on a scratch board.

## Done when

- `post-comment.sh --ask` and `migrate-asks.py` refuse below the key's gate with a line naming the board's guide number; the dry run notes it.
- `post-ask.sh` refuses two or more handles below the list's gate.
- The smoke cases above pass.

## Risks

- A board stuck below a gate (nobody opens it in a current app) can no longer be migrated or asked several people at once. Intended: that is the guide's rule.
- Built without [88adebf6](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63) first, `migrate-asks.py` and `post-comment.sh --ask` would also refuse a board that has no guide yet.
- [14d99921](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c) edits `migrate-asks.py` and `rules.md` too, in other functions and sections: no conflict, but rebase whichever lands second.

## Recommendation

Build, with [88adebf6](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63) merged in: one change to how writers read the guide's gates, small, and each refusal is a few lines with a smoke case on each side.
