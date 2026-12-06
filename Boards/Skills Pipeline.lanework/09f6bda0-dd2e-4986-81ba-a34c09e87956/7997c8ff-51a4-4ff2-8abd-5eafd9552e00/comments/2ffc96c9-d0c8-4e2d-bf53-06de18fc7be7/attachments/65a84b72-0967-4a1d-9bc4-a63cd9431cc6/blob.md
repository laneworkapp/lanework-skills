# Walk-throughs, commit f5702e46 (read from the committed text against commit 4811bb91; REASONED, not run)

Before: sweep.md § Inventory has only "Shaping to advance" (below the bar) -> no row for walks 1 to 6.

| # | card state | path through the block | one next step | owner file |
|---|---|---|---|---|
| 1 | handed back, no check | unmoved; "hand-back not checked" | check | counsel.md § Check |
| 2 | `CHECK: change`, nothing later | newest CHECK: change, round left | shaper, then check | counsel.md § Check |
| 3 | second `CHECK: change`, asks unposted | none left; Rounds -> open calls (a pure drop is decided) -> asks | asks | counsel.md § Check |
| 4 | `CHECK: ready`, asks unposted | "open call with no ask" | ask | sweep.md block / writing.md |
| 5a | ruled, unfolded | unfolded-answer case; "answered and unfolded" | fold, then move | writing.md § Card bodies |
| 5b | ruled, folded by the hand-back session | `modified` later from that session; nothing owed | move | lane body |
| 6 | ready, no open calls | nothing owed | move | lane body |
| 7 | live lease | row condition false | none | sweep.md |
| 8a | bounce with owner comment | later owner comment answering no ask | Shaping to advance | shaper.md |
| 8b | bounce without comment | `modified` later, no `by` | Shaping to advance | shaper.md |
| 8c | same after answered, folded asks | as 8a / 8b | Shaping to advance | shaper.md |
| 8d | silent bounce, then another session's write, no START | not shown unmoved | report | sweep.md |
| 9 | open ask, `waiting` set | second bullet | report | sweep.md |
| 10 | counsel recused, handed back | "its no-check cases apply" | asks or move | counsel.md § Check |

Across both commits: stranded card, one `CHECK: change`, later session. Row -> block: newest CHECK: change, no later hand-back ->
"a round left" -> counsel.md § Check, Rounds: a later session in the same stay continues the count -> shaper, then check as round 2.

## Limits of these walks

- 8d reports only if the writing session differs from the session on the hand-back record. A write by that same session after a silent bounce reads as its own renewal or fold.
- 8c assumes the answer was folded. An answered, still unfolded ask followed by a silent bounce hits the unfolded-answer exception -> fold, then move.
- A card at the bar with no hand-back or CHECK record has nothing to count from; only the row's "stamps show is unmoved" keeps it from being moved.
