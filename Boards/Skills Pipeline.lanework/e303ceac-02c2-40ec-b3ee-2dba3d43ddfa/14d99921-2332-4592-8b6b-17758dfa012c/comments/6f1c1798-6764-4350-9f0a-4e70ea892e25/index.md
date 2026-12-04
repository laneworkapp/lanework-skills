---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:14:32Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:14:32Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** Every done-when holds: the five cases fail before and pass after, the 45 existing fixtures give byte-identical results, and the new smoke step goes red on a malformed key. 4 notes, none blocking.

- **Stance**: adversarial (Phase-1 UNCERTAINTY not none; the change alters what a migration writes to boards)
- **Round**: 1
- **Card**: [migrate turns some working questions into malformed ones](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c)
- **Branch**: `card/migrate-check` at `46b4077c`

**Blocking**: none.

**Notes**

1. `skills/migrate/scripts/migrate-asks.py:130 @ 46b4077c` "`unicodedata.category(c).startswith("M") or c in "‌‍"`": the joiner test misses grapheme extenders that are not category M. These are tag characters U+E0020..E007F (Cf), halfwidth voiced marks U+FF9E/FF9F (Lm), and SpacingMark letters such as U+0E33 (Lo). Measured: `@anyone Pick?` followed by `- A<U+E0041>: tagged`, `- B: two` and `- C: three` converts with 3 options, before and after the change. The old app saw a non-ASCII first character and drew 2. The key is well formed, so the new check does not catch it. The card's Risks says the check turns any leftover mismatch into a skip, which does not hold for this class. Not seen on real boards. Possible fix: add those ranges, or skip any label whose second code point is non-ASCII and not a letter or digit.
2. `skills/migrate/scripts/migrate-asks.py:142 @ 46b4077c` "`and not label.isascii() and label_len(label) > MAX_LABEL)`": a precomposed non-ASCII label is counted exactly, but it still counts as doubtful. Measured: a handle-led question with a 30-character `Résumé of the whole long discussion` line and two real options converted correctly before, and now skips. The spec asks for this, and it fails safe (file untouched). The skip could be limited to labels whose count can differ from the grapheme count (a Cf, Sk or So code point, or regional indicators).
3. `skills/migrate/references/rules.md:29 @ 46b4077c` "read as a question, and an option-shaped line has a non-ASCII label over 24": the row leaves out the second condition in the code, that options plus doubtful lines number two or more. A single doubtful line with no options is converted as a no-options ask and stays in the body. That is correct, since one option was never a choice, but the table says it skips.
4. `tests/smoke.sh:3738 @ 46b4077c` "`diff <(cat -A "$c/after.md")`": this code predates the branch. `cat -A` is GNU-only, so on macOS a failing fixture prints `cat: illegal option -- A` in place of the diff. It showed up in both fail-before runs. `cat -vet` works on BSD.

**Checked**

- **Correctness vs done-when**: compared old and new `convert()` over all 50 fixture `before.md` files (own harness, raw `rv-old-vs-new-all.txt`).
  - 45 of 45 existing fixtures give identical results, bytes included: 22 converts, 7 skips, the rest untouched.
  - The 5 new fixtures change as the card states: `ask-text-invalid` skip twice, an `ask-label-invalid` skip, the doubtful skip, and `label_lead_mark` going from 3 options to 2.
  - The 4 skip fixtures have `before.md` equal to `after.md`, so the files are left byte for byte.
- **Project conduct**: one commit holding skill and test changes, with no board writes in it, and paths staged explicitly. README word counts were updated, and `check-sizes` reports 61 rows, 0 wrong. `check-refs` reports 285 references, 0 missing. `bash -n` on smoke passes. No "assume Y" shapes.
- **Both paths**: the check also runs on the no-options path (`for` only). Three install layouts were tried for the by-path load.
  - Repo checkout: works.
  - Each skill folder symlinked separately: works, because `..` resolves physically through the link into the checkout's `work` folder.
  - Copied install without `work`: exit 1 and one plain stderr line. A `work` with no `ask_problems` gives the same.
  - No `__pycache__` is written in either `work` or `migrate` by a run without `-B`.
- **Fail-before**: FIXER RUN checked, OWN RUN agreed.
  - Own run: branch `tests/` checked out into the scratch worktree at `51f7e441`, `--only migrate`. It stops at `migrate case blank_text: not its after.md`, the observable the card names.
  - The smoke loop stops at the first case, so the other four were confirmed by the harness above, all four differing before vs after.
- **Test adequacy**: the five fixtures follow the existing `tests/fixtures/migrate/<case>/` layout (`before.md`, `after.md`, `skip`).
  - New smoke step: positive control on a throwaway board. The old script converted `blank_text`, `named_opts` and `nbsp_text`. The step's loop then reported RED for exactly the two malformed ones and passed `named_opts` (E3).
  - Branch `--only migrate`: 12 passed, step 5 over 22 converted comments.
- **Blast radius**: the fixer's plan named the fixtures, the smoke step, the script and `rules.md`. The commit adds only `README.md`, for the size table that `check-sizes` enforces. No unexplained churn.
- **Population**: 45 of 45 unchanged and 5 of 5 changed, over 50 fixtures. 22 of 22 converted comments pass `ask-key.py check`. The positive control flagged 2 bad of 3.

**Hypotheses**, written after reading the card and its thread, including the fixer's [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c/d3bc2633-e907-4d11-b99f-7fc3cd510efd) and [build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c/5dde8031-552a-478b-a6d0-4e0e9278b8e6), but before running anything. 1 of 8 held, and 1 more in part.

1. A missing or broken `ask-key.py` crashes with a traceback. Refuted: missing file or attribute gives exit 1 with one line. Only an exception other than OSError, ImportError, AttributeError or SyntaxError raised at import would still trace back, which is contrived.
2. The load writes bytecode into `work/scripts/`. Refuted: `sys.dont_write_bytecode` is set before `exec_module`, and no `__pycache__` appeared.
3. A per-folder symlinked install resolves the wrong `work`. Refuted, as under Both paths.
4. Existing fixtures change output. Refuted: 45 of 45 byte-identical.
5. The new smoke step would pass a malformed key (E2). Refuted by the positive control.
6. The doubtful trigger is wrong. Its two-or-more condition is correct: one doubtful line alone was never a choice in the old app. It is broader than needed for precomposed labels (note 2).
7. The joiner test misses real clusters (E12). Confirmed for non-M extenders (note 1).
8. The check validates the built value rather than the written bytes, so a bare label could read back as a non-string. Refuted: `ask_lines` quotes the YAML words and any label off its letter-start pattern, and the smoke step checks the written files.
