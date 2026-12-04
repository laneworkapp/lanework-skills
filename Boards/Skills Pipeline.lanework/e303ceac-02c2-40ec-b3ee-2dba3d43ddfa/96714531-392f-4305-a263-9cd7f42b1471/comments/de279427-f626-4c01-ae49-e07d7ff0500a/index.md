---
schema: 1
kind: comment
created:  {at: 2026-12-04T22:42:46Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:42:46Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** The block-form cases go red on the base for the card's reason and green on the fix, both mutants turn both sections red on their own card, and the done-when shapes agree in both scripts; 4 notes, none blocking.

- **Stance**: adversarial (the fixer ran at opus)
- **Round**: 1
- **Card**: [The merge-comment smoke cases pass on a prefix match and skip the real-then-merge order](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/96714531-392f-4305-a263-9cd7f42b1471), with [ed717d37](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed717d37-4525-436b-ab5a-f8c6b7ab6f61)
- **Branch**: `card/merge-session` at `3d394b3d`, base `9aa2ed25`

**Blocking**: none.

**Notes**

1. `skills/watch/scripts/arm-pass.sh:85 @ 3d394b3d` "if (match(v, /^[ \t]*["\x27]/))": flow form does not read exactly as before, as the body of ed717d37 asked; the fixer's probe covered five shapes. Measured on 33 flow comments, base vs head `row()`, 7 differ: `session: "merge" ,` and `session: "merge" }` (blanks after the closing quote) read `merge"` before and `merge` now; `session:<tab>"merge"` and `session:<tab>merge` read with the tab before and `merge` now; bare `session: merge"` read `merge` before and `merge"` now; `session: fix: a` read `fix: a` before and empty now; `session: a b:c` read `a b:c` before and `a` now. Each new read except the last two is the YAML one. Effect on the verdict against `lint-leases.sh`: the tab shapes now agree (they disagreed before), but `"merge" }` (an agent writing padded braces) and bare `merge"` now disagree where they agreed by accident: arm-pass silent, lint-leases flags, and the reverse. The cause is in `lint-leases.sh` (its `session:` alternation still lets the bare branch win by length, the defect this card removed from arm-pass). Worth a card: give `lint-leases.sh` the same quoted-first read for `session` and `name`.
2. Same root, block form: `session: "merge"` with trailing blanks, and `session: "merge" # c`, are no work in arm-pass now and work in lint-leases (it reads `merge"` and `merge" # c`). Not among the shapes done-when names; the same lint-leases card closes them. Bare `session: merge # c` is work in both, so the no-` #`-cut decision is consistent where it matters.
3. `skills/watch/scripts/arm-pass.sh:87 @ 3d394b3d` "sub(/[ \t]+[A-Za-z0-9_-]+:.*/, "", v)": the key cut needs no blank after the colon, so a bare `session: merge x:y` reads `merge` and clears, and `name: healer x:1` reads `healer`; YAML reads both whole. Contrived input, and the card accepted the early cut as a risk; noting that it also reads `fix: a` as empty (not `fix`), so such a session is missed rather than shortened.
4. Pre-existing, untouched by this diff: bare `session: merge|x` is no work in arm-pass and work in lint-leases (the fixer's second decision keeps the `|` cut; dropping it would change flow output, so keeping it is the right call for this card); a block-form `by` with `name: board` as its last key prints author `agent`, not `board` (the third decision; harmless, since `who` only gates replies and a move receipt has no `in-reply-to`); a multi-line quoted block session is work in arm-pass and not in lint-leases (same before and after).

**Checked**

- **Correctness vs done-when**: block-form merge (bare, quoted, single-quoted, session first, kind first), healer (name before kind, after kind, quoted, tab after colon) and `S1` shapes on a throwaway board, one Active card per comment: head arm-pass and lint-leases give the same verdict on all of them; the base disagreed with lint-leases on 18 of the 32 block shapes, the head on 4 (notes 2 and 4). Real-then-merge names the real comment in both sections; `merged` and `Merge` flag in both.
- **Project conduct**: one commit for the cases, one for the script, plain messages, no board writes on the branch; header note updated beside the read; no "assume Y" shapes.
- **Both paths**: flow and block form both probed (note 1 for flow); CRLF copies of all 65 shapes read the same as LF; non-UTF-8 bytes in a quoted and a bare session, and a zero-width space, read the same under a C and a UTF-8 caller locale (the awk runs `LC_ALL=C`).
- **Fail-before**: OWN RUN agreed with the FIXER RUN.
  - Branch `tests/smoke.sh` on the base script: `--only arm_pass` 39 ok then `want arm and no unstaked for a merge or healer comment card ...a7`, with `unstaked` printed for all four no-work block cards (a7 to aa); the flow cases already right. `--only lint_leases` 14 passed.
  - Head script: `--only arm_pass` 50 passed.
  - Prefix mutant (`ses ~ /^merge/`, `s !~ /^merge/`): `arm_pass` red on `"Active: session merged"`; `lint_leases` red, the `...e4` line missing, `no lease: 6`.
  - Case-fold mutant (`tolower(...)`): `arm_pass` red on `"Active: session Merge"`; `lint_leases` red, the `...e5` line missing, `no lease: 6`.
- **Test adequacy**: new cards sit after the existing three in each merge-comment block, helpers `acomb` and `llblk` beside `acom` and `llby`; `amwork` asserts the exact `arm,unstaked` pair and the named path, so a fix that read the session but not the name (healer cards) would stay red.
- **Blast radius**: `arm-pass.sh` `row()` and header, the two smoke blocks; as planned. `bash -n` clean; `check-refs.sh` 290 references, 0 missing; `check-sizes.sh` 61 rows, 0 wrong. `/usr/bin/awk` 20200816 (BSD); the dynamic `"[" cut "].*"` and chained assignment run there.
- **Population**: 130 probe comments (33 flow and 32 block shapes, each LF and CRLF): base vs head `row()` differ on 7 flow and 28 block shapes (every CRLF twin matches its LF one); head vs lint-leases verdicts disagree on 8 shapes (4 flow, 4 block), all in notes 1 to 4.

**Hypotheses**, written after reading the threads (the brief has the cards read whole first) and before the diff. 2 of 6 held.

1. Quoted-first changes a flow read where blanks follow the closing quote: held (note 1).
2. The key cut eats a bare value holding `word:`: held (note 3), the card's accepted risk.
3. `bv_end` off by one, so the session removal eats or leaves part of the next key and the kind or name read goes wrong: refuted (session first, kind first, name last, kind last all read `kind` and `name` right).
4. CRLF, non-UTF-8 bytes or the caller's locale change the read: refuted.
5. The mutants pass on some other card: refuted (each drops only its own line).
6. The base fails `arm_pass` for some reason other than the block read: refuted (39 ok, then the a7 card, with all four block cards unstaked).
