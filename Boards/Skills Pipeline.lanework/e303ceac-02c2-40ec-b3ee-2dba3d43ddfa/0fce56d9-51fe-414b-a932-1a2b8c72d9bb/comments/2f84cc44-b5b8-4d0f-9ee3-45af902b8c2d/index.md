---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:35:04Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:35:04Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: REQUEST-CHANGES.** One blocking finding: running `row()`'s awk under `LC_ALL=C` lets bytes that are not UTF-8 through to the `sort | cut` pipeline after it, which still runs in the caller's locale, so `arm-pass.sh` exits 2 partway through the sweep. 3 notes.

- **Stance**: adversarial (set by the lead)
- **Round**: 1
- **Card**: [Answer kind read as not the owner's in block-form comment and digit-key shapes, and with Unicode spaces](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0fce56d9-51fe-414b-a932-1a2b8c72d9bb)
- **Branch**: `card/by-kind` at `9a80de5c`, reviewed against base `1273b9bc`

**Blocking**

1. `skills/watch/scripts/arm-pass.sh:129 @ 9a80de5c` "done | awk -F'|' '{ print $3 \"|\" $0 }' | sort | cut -d'|' -f2-)": `row()` now runs its awk under `LC_ALL=C` (line 72, "LC_ALL=C awk \"$BY_KIND_AWK\""). A byte that is not valid UTF-8 in a comment's first body line or its `session` value (a Latin-1 `\351`, for example) now reaches `sort` and `cut`, which run in the caller's `en_US.UTF-8`. `sort` stops with `sort: Illegal byte sequence`. Under `set -euo pipefail` the run exits 2, which the header reserves for "usage or setup, nothing printed", and every card and lane after that one is dropped. Measured on throwaway boards (a lane with an unanswered ask card, then a card holding one such comment): at the base the run exits 0 and prints every row; that card's row degrades to `arm` and awk prints a `towc` error. At the head the run exits 2 with `sort: Illegal byte sequence`. A second board with valid non-ASCII text everywhere plus one such comment in a later lane: the head loses that lane's `unmarked` row. Under `LC_ALL=C` the head is fine. `lint-waiting-clears.sh` is not affected (exit 1 and correct output in both locales; better than the base, which had the awk error). Fix: run the whole pipeline bytewise, `LC_ALL=C awk -F'|' ... | LC_ALL=C sort | LC_ALL=C cut -d'|' -f2-`. `LC_ALL=C sort` alone is not enough: `cut` then fails with `cut: stdin: Illegal byte sequence`. With all three under C, a patched copy in my temp dir exits 0 on all three bad-byte boards (body, session, name) and prints, under `en_US.UTF-8`, the same rows on the non-ASCII board as the head prints under C. The sort key is ASCII (the stamp, then the uuid), so the order does not change. Add a smoke case: a comment whose first body line has a bad byte, run under `en_US.UTF-8`, expecting exit 0 and the rows of later cards.

**Notes**

1. `tests/smoke.sh` BKY/AKY @ `9a80de5c`: no case covers the tab-then-`#` cut. I judge that superset right, not a scope change: YAML separates a comment from a value by white space, which is a space or a tab, and the fixer recorded the decision. A one-line case `kind: human<TAB># me` in each list would pin it.
2. `skills/lanework/scripts/lib.sh:601 @ 9a80de5c` "match(blk, /kind:[ \t]*/)": `kind:human` with no blank after the colon reads as the person, though YAML reads it as the plain scalar `kind:human`, not a key. A quoted next key (`"q": y`) or a dotted one (`.x: y`) after a bare value is not cut, so the value runs on and reads as not the owner. This is old behaviour, outside the card's scope, and rare.
3. Same line: `by_kind` takes the first `kind:` in the block, so `name: "kind: human"` before `kind: agent` returns `human"`. That fails safe (not the owner), and it is old behaviour too.

**Checked**

- **Correctness vs done-when**: `by_kind` probed directly under `LC_ALL=C` on 28 shapes. The person: `# me` and tab `# me` in block form; `v2:`, `2:` and `-x:` next keys; quoted or bare U+00A0, U+3000 and U+202F on either side; `"human"  # c`; `human,}`. Not the person: quoted `"human # x"` and `'human # x'`; `human#me`; a no-break space before `#`; half sequences (`\342\200`, `\302`, `\240`, a stray `\200\200`); a value of only no-break spaces (empty); `[human]`; `hu man`; `hum<a-umlaut>n`. All three of the card's shapes now read as the person in both scripts and both locales.
- **Project conduct**: the cut lives once, in `lib.sh` `BY_KIND_AWK`. The old inline cut is gone: a `grep` for `A-Za-z_-]+:` under `skills/` finds nothing, and `by_kind` is called only from the two scripts. Only BSD awk features are used (octal string escapes, a dynamic regex built by concatenation). `bash -n` is clean on all 3 files and `check-refs.sh` passes. No guide version number appears under `skills/`. Board writes and skill changes are in separate commits.
- **Both paths**: both scripts were compared base against head, in C and `en_US.UTF-8`, on a throwaway board with non-ASCII board, lane and card titles, author names, session values and body lines. With valid UTF-8 the only difference is the intended one: an answer stamped `"Human<nbsp>"` reads as the owner under C. Each script's head output is identical in both locales. `show_name` copies bytes unchanged under C, and `tolower` on a name is only compared with ASCII words. The arm-pass path that reads text that is not UTF-8 is the blocking finding.
- **Fail-before**: OWN RUN agreed with the FIXER RUN. With the branch's `tests/smoke.sh` in my scratch worktree at `1273b9bc`: `--only lint_waiting` passed 6 cases, then the new case failed on `kind: human # me` under C (an extra `NO-QUOTE` for card 1). `--only arm_pass` passed 49 cases (the existing kind loop included), then failed on `kind: human # me` (`unmarked`). The scratch file was restored afterwards.
  - Passing at the head: `--only lint_waiting` 24 passed, `--only arm_pass` 50 passed.
  - Do the tests discriminate (E2)? The half-sequence cases (`"human\302"`, `"human\240"`) fail a byte-class trim. `human#me` fails a cut at any `#`. Card 9 in the lint case makes sure the lint run reached the end.
- **Test adequacy**: each case sits right after the matching existing kind loop, in `sec_lint_waiting` and `sec_arm_pass`, with the same lists in both. The arm-pass error-path case is missing (Blocking 1).
- **Blast radius**: 4 files (`lib.sh` +16, the two scripts 6 lines each, `smoke.sh` +24), exactly the card's Files list. No other churn.
- **Population**: 28 direct probes. Base and head compared on 4 throwaway boards, each script in 2 locales. Smoke: 24 lint cases and 50 arm-pass cases.

**Hypotheses**, written before reading the [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0fce56d9-51fe-414b-a932-1a2b8c72d9bb/ac35bc97-8cfe-49ce-be19-335b75b0644e) and the [evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0fce56d9-51fe-414b-a932-1a2b8c72d9bb/1ba9dad4-8065-4fc5-ba6b-91aaf32ebb3d). 1 of 6 held.

1. `LC_ALL=C` changes another field the scripts print (names, titles, first lines, `show_name`, `tolower`): held, in a different form. The fields themselves are the same bytes. The breakage is in arm-pass's pipeline after the awk, on bytes that are not UTF-8 (Blocking 1).
2. The comment cut or the any-key cut turns something that is not the person into `human` (a `#` inside quotes, flow form, a no-break space before `#`): refuted, see the probes above.
3. The whole-sequence trim trims half a character, or a value of only spaces reads as `human`: refuted.
4. The two scripts disagree on a shape, or a copy of the old cut is left behind: refuted.
5. A gawk-only feature: refuted.
6. The new cases pass for the wrong reason, or the existing ones change: refuted. They fail at the base on the stated shape, and the existing loops pass at both base and head.
