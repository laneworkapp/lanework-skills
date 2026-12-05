---
schema: 1
kind: card
title: "The lost-ask merge line says the later ask was kept when the later edit removed it"
order: 196608
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T23:52:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:29Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card makes the merge comment say that the later edit removed a question, instead of claiming the later ask was kept.

## What is wrong

`merge_doc` in `skills/merge/scripts/lanework-merge.py` records a lost `ask` with one fixed sentence, `The comment: kept the later ask (<stamp>); the earlier (<stamp>) is below.` The same branch runs when the winning side has no `ask` at all (the base had one, the earlier side changed it, the later side removed it), and then nothing was kept.

Repro, from the repo root:

```sh
d=$(mktemp -d); git init -q -b main "$d"; B="$d/Acme.lanework"
L="$B/$(uuidgen | tr A-Z a-z)"; C="$L/$(uuidgen | tr A-Z a-z)"; M="$C/comments/$(uuidgen | tr A-Z a-z)"; mkdir -p "$M"
printf -- '---\nschema: 1\nkind: board\ntitle: Acme\n---\n' > "$B/index.md"
printf -- '---\nschema: 1\nkind: lane\ntitle: Ideas\n---\n' > "$L/index.md"
printf -- '---\nschema: 1\nkind: card\ntitle: c\n---\nbody\n' > "$C/index.md"
com() { printf -- '---\nschema: 1\nkind: comment\n%screated:  {at: 2026-01-01T00:00:00Z}\nmodified: {at: %s}\n---\nq?\n' "$1" "$2" > "$M/index.md"; }
g() { git -C "$d" -c user.name=t -c user.email=t@t "$@"; }
com $'ask:\n  for: anyone\n' 2026-01-01T00:00:00Z
python3 -B skills/merge/scripts/lanework-merge.py install "$d"; g add -A; g commit -qm base
g checkout -qb theirs; com '' 2026-01-03T00:00:00Z; g commit -qam theirs
g checkout -q main; com $'ask:\n  for: bob\n' 2026-01-02T00:00:00Z; g commit -qam ours
g merge --no-edit theirs; skills/merge/scripts/merge-board.sh "$d"
```

The report and the merge comment say `kept the later ask (2026-01-03...)`, while the merged comment holds no `ask`.

In `tests/merge-case.sh`, `OURS` is also set twice with the same line: in the equal-stamp ask block and again before the attachment check.

## Proposal

- Two forms of the line, chosen by whether the winning side holds an `ask`:
  - it does: today's sentence, byte for byte;
  - it does not: `The comment: the later edit (<stamp>) removed the ask; the earlier ask (<stamp>) is below.`
- "Removed" is always true there: the line is only written with no winning `ask` when the base had one, the earlier side changed it and the later side dropped it.
- The `The earlier ask` label, the fence, which side wins and the removal-against-a-later-edit rule (the edit stays, no line) are unchanged.
- Delete the second `OURS` line in `tests/merge-case.sh`; keep the first.
- **Rejected**: one sentence for both forms ("kept the later edit's ask, if any"): it loses the plain statement of what happened and changes a line that existing assertions check. Rewording the equal-stamp line: "later" on a tie was ruled on the source card.

## Files

- `skills/merge/scripts/lanework-merge.py`: the `ask` branch of `merge_doc` picks the sentence.
- `tests/merge-case.sh`: one new card in the all-rows case (its id in the id list, a base ask, side A edits it, side B removes it later), the assertions below, the card in the list that wants exactly one merge comment, and the second `OURS` line removed.

No change to `skills/merge/references/rules.md` (it covers a removed ask and quotes no sentence, so README sizes stay) or to `docs/scripts/merge.md` (its ask paragraph, "A removed question is kept the same way", still reads true).

## Verification

`tests/smoke.sh --only merge` (`sec_merge`, `merge-case.sh` in `merge`, `rebase` and `nodriver`), then the whole smoke.

- The new case, in all three modes: the comment ends with no `ask`; the merge comment carries the new sentence, prefixed `Comment <id8>:`, with both stamps and names, and the earlier key whole. Red on main with the old sentence, green after.
- The two existing ask assertions pass unchanged.

## Done when

- The repro's report and merge comment say the later edit removed the ask, with both stamps.
- A lost ask against a later ask reads byte for byte as it does today.
- `tests/merge-case.sh` sets `OURS` for the ask and attachment checks once.
- `tests/smoke.sh` passes.

## Risks

- Anything matching on the words `kept the later ask` misses the removed form; in the repo only `tests/merge-case.sh` does, on the two-asks cases.
- [The kindless-label merge failure](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f127e6ee-fb97-41fb-95b5-48ec80c0c9e7) and [the merge-case validator probe](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6027b588-8db4-477d-a68d-27b772f6cf7d) edit `tests/merge-case.sh` too, the first also `lanework-merge.py` in another function: land one at a time and rebase the next.

## Recommendation

Build: the wrong sentence reproduces on main and the fix is one message and one test card, sonnet tier, standard review.

## Source

Notes from the review of [The merge comment for a lost question reads oddly, names no stamps, and equal stamps are unruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f3aa934a-2202-49ad-b947-765c683a5935).
