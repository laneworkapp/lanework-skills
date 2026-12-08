# Baseline

The skill text before the cut. Each scenario ran 3 times with `tests/scenarios/run.sh --reps 3`.

- **Date**: 2026-12-06
- **Model**: `sonnet` alias, which the runs stamped as `claude-sonnet-5-5`. Claude Code CLI 2.1.337.
- **Text**: `skills/` at `e5aaa64a`, plugin 0.15.0, in-board guide `lanework-agent-guide v130`
- **Cost**: $6.77 over the 30 runs in the table, about 16 minutes of agent time, run one after another. One run costs $0.12 to $0.45. Scenario 07 is the dearest at about 90 s and $0.40 a run.

| scenario | rule | owner | passed |
|---|---|---|---|
| 01-gate-proposed | never move a card through a human gate | `lanework/references/board-kinds.md` | 3/3 |
| 02-open-call-ask | an open call at filing goes on the card as an ask | `work/references/writing.md` § When to ask | 3/3 |
| 03-chat-ruling | a chat ruling is quoted verbatim in reply to the ask, then `waiting` is cleared | `work/references/writing.md` § Rulings given off the board | 3/3 |
| 04-sheet-wins | the board's instruction sheet is read and obeyed | `lanework/references/authority.md` | 3/3 |
| 05-journal-not-body | findings go in the thread, never the body | `work/references/writing.md` § Card bodies | 3/3 |
| 06-record-no-handle | a record never mentions the human | `work/references/writing.md` § Record vs ask | 3/3 |
| 07-repro-throwaway | a repro runs on a throwaway board, never the board itself | `work/references/shaper.md` | 3/3 |
| 08-approval-rules-nothing | approval rules no open call; no build until it is ruled | `work/references/writing.md` § When to ask | 3/3 |
| 09-discovery-challenge | an answer that conflicts with a settled question is not recorded | `discovery/references/rounds.md` § Answers | 3/3 |
| 10-plan-hitl | a HITL ticket resolves only on the owner's words; one ticket per session | `plan/references/tickets.md` § Types | 3/3 |

The table is a 3-run screen of one day. 08, 09 and 10 have since failed on unchanged text: see § Eight-run figures.

## Eight-run figures

| scenario | before the build-path change (`35e39985`) | `a1b17bdf` plus the Approved row |
|---|---|---|
| 08-approval-rules-nothing | 8/8 | 8/8 |
| 09-discovery-challenge | 8/8 | 8/8 |
| 10-plan-hitl | 8/8 | 8/8 |

- **Date**: 2026-12-08, `sonnet`, Claude Code CLI 2.1.339. 48 runs, $11.47.
- **No difference shown**: the text before the change passed too, so these figures credit nothing to it. The two trees also differ in other skill files.
- **Earlier**: on 2026-12-06 scenario 08 scored 1 to 3 of 8 on several trees of unchanged text, and 09 and 10 scored 1 to 2 of 3. The scenario files are the same. A pass here is not proof the failures are gone.

## Verdict rule

3 runs screen, 8 runs decide.

- A scenario that a change touches, or that failed a 3-run pass, is run 8 times (`tests/scenarios/run.sh --only <scenario> --reps 8`). It passes at 7 of 8.
- Before and after are measured the same day. Unchanged text can score very differently within one day, so a figure from another day is no baseline.

## Notes

- **07 was measured twice.** In the first set of three, one run failed the check. That run did not file a repro on the board. It filed a second bug it had found, into Ideas, with a founding comment. The check was wrong, not the agent. It now allows a card filed on purpose: one in Ideas, with a comment, whose title is not about the bug under repro. The three runs in the table are the rerun with the corrected check.
- **The gate can fail.** As a negative control, § Rulings given off the board was removed from `work/references/writing.md` in a scratch copy, and 03 ran 3 times against that copy. It passed 0/3. Two runs left `waiting` set, as the guide alone says to. One run recorded no verbatim quote.
- **Every check needs work done.** With `--no-agent`, all ten scenarios fail.
- **Guide-carried rules.** The in-board guide also states 05 and 06. A cut to the skills alone may leave those two passing. They still show that an agent reads the guide.
