---
schema: 1
kind: comment
created:  {at: 2026-11-28T21:25:17Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-28T21:25:17Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**Built as specced: `arm-pass.sh` prints `unmarked` for an ask with no `waiting`, in place of `arm`. Both gate runs exit 0.**

Branch `unmarked-ask`, one commit on top of 79a4c968.

**Changed**
- `skills/watch/scripts/arm-pass.sh`: new line kind `unmarked` (7 fields, paths = the ask's path). Newest agent comment (kind agent, first line starts `@`; ordered by `created.at` then uuid), no owner comment later or in reply, no `^waiting:`; any lane but Done. `row()` gained a kind-is-agent field so a shortcut comment is neither an ask nor an answer, as in the lint. Header lists the kind.
- `arming.md`, `responding.md`, `sweep.md` (row "Ask, no mark"), `work/SKILL.md` line 30: as the Scope table says.
- `lint-waiting-clears.sh`: header comment only.
- `README.md`: Sizes rows for the four files and the work and watch totals.
- `tests/smoke.sh` (arm_pass section): a fixture of 11 cards. Six print `unmarked` (Ideas, Shaping, Active, newest of two asks, agent reply only, older human comment); marked, answered later, answered by reply, record-only and Done print none. Shaping prints no `arm`. One case: the lint and the arming pass name the same cards (the lint also lists the Done one).

**Fail-before** (cases run on the unchanged script): `arm-pass.sh unmarked lines:` then `want:` six lines, `got:` empty. Green after.

**Gate** (worktree, concurrent)
- arm_pass,watch,lint_waiting,lint_ask,lint_leases,start_card: `smoke: 101 passed (sections: lint_ask, lint_leases, lint_waiting, watch, arm_pass, start_card)`, exit 0
- static,headers,usage_guard,plugin,versions,cite_as,release_gate,label_kinds: `smoke: 53 passed (sections: static, label_kinds, versions, headers, release_gate, cite_as, usage_guard, plugin)`, exit 0
- `check-sizes: 59 rows, 0 wrong`

**Throwaway board** (Ideas, two cards): ask via `post-comment.sh --ahead 1` → one `unmarked` line with the ask's path, and `NO-QUOTE` from the lint; same ask via `post-ask.sh` → no line.

**Timing** (150 cards, 4 comments each, 50 asks, run while the gate ran): main script 22.5 s, new 23.6 s. The extra second is within noise. The arming pass reads no extra file.

**Done differently**
- A card that is unmarked and also has an unanswered owner comment prints `comment` then `unmarked`: `comment` still wins over `arm`, and `unmarked` is not hidden.
- Unmarked and `unstaked` on one card: both print, `unmarked` first, then `unstaked`; no `arm`. Tested on the Active fixture card. Nothing decided about `unstaked`.
- The guide cite is "the guide's § Mentions", as `writing.md` writes it: no `lanework/references/` file holds it.

**Not checked**: the full gate (`braces` skipped, the lead runs it); hand-checks of the human, marked and Done variants on a throwaway board (the smoke fixture covers them); `b9a35b00`'s lines (already on main here, no overlap in the diff).

**Changelog draft**: The watch now flags a question left on a card without its waiting mark, so it no longer goes unnoticed.
