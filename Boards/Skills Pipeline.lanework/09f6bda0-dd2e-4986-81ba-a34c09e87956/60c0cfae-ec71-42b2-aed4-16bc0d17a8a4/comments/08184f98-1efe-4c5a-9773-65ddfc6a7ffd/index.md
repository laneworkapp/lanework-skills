---
schema: 1
kind: comment
created:  {at: 2026-12-01T04:29:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-12-01T04:29:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
VERIFICATION: GREEN

BRANCH: guide-127 at 05c53997, one commit on main's tip. Not pushed.

GATE: `tests/smoke.sh --only static,founding,merge`: "smoke: 36 passed (sections: static, founding, merge)". `tests/check-sizes.sh`: "59 rows, 0 wrong" (after the fix below). `tests/check-refs.sh`: "270 references, 0 missing". The full smoke was not run, as briefed.

BLAST RADIUS (5 files, 8 insertions, 6 deletions):
- `skills/lanework/references/founding.md`: `background` dropped from the key list.
- `skills/lanework/references/writes.md` § Icons, colors: the existing entry extended with "it also draws the card's or lane's edge. Never write `background`."
- `CLAUDE.md`: stamp now `lanework-agent-guide v127`.
- `tests/fixtures/app-writes/README.md`: v127 re-copy note.
- `README.md`: Sizes rows founding.md 468 to 467, writes.md 2,531 to 2,542, lanework total 5,969 to 5,979. check-sizes flagged these.

FIXTURES: nothing replaced. Checked the 36 board commits since the v125 note (`cf77db7a`). The only app writes (`modified` with no `by`) are three owner comments (`c6da87dc`, `0ad4efc1`, `1e95a302`), each the same shape as `comment-posted.md`. No lane rewrite, card move or retitle in the range.

PREDICTION vs OUTCOME: `grep -rn background skills` shows 3 lines: the new clause, `watch/references/events.md` ("background notifications") and `lanework/scripts/lease.sh` ("background timer"). Held. The smoke note about a newer guide was not captured (the output was tailed). The worktree's board copy is the committed guide, v114, so the note would print there.

READ: every file under `skills/` (99) was searched for icon, color, stripe, band, edge, retired and `v12x`. Read in context: `lanework/references/founding.md`, `lanework/references/writes.md`, `lanework/templates/{pipeline-lanes,design-loop-lanes,datapoint-lanes,label-kinds,index,pipeline-index}.md`, `lanework/scripts/found-board.sh`, `work/references/writing.md`, the discovery and plan board, card and lane templates, `import/references/mapping.md` and `import/scripts/trello-to-lanework-csv.py` (its `color` is Trello's label colour, unrelated). No other contradiction. No guide version appears under `skills/`. This was a targeted read, not a line-by-line read of all 99 files; the reviewer's second read is the full one.

HEALER: `skills/lanework/scripts/heal-board.py` needs no change. `HEAL_VERSION = 9`, and line 2 of the main checkout's `.schema/bin/lanework-heal.py` reads `lanework-heal v9`. The card says the app never moves `background`, and it adds no heal rule.

DIFFERS FROM CARD: only the README Sizes rows, which the card allowed.

PENDING: none. The full smoke is the lead's.

CHANGELOG DRAFT: The skills now match guide v127: they no longer suggest writing a board's `background`, and they note that an icon colour also draws a card or lane edge.
