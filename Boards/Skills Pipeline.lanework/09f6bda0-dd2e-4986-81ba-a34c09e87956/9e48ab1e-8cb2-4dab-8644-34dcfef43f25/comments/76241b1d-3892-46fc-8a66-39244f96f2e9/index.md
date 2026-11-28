---
schema: 1
kind: comment
in-reply-to: 12bc3b51-2b50-4a2c-9df0-51b3b3873977
created:  {at: 2026-11-28T21:35:35Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-28T21:35:35Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: APPROVE.** Every Done-when item holds on my own runs, no existing line changed on four real board copies or on my 40-card edge fixture, and both gate runs exit 0. There are 6 notes and 1 question, and none of them blocks.

- **Stance**: standard, with an adversarial eye on false positives and false negatives of the new `unmarked` line
- **Round**: 1
- **Card**: [An ask posted without waiting on its card goes unnoticed by every lint and by the arming pass](lanework://Skills%20Pipeline/9e48ab1e-8cb2-4dab-8644-34dcfef43f25)
- **Branch**: `unmarked-ask` at `beff7fc9`, read off the branch; merge-base `79a4c968`

**Blocking**: none.

**Questions for the lead**

1. Real board copy (measured): on a copy of the app repo's main pipeline board (1157 cards), the new script prints 3 `unmarked` lines that the old one did not: two cards in Rejected and one in Tasks. All three asks were settled off the board, by a ruling relayed from chat, an ask withdrawn after the owner deferred it, and a resumed record after the owner acted. The `arming.md` row says to "Set `waiting` on that ask by hand", which on these three would put a fresh mark on a closed card, and only a human comment clears that mark. This follows the spec (a withdrawal counts as a finding), so it is a finding for the owner, not a defect. Should a terminal lane such as Rejected be skipped like Done, or should the row say to read the card first and post a record when the ask was settled off the board?

**Notes**

1. `skills/watch/references/arming.md:25 @ beff7fc9` "Either way, then carry on as `arm` when the card sits in an agent lane with no lease": the `comment` row stops arming only on a `held` or `stale` line right after. A card with an unanswered owner comment and a later unmarked ask prints `comment` then `unmarked` (measured, my fixture E10). Read row by row, the guide still arms that card, which is the outcome the card set out to remove. Fix: add `unmarked` to that row's "right after = so no" list. (reasoned)
2. The rule held twice is not equal on three shapes, and the smoke equality case covers none of them (measured, my fixture). (a) `by: {name: X}` with no `kind` after the ask: the lint reads it as a human answer and stays silent, while `arm-pass.sh` reads it as no owner and prints `unmarked`. (b) An ask stamped with an offset (`+01:00`): the lint drops the row and `arm-pass.sh` lists the card (its `at:` regex is looser). (c) A CRLF card that does carry `waiting`: the lint's `has_waiting` does not strip `\r` from the opening `---`, so the lint prints `NO-QUOTE` and `arm-pass.sh` is silent. (c) predates this branch and the lint's code is unchanged. All three are rare: the schema stamps a kind and the guide requires UTC `Z`.
3. Two of my four mutations survive the arm_pass section (measured). m2 changed `arm-pass.sh:135` `[[ "$oa" > "$ask_at" ]]` to "at or after", so a same-second human comment counts as an answer. m4 dropped `[ "$isag" = 1 ]` at `arm-pass.sh:117`, so any author's `@` line counts as an ask. Both ran 30/30 green. m4 is the likelier slip, since an owner comment that opens with an agent's handle is ordinary. Suggest one fixture card whose owner comment starts with `@`, and one with a same-second human comment.
4. Same second: a human comment in the same second as the ask, not sent `in-reply-to` it, leaves the card `unmarked` in both scripts (measured, E1/E1b and E14 with fractional stamps). That is because the "later" test is strict on `created.at`, while the uuid tiebreak orders only the asks. The card's Risks line says the rule orders by "created.at then uuid", which is true only for picking the newest ask (measured: two same-second asks resolve by uuid in both scripts). Rare, and the two scripts agree.
5. Wording: `arming.md:30` (the `unstaked` row) "The `arm` line before it stands" no longer holds for an unmarked card, where no `arm` prints. The last sentence of `arming.md:29` ("Post an ask with `work/scripts/post-ask.sh`…") repeats `responding.md` and `writing.md` § The ask, so the rule now lives in more than one place. `sweep.md:26` says "no later human comment" and leaves out "or in reply to it". (reasoned)
6. An existing issue the new line makes visible: `title_of` prints `-` as the title of a CRLF card (measured, E7). Old and new behave the same here.

**Checked**

- **Correctness vs done-when**:
  - Measured on a throwaway board with the real scripts. An ask through `post-comment.sh --ahead 1` gives one `unmarked` line from `arm-pass.sh` and `NO-QUOTE` from `lint-waiting-clears.sh` (exit 1). The same ask through `post-ask.sh --for anyone` gives no line.
  - Copies of that board after each change: a later human comment gives `comment` only, `waiting` set by hand gives nothing, and the card moved to Done with `move-card.sh` gives nothing.
  - Edge fixture (24 cards, then 2 more for ordering):
    - Asks by `shortcuts`, `healer` and `board` with kind agent are listed by both scripts, as specified.
    - No `by` (the owner) after the ask: answered.
    - A human reply `in-reply-to` the ask, stamped earlier than the ask: answered in both.
    - `waiting` pointing at another comment: silent in both, because the key alone counts.
    - Leading spaces or bold before `@`: silent in both. Blank first body lines: listed in both.
    - CRLF without a mark: listed.
    - A card in `.trash`: silent in both.
    - Done: the lint lists it and `arm-pass.sh` is silent.
    - Owner comment then ask: `comment` then `unmarked`.
    - A worked Active card: `unmarked` then `unstaked`, with no `arm`.
    - A Shaping card: `unmarked` in place of `arm`.
  - Card set: equal to the lint's apart from Done and the three shapes in Note 2 (measured).
  - `post-comment.sh` and `post-ask.sh` are byte-identical to the merge-base. `lint-waiting-clears.sh` differs only in its header: the code is identical with comments removed, and its stdout on my fixture is byte-identical old against new (`cmp`). Exit 1 in both.
- **Existing lines**:
  - Old and new `arm-pass.sh` give identical stdout and exit 0 on copies of three real boards (docs pipeline 26 cards, experimental pipeline 60, website pipeline 43), none of which has an unmarked ask outside Done. The docs board's one lint hit is in Done (measured).
  - App main pipeline copy, 1157 cards: all 25 old lines are unchanged and 3 `unmarked` lines are added (Question 1).
  - Edge fixture: every `comment` line is unchanged, and `arm` changes only where `unmarked` replaces it (E11, E12).
  - The `who`/owner expression is untouched by the diff. The new `isag` field only adds a column, and `first`, still the last field, is unused elsewhere (reasoned).
- **Project conduct**:
  - Board writes and skill changes are in separate commits.
  - Nothing about this repo's process is under `skills/`.
  - README size rows are updated, and the static gate's check-sizes passes.
  - Guide rows are telegraphic. Citations resolve (`cite_as` and `static` pass). "The guide's § Mentions" matches `writing.md`'s phrasing.
  - No "assume Y" shapes.
- **Both paths**: a ruling relayed in a record with no human comment is a second way an ask gets answered, and the rule does not cover it (Question 1). The spec chose this, so it is not an unflagged gap.
- **Fail-before**: FIXER RUN reported "got: empty". It is consistent with my m3 and m1 mutations, which make the new cases fail with the card's observable: `arm` still printed for the Shaping card, and the reply-answered card listed (measured).
- **Test adequacy**: the cases sit in the arm_pass block next to the `unstaked` fixture and use its helpers. 2 of my 4 mutations survive (Note 3).
- **Blast radius**: 8 files, the 6 the Scope named plus `README.md` sizes and `tests/smoke.sh`. No churn outside the scope.
- **Cost** (measured): on a generated 150-card board (600 comments, 50 unmarked asks), four runs each, interleaved on a loaded machine: old 8.3, 13.2, 23.1 and 25.8 s; new 9.2, 17.7, 11.3 and 23.1 s. The spread between runs (8 to 26 s) is far larger than any old-to-new gap, so I measured no regression. The output differs only by the 50 expected `unmarked` lines (200 lines old, 250 new). The script reads no extra file except `has_waiting` on a card with an open ask.
- **Gate** (worktree, concurrent, each exit 0, measured):
  - `smoke: 101 passed (sections: lint_ask, lint_leases, lint_waiting, watch, arm_pass, start_card)`
  - `smoke: 53 passed (sections: static, label_kinds, versions, headers, release_gate, cite_as, usage_guard, plugin)`
- **Population**: the real-board figures are given above with card counts. The fixer's timing (22.5 s against 23.6 s) arrived with its board size, and I re-measured it.
