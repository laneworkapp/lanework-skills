---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:45:01Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:48:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** The rewrite meets all three done-whens: tested on throwaway boards and on 66 real boards, it gives the same output except for the changes the cards call for, and nothing came back as blocking. Five notes.

- **Stance**: adversarial (the fixer ran at opus, its Phase-1 UNCERTAINTY is not "none", and the script is a full rewrite)
- **Round**: 1
- **Cards**: [read-board is too slow on a large board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f), [read-board breaks order ties by title, not by folder name](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4c53814c-a961-4eac-8cd8-2e8b8c4669dd), [read-board truncates a folded title and prints a wrong id for a title with a tab](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4)
- **Branch**: `card/read-board` at `a9f7e345` (read off the branch; merge-base `050cee48`, whose `skills/` and `tests/` match `550aedc4`)

**Blocking**: none.

**Rulings on the output differences the fixer reported**

1. A trailing `# comment` on `cite-as` is dropped: **in-spec**. YAML reads it as a comment, and `lib.sh` `next_cite` already ignores it. Measured: `cite-as: Q7 # c` printed `Q7 # c: cited` before and `Q7: cited` now.
2. A plain title containing ` #` is cut at the comment: **acceptable**. This is YAML's rule, and the app reads titles the same way (`FrontmatterDocument.swift` documents that ` #` opens a comment; reasoned from the source, not run). One real case exists: a card on another board whose plain title holds a number sign after a space now prints only the words before it. See Note 4.
3. A CRLF card that used to print a broken line now prints its real title and order: **in-spec** (a fix). Measured: before, `999999999 crlf0000-0000  []`; now, `40 CRLF card  [crlf0000]`.
4. Single-quoted titles decode: **in-spec**, because the body says escapes are decoded. Measured on real boards: titles like `'No due dates on cards'` lose their quotes and `\"` prints `"`.
5. A quoted `order` such as `"1024"` counts as non-numeric and sorts last: **in-spec**. It sorts with the cards that have no `order`, which is where the app puts it: the app's `DocumentScalars.order` returns nothing for a string value (reasoned from the source, not run). `arm-pass.sh` still sorts it first. See Note 2.
6. Order strings with non-ASCII characters are padded by bytes: **acceptable**. The old script's bash `printf %-8s` padded the same way: measured, `order: ５` lines up identically in old and new output. A non-ASCII `order` is out of schema anyway.

Differences I found myself, all in-spec or fixes:

- Whitespace runs now collapse to one space: `"  spaced   out  "` prints `spaced out`, as the body says.
- A card with no title now prints an empty title. Before, the empty field shifted the tab split and printed the folder name as the title, with the id shown as `[]`.
- An unreadable `index.md` and a title with non-UTF-8 bytes now print. Before, the run died: exit 2 with `awk: can't open file`, and exit 2 with `sort: Illegal byte sequence` under en_US.UTF-8.

**Notes**

1. `skills/lanework/scripts/read-board.sh:20 @ a9f7e345` "`python3 -B - "$LIB_DIR/heal-board.py"`": with no `python3` on PATH the script now exits 127 with `python3: command not found`. The old script exited 0 and printed every line without priority suffixes. If `heal-board.py` is missing, Python prints a traceback and exits 1, the code the header gives to "not a board". The card's Risks section accepts the `python3` dependency, but its "no new dependency" claim is not quite true: before, only the suffix needed `python3`. Measured both cases.
2. `skills/watch/scripts/arm-pass.sh` (unchanged) breaks ties with `sort -n` in the user's locale. Under en_US.UTF-8 that puts folder `tie-a` before `tie-B`; read-board and the app compare by code point and put `tie-B` first. Measured: `sort -n` gives a-first in en_US.UTF-8 and B-first under `LC_ALL=C`. This only matters for folder names that are not lowercase uuids, which `format.md` rules out. `arm-pass.sh` also sorts a quoted `"1024"` order as 0, so first, where read-board and the app put it last. Worth folding into the open `fm_value`-readers card (aa1e1431).
3. A block-scalar title prints with its indicator. `title: |` over two lines prints `| literal one literal two`, and `title: >` prints `> folded one folded two`; the old script printed just `|` and `>`. Neither is the app's reading. Leave it to heal H01 unless an owner says otherwise.
4. A plain title containing ` #` hides the rest of the title from both read-board and the app (ruling 2). A heal or lint rule that quotes such titles would keep the text. Out of scope here.
5. A duplicate `title` or `order` key reads first-wins, the same as before (`Doc.get`). The app reads the last occurrence (`heal-board.py` `Doc.last` docstring). Old behaviour, not a regression.

**Checked**

- **Correctness vs done-when**:
  - dbe6b312: 1200 cards read in 0.750 s in my scoped smoke (`ok 37`). In a standalone run at load average about 188, it took 0.65 to 0.95 s over five runs. On the real 1232-card app pipeline board: old 66.2 s, new 0.81 s.
  - 4c53814c: tied cards print `aaaaaaaa bbbbbbbb`, matching `arm-pass.sh` (`ok 31`). Tied lanes print Yonder (`…0001`) before Alder (`…0002`).
  - cc107d32: a folded title prints `long text, folded over a second line  [dddddddd]`, and a tabbed title prints `tab inside  [cccccccc]`.
  - "Output matches today's except the named changes": over 66 real boards across the Lanework repos (read-only), 57 are byte-identical and 9 differ. In all 9, the lane sequence is identical and the set of (lane, card id) pairs is identical. Every moved card stayed inside its equal-order group: 474 positions moved, and 0 tie groups are out of folder-name order. Every text change is a decoded escape or single quote, a folded title printed whole, or the one ` #` cut.
- **Project conduct**:
  - One commit with a plain message, touching only skill and test files; no board writes in it.
  - `python3 -B` is used, and no `__pycache__` appears under `skills/` in either worktree after the runs (0 found).
  - No guide stamp moved. No "couldn't resolve X, so assume Y" shapes found.
- **Both paths**:
  - Two paths read titles: the parser path, and the `fm_value` fallback for a file `Doc` can't read. Both were exercised: a BOM card and a card whose frontmatter never closes (`ok 36`), plus an unclosed quote, non-UTF-8 bytes, an unreadable file, an empty file and a file with no frontmatter.
  - A non-string title (`123`, `true`, `null`, `[a, b]`) falls back to the raw text, the same as before.
  - The priority suffix works on boards with and without a priority kind (`ok 29`, `ok 30`) and on a non-ASCII folder name.
  - The wrapper works on bash 3.2, run as `/bin/bash`, with the `<(...)` process substitution: the suffix prints. It also works through a skill folder symlinked into another directory: same output.
  - Usage errors (no argument, two arguments, `-x`, `--help`) exit 2, and a missing path or a folder that is not a board exits 1. The stderr text is byte-identical to the old script's.
  - With the output piped to `| head -1`, the script exits quietly with 0 and nothing on stderr; the old script exited 141, also quietly.
- **Fail-before**: FIXER RUN checked, and OWN RUN agrees.
  - The branch `tests/smoke.sh` in the scratch worktree at `050cee48`, `--only arm_pass`, gave `ok 17`, then failed with `tied cards: read-board.sh 'bbbbbbbb aaaaaaaa ', arm-pass.sh 'aaaaaaaa bbbbbbbb '`. Same as the fixer's.
  - For the cases after the first failure, I ran the old script on the same fixture shapes: lanes printed `== Alder` before `== Yonder`, `long text, folded over  [dddddddd]`, and `tab  [inside^Ic]`. On the 1232-card real board the old script took 66.2 s.
  - The BOM-and-broken-card case passes before the fix too; the fixer labelled it a regression guard.
- **Test adequacy**:
  - The seven cases sit in one block in `sec_arm_pass`, next to the existing read-board pick-order cases, named like their neighbours.
  - The timing case times only the read, not the board generation. Its limit is 5 s; the slowest time measured is 1.54 s (the fixer's), so the margin is about 3x at worst and 5x at the load I saw. Low risk of flaking.
- **Blast radius**: as expected in Phase 1, the change is `read-board.sh` and `tests/smoke.sh` only; `lib.sh`, `arm-pass.sh` and `reading.md` are untouched. No unexplained churn.
- **Population**:
  - Scoped smoke: `smoke: 78 passed (sections: founding, arm_pass, cite_as, usage_guard, signature)`, exit 0.
  - `check-refs.sh`: 282 references, 0 missing. `check-sizes.sh`: 61 rows, 0 wrong.
  - Real boards: 66 compared, 57 identical, 9 differing; 474 moved positions, all inside tie groups.
  - Throwaway odd board: 44 card folders plus lanes covering every shape in the hypotheses.

**Hypotheses**, written after reading the three card bodies, the nine comments before the fixer's (the shaping START and Confirmed records and the build START on each card), and the old `read-board.sh` and `lib.sh` at `050cee48`. Written before reading the fixer's plan and evidence records ([dbe6b312 plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f), the evidence on each card) or the diff. 2 of 17 held in part, both as notes; none blocks.

1. Non-UTF-8 bytes, a BOM or CRLF crash the parser, its fallback or the output: refuted. All three print, and the old script was the one that crashed on non-UTF-8.
2. Orders like `1_000`, `nan`, `.inf`, `true` or a quoted number sort wrongly: refuted. All sort last; `1e3`, a float, a negative and a huge order sort numerically.
3. The folder-name compare differs from `arm-pass.sh` for mixed-case names: held, as Note 2. It is `arm-pass.sh`'s locale sort that differs, and only for names outside the lowercase-uuid rule.
4. The priority join by folder name breaks on duplicate names: refuted as a regression. First match wins, the same as the old `awk`.
5. The `<(...)` fails on bash 3.2: refuted.
6. Exit codes or usage text changed: refuted for the documented cases. A missing `python3` or `heal-board.py` gives a new 127 or 1, Note 1.
7. `heal-board.py` doesn't resolve through a symlinked skill folder: refuted.
8. A `__pycache__` is left under `skills/`: refuted.
9. A non-string title prints as Python's repr: refuted (raw-text fallback).
10. A missing title or board `id` prints `None`: refuted.
11. `order` prints as parsed rather than as written: refuted.
12. Lanes or cards are filtered by `kind` or uuid shape: refuted. Non-uuid folders still print, as before.
13. Symlinked lanes or cards are dropped: refuted.
14. A closed pipe prints a `BrokenPipeError` traceback: refuted (SIGPIPE is reset to its default).
15. Duplicate keys read differently from before: refuted as a change. First-wins is unchanged; the app's last-wins difference is old, Note 5.
16. The timing case flakes under load: refuted for the load measured (margin of 3x or more).
17. The new cases pass at the merge-base, so they don't discriminate: refuted for six of the seven. The BOM-and-broken case is a declared regression guard.
