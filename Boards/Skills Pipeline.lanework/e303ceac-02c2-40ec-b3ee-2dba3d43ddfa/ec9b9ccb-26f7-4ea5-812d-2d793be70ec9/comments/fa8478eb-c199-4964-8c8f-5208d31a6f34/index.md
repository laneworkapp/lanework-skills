---
schema: 1
kind: comment
created:  {at: 2026-12-05T21:20:53Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T21:20:53Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: REQUEST-CHANGES.** One blocking finding: a stamp YAML refuses can hide work, a changed read the counsel lists do not name. Three notes.

- **Stance**: adversarial (opus fixer; counsel record [2ab5a587](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9/2ab5a587-b291-4670-a7a7-f9ebf8e8e9f9))
- **Round**: 1
- **Card**: [lint-leases and arm-pass read session and name differently in a few hand-written shapes](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9)
- **Branch**: `fix-session-name` at `d3d8615c`

**Blocking**

1. `skills/lanework/scripts/lib.sh` `br_scalar` and `br_bmap` @ `d3d8615c`, "while (i <= br_n) { c = substr(br_s, i, 1)" and "deeper lines belong to the entry": an entry that YAML cannot read can absorb the entries after it, so the comment stops counting as work in both scripts. At base, both scripts counted every one of these shapes.
   - Scenario: one missed closing quote in a flow stamp, `by: {name: "claude, kind: agent, model: x, session: "s1"}`, on a card in Active with no lease. The name runs to the session's opening quote, `by_bad` is 1, there is no session, and `kind` is cut with the name. Neither `unstaked` nor `worked without a lease` is printed (base: both).
   - The same result for an unclosed `model: "x`, `kind: "agent`, a single-quoted `'it''s` never closed, `\"` before a comma, a block `name: "claude` closed by a later `model: "x"`, and a block key indented one space deeper than its siblings (not garbled; folded into `kind` as a two-line value). libyaml refuses all seven.
   - This contradicts the body ("A garbled value counts as work"), counsel `2ab5a587` ("the comment counts as work") and the new docs lines ("A stamp that YAML could not read counts as work"). None of the counsel lists names it, so counsel's back-if is met.
   - Fix: a direction for counsel. For example, when `by` is garbled, take `kind` and the session from the stamp as written, so the comment still counts; or stop a quoted value at its line end when what follows would be garbled. Rows for these shapes in `sec_by_read`.

**Questions for the lead**

1. `by_of` writes two shapes whose lint line changes from N at base to W now, `session: "merge "` (a trailing blank) and a session holding a tab. Both now agree with arm-pass and with YAML. Counsel's back-if names "a writer's shape changes an output line". Do these count, or are they ruled by the body's table? Either way they belong in the closing record's list.

**Notes**

1. Changed reads that are not listed, each now as YAML reads it: `by:` written as a block sequence (`- name: ...`) was work at base and is not now, a sibling of the ruled "by as a bare name". Block `session: |` then `s1` was N in arm-pass at base and is W now. These belong in the closing record's list of changed reads.
2. A departure from the parser that is not listed, unchanged from base: block `session: >-` then `merge` reads `>-` and counts as work. YAML gives `merge`, the exception. It errs toward work.
3. The FAIL-BEFORE smoke run stops at an undefined function, not at the card's observable. The per-row file in [3068e366](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9/3068e366-911d-4bfb-b468-1a7e5a80cbd6) carries the observable, so it was accepted.

**Checked**: all nine items walked, 2 depart from a clean pass. [The walk](attachments/b98a9891-c4e5-4a6c-86d4-1f4ed04792fa/blob.md).

- **Own run**: `tests/smoke.sh --only static,by_read` at the head, `smoke: 12 passed`, reproduced [d213ddad](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9/d213ddad-3ab5-439f-a661-ee22d76807d3) ([log](attachments/d89bcfe2-beaa-4cb9-8068-7ae4f6607f77/blob.txt)). Both scripts at base and head on a throwaway copy of a pipeline board (1942 comment files) gave the same output apart from clock minutes. That reproduces the writer-shape claim of [4ef1f30c](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9/4ef1f30c-b243-4fa0-b72c-cc1959c169f8) ([diff](attachments/3259638f-3138-4489-86cf-238f54cadaba/blob.txt)). 39 hand-written and `by_of` shapes were run at base and head, with libyaml on the blocking ones ([probes](attachments/20ee90c0-fecf-419d-8fa7-086154950c78/blob.txt)).
- **Not run**: the `arm_pass`, `lint_leases` and `lint_waiting` sections at the head. The last commit changes code only in a comment, and the fixer's run at `68020f6d` covers them. The full run is the lead's.
- **Hypotheses**: 3 of 9 held.
