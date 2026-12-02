---
schema: 1
kind: comment
created:  {at: 2026-12-02T02:44:13Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-12-02T02:44:13Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
VERIFICATION: GREEN (round 2, one new commit f1f96b08 on branch migrate-skill; full smoke not run)

GATE: bash tests/smoke.sh --only static,migrate,headers,usage_guard: 19 passed. migrate section alone, 10 serial runs: 10 of 10 smoke: 9 passed. check-sizes: 61 rows, 0 wrong. check-refs: 279 references, 0 missing.

CHANGES, by finding:
- Blocking 1: a symlinked lane, card, comments or comment folder, or index.md, is never followed (inside the board or out), nor anything whose real path leaves the board: one skip line, nothing written. Smoke case on a Links board with 8 links; the outside files are byte for byte unchanged and only the real comment converts.
- Blocking 2: SKILL.md step 6 now cites lanework/references/writes.md (validate) and lanework/references/founding.md § Validate; no command restated.
- Should-fix 1: 14 new fixtures plus the links case. Mutations below.
- Should-fix 2: ask, "ask" and 'ask' all count as migrated (two fixtures).
- Should-fix 3: one `:` or `,` right after the last opening handle is dropped, then leading spaces. `@kim: which?` leaves `which?`; `@kim, @sam Which?` reads only kim and leaves `@sam Which?`. Pinned by fixtures, in rules.md.
- Should-fix 4: output starts with `board <path as given>`.
- Q1 (ruling): the bare question-mark reading is a skip line ("reads as a question by its question mark alone: check by hand"), file untouched; the Options: mirror converts. In rules.md.
- Q2 (ruling): a BOM file is a skip. CRLF: lines split on LF alone, so Options:CR is no Options: line, a CR-only line is not blank, `- A: CR` has text. A CR never reaches the key; if text is empty once the CR is cut, a skip. For the blank collapse a CR-only line counts as blank. Pinned by 3 CRLF fixtures. In rules.md.
- Q3: unchanged. Notes: one rules.md line names the accepted Unicode differences.
- Other: smoke now checks each skip case by the comment's own path, and that a left-alone comment prints nothing (the earlier check could not fail).

MUTATION RESULTS: 25 single-line mutants of a scratch copy of the script, smoke --only migrate each: 24 KILLED, 1 equivalent. Killed: fence exclusion removed; span exclusion removed; email boundary removed; label max 23; label max 100; colon allowed in a label; label not trimmed; empty text accepted; Options: below the first option; trim swapped for str.strip; anyone not collapsed; .trash entered; symlinked index.md followed; waiting from any comment; folder links followed when pointing inside; comments link followed when pointing inside; quoted ask key unseen; punctuation kept; question-mark-alone converts; CR kept in text; BOM converted; CR stripped before reading; empty-after-CR not skipped; board line not printed. Survived: real-path containment check made always true. It is defence in depth behind the link checks: a folder that is not a link cannot have a real path outside the board, so no case can reach it.

PENDING: none. CHANGELOG.md, version and board Skill label untouched, as before.
