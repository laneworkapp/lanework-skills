---
schema: 1
kind: card
title: "The merge fails a board when each side adds a different kindless label to one card"
order: 197632
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T22:35:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card stops the merge from failing a board whose only fault is that both sides' retired entries survived the merge.

## What is wrong

`cmd_resolve` in `skills/merge/scripts/lanework-merge.py` compares the validator's `DEPRECATED` lines after the merge with those on each side's commit (`HEAD` and the operation's head). Lines are counted by `deprecated_key`, which drops the array index, and a key fails the board when its count is above the larger of the two sides' counts (`have[k] > max(s[k] for s in sides)`). A union of two lists can hold more entries than either side, so an honest merge fails.

Repro, from the repo root:

```sh
d=$(mktemp -d); git init -q -b main "$d"; B="$d/Acme.lanework"
L="$B/$(uuidgen | tr A-Z a-z)"; C="$L/$(uuidgen | tr A-Z a-z)"; mkdir -p "$C"
cp -R "Boards/Skills Pipeline.lanework/.schema" "$B/.schema"
printf -- '---\nschema: 1\nkind: board\ntitle: Acme\n---\n' > "$B/index.md"
printf -- '---\nschema: 1\nkind: lane\ntitle: Ideas\n---\n' > "$L/index.md"
card() { printf -- '---\nschema: 1\nkind: card\ntitle: c\nlabels: [%s]\nmodified: {at: %s}\n---\n%s\n' "$1" "$2" "$3" > "$C/index.md"; }
g() { git -C "$d" -c user.name=t -c user.email=t@t "$@"; }
card '{text: "x"}' 2026-01-01T00:00:00Z base
python3 -B skills/merge/scripts/lanework-merge.py install "$d"; g add -A; g commit -qm base
g checkout -qb theirs; card '{text: "x"}, {text: "d"}' 2026-01-03T00:00:00Z theirs; g commit -qam theirs
g checkout -q main; card '{text: "x"}, {text: "c"}' 2026-01-02T00:00:00Z ours; g commit -qam ours
g merge --no-edit theirs; skills/merge/scripts/merge-board.sh "$d"; echo "rc $?"
```

The merged card holds `x`, `c` and `d`. The report says `FAILS validation` and the script exits 1: three kindless entries against two on each side. Two entries replacing one base entry (base `x`, ours `c`, theirs `d`) fail the same way, two against one.

Two smaller gaps from the same review:

- The `retired` mode of `tests/merge-case.sh` cannot catch `deprecated_key` keeping a card's lane in the key: in every sub-case the card ends where one side's commit has it.
- `side_deprecated` returns an empty list when `git archive` fails for any reason. A side that has the board but cannot be read counts as having no retired keys, and nothing says why the board then fails.

## Proposal

- **The rule**: a key is new when the after-run holds more copies of it than the two sides' commits hold together (the sum of the two counts, not the larger). A key on neither side still fails. With no operation in progress there is one side, so nothing changes there. No base tree and no third archive.
- **Why the sum**: the validator's line names an array index, not the entry, so only counts are known, and the sum is the only count bound that no union of the two sides can pass.
- **Rejected: ours + theirs − base**, the count this card first proposed. It fails honest merges: base `x`, ours `c`, theirs `d` merges to 2 against a bound of 1, and base `x`, ours none, theirs `X` (an edit beats a removal) merges to 1 against a bound of 0.
- **Rejected: matching entry by entry** across the three parsed documents: exact, but new machinery for a tripwire.
- **A failed read says so**: a side whose commit has no such board stays silent and empty. A side that has the board and fails to extract (a non-zero `git archive`, or an error unpacking it) gets one stderr line naming the board and the side, and still counts as empty. That can only fail a board, never pass one. Exit codes and the report paragraph do not change.
- **Order**: tests first, red on main, then the rule.

## Files

- `skills/merge/scripts/lanework-merge.py`: the bound in `cmd_resolve`; `side_deprecated` tells "no such board" from a failed read and prints the stderr line; the module docstring's `resolve` exit paragraph states the count.
- `skills/merge/references/rules.md`: the "How it runs" sentence on the pass ("as a multiset") states the sum. The Principle bullet stays unless it no longer reads true.
- `tests/merge-case.sh`, `retired` mode and its header comment:
  - three merge shapes on the card both sides edited: each side adds a different kindless label; both sides replace one base entry with their own; one side removes an entry the other edits;
  - a control whose stand-in validator repeats an existing line until the working tree holds more copies than both sides together;
  - an untouched retired card moved by hand, after the merge stops, to a lane neither commit has;
  - a side whose board exists and whose extract fails (a `git` shim on `PATH` that fails `archive`).
- `tests/smoke.sh`: the `ok` line for the `retired` mode in `sec_merge`, to name what it now covers.
- `docs/scripts/merge.md`: the `resolve` exit-1 row and the retired-key bullet state the count; the Output row names the new stderr line.
- `README.md`: § Sizes for `merge` (`references/rules.md`, the total and the summary row).

## Verification

`tests/smoke.sh --only merge` (`sec_merge`, which runs `merge-case.sh` in `retired` mode), then the whole smoke.

- "Each adds" and "both replace": red on main (`FAILS validation`), green after; each entry lands exactly once, exit 0 with the retired-keys note.
- "Edit beats removal": green on main and after. It goes red under ours + theirs − base.
- The over-count control and the existing stand-in control: exit 1, on main and after. The over-count control must go red when the sides are compared as a set; prove it by mutation and quote the red run.
- The hand-moved card: green on main and after. With `deprecated_key` changed to keep the lane, it goes red; prove it by that mutation and quote the red run.
- The failed read: the stderr line names the side. On main there is no such line.

## Done when

- The repro exits 0, its report says the retired keys were already on the board, and the card holds `x`, `c` and `d` once each.
- A `DEPRECATED` line on neither side, and one held more often than both sides together, still exit 1.
- A failed read of a side that has the board prints one line naming it.
- `rules.md`, `docs/scripts/merge.md` and the docstring state the sum.
- `tests/smoke.sh` passes, README sizes included.

## Risks

- The sum passes a merge that writes twice an entry both sides hold. The label merge's own cases guard that, and the new cases assert each entry lands once.
- The change loosens a guard, and the rule it replaces shipped with a false fail: review is adversarial. A merge shape that passes ours + theirs with no merge fault sends the card back to shaping.
- A silent "no such board" side gets no case of its own; it is today's behavior.
- [The lost-ask merge line](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ba859874-a6ce-41fc-bd13-1f6b6a2dbe3d) and [the merge-case validator probe](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6027b588-8db4-477d-a68d-27b772f6cf7d) edit `tests/merge-case.sh` too, the first also `lanework-merge.py` in another function: land one at a time and rebase the next.

## Recommendation

Build: the false fail reproduces on main and the fix is one bound, with its own branch, sonnet tier and adversarial review.

## Source

A note from the review of [The merge may fail a board on retired keys it did not write](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d8b23f7-5822-42c1-83cd-1953fbddd775).
