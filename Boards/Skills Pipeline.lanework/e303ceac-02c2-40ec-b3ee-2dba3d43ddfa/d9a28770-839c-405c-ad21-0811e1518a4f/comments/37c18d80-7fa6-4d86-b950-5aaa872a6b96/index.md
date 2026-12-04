---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:37:06Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:37:21Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The new `ask` branch quotes the earlier side's key in every both-changed sub-case I could build, in merge, rebase and no-driver runs, and leaves every other key and kind as it was; 3 notes.

- **Stance**: adversarial (the fixer's Phase-1 UNCERTAINTY was not "none", and the change touches the merge of persisted board data)
- **Round**: 1
- **Card**: [The board merge drops one side's ask without a trace](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f)
- **Branch**: `card/merge-ask` at `536c8181`

**Blocking**: none.

**Notes**

1. `skills/merge/scripts/lanework-merge.py:595 @ 536c8181` "The ask: kept the later key; the earlier is below.": once `merge_bytes` prefixes the comment id, the line reads `Comment 3225a00f: The ask: kept the later key; …`, beside `Comment 3225a00f: kept the later edit (<stamp>); the earlier (<stamp>) is below.` The capital "The ask:" sits oddly after the prefix, and the ask line names no stamps, so when only the `ask` differs a reader can't tell whose edit the quoted key was. A wording fix, for example `the ask: kept the later key (<kept stamp>); the earlier (<lost stamp>) is below.`
2. The commit's validator copy (`Boards/Skills Pipeline.lanework/.schema/bin/lanework-validate.py` at `550aedc4`, which `tests/merge-case.sh` copies in) has no `ask-…` rules. So the row's "the board validates" can't fail on the `ask` shape: in my control, a malformed `ask` (`for: 42`, a bare `Yes` label, a label with a colon) passed it with 0 failures. The newer validator in the main checkout's uncommitted board files caught all 3 faults in that control, and it passes every merged board below. The code keeps one side's key byte-for-byte, so this is a gap in the instrument, not a defect here. It closes when the board's `.schema` upgrade is committed.
3. When the `modified` stamps are equal, `later()` gives the tie to ours, so the "earlier" key quoted is theirs, though the line still says "later". This matches the existing body and title lines. Noted only because `rules.md` row 29 says "later `modified` wins" without mentioning ties.

**Checked**

- **Correctness vs done-when**: OWN RUN, on a throwaway repo, of the card's repro shape with the earlier side holding a hostile option (triple backticks, escaped quotes, `---`, single quotes, plus option C) and the later side setting `for: [bob, carol]`. At `550aedc4`: `GIT FINISHED BY ITSELF`, 0 merge comments, the earlier key lost. At `536c8181`: git stops, the pass leaves one merge comment whose four-backtick `markdown` fence holds the earlier `ask` whole, and the comment keeps the later key. The rules.md row exists, and the new merge-case row passes in all three modes.
- **Project conduct**: separate commits for the code and the README counts, plain messages, no board writes on the branch, no machine paths in the diff. README counts: `wc -w` gives 379 and 2,168, total 2,547, which match the README.
- **Both paths**: merge, rebase and no-driver, each run through `merge-board.sh` twice, for three scenarios (later removal against an earlier edit, both edit, earlier removal against a later edit): 9 runs.
  - The two loss scenarios: git stops in every mode, there is exactly 1 merge comment after the second pass (idempotent), and the earlier key is quoted.
  - Earlier removal against a later edit: 0 merge comments, the later `ask` kept, git finishes by itself with the driver, and the no-driver pass agrees on content.
  - All 9 merged boards validate with 0 failures under the `ask`-aware validator.
- **Fail-before**: FIXER RUN checked, and OWN RUN agreed: the branch's `tests/merge-case.sh` checked out into the scratch worktree at `550aedc4` exits 1 in merge, rebase and nodriver with `ask: the earlier key is not in the merge comment`, the card's observable, not a setup error.
- **Test adequacy**: card AK and the `askcomment` helper sit beside the K1 and R1 rows. The assertions discriminate: the earlier-only `for: anyone` and option C must be in the merge comment, C must not be in place, and AK joins the one-merge-comment-per-card list.
- **Blast radius**: 4 files (the script, rules.md, merge-case.sh, README). This matches Phase 1, plus the README count fix the plan named. No unexplained churn.
- **Population**:
  - `tests/smoke.sh --only merge`: `smoke: 19 passed (sections: merge)`, exit 0, 0 `not ok`.
  - check-refs: 282 references, 0 missing. check-sizes: 61 rows, 0 wrong.
  - A direct `merge_doc` sweep (13 sub-cases, new against old): only the 7 cases where both sides changed the `ask` differently and the losing side still has one changed behaviour (both edit in either stamp order, a later removal in either ours/theirs role, both add from none, equal stamps, a hostile option text), and each now records exactly 1 ask loss. The other 6 (an earlier removal in either role, an identical edit, a one-sided change, a one-sided add, a body-only edit) return identical output. For the card, lane, board, relation and attachment kinds, a both-sides `ask` edit gives output identical to the merge-base.

**Hypotheses**, written before reading the fixer's records [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f/9c25fef1-4ba5-4226-8a8c-923c91cf2f9f) and [evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f/3150d890-2f6c-4c40-83ad-429605694027) and the diff. I had read the card body, the comments [shaping start](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f/495cb0f7-93ff-445a-8225-41d538f78eb8), [repro](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f/41b6b551-a743-4d8b-8473-1cdeb8f377bc) and [build start](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f/48a47f78-efd0-4d86-8a57-3624d30e52d5), `merge_doc` at `550aedc4`, and the guide's `ask` rules. 0 of 9 held.

1. A `lo and lt` gate, copied from `title`, would drop a later removal silently. Refuted: the branch keys on the losing side only, and both removal orders behave as the card says.
2. Identical or one-sided edits would log a spurious loss. Refuted: the `ro == rt` and `ro == rb` checks run before any key branch, and I measured it.
3. A hostile option text would break the merge comment or the validator. Refuted: `fence()` widens to four backticks, and the boards validate.
4. A second pass would post a second merge comment. Refuted: 1 merge comment after 2 passes, in all 6 loss runs.
5. Rebase would quote the wrong side. Refuted: the quoted side follows the stamps, not the ours/theirs roles.
6. The no-driver path would disagree with the driver. Refuted: same content, and only the order of the frontmatter keys differs. That order was already this way at the merge-base.
7. The branch would fire for kinds other than comments. Refuted: it is gated on `kind == 'comment'`, and the other kinds' output is identical.
8. Equal stamps would quote inconsistently. Refuted: ours wins and theirs is quoted (note 3).
9. The change would alter the title, rel or to branches. Refuted: they are separate `elif` arms, with identical output in the sweep.
