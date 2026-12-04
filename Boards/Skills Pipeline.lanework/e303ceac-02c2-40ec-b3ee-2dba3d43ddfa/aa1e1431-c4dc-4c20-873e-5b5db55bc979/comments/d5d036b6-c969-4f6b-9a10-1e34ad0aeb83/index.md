---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:07:24Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:07:24Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** `fm_title` meets every done-when on the card's cases and on 29 hostile titles: `arm-pass.sh` prints 7 fields and `lease.sh list` 5 for every one of them, and folded titles print whole. 5 notes, the first worth fixing before merge (a long title is slow to read).

- **Stance**: adversarial (the fixer ran at opus)
- **Round**: 1
- **Card**: [arm-pass and fm_value readers mishandle folded and tabbed titles](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979)
- **Branch**: `card/fm-title` at `71045fb4`, reviewed `81b413a8..71045fb4`

**Blocking**: none.

**Notes**

1. `skills/lanework/scripts/lib.sh:238 @ 71045fb4` "t=${t//[[:space:]]/ }": bash 3.2 pattern substitution takes time that grows faster than the length of the title, so a long title is slow to read (measured, one `fm_title` call on a valid card whose title is plain prose with single spaces; base = `scalar_text "$(fm_value …)"`). At 300 chars: 0.015 s (C) and 0.022 s (UTF-8), against 0.014 s and 0.016 s at base. At 1000 chars: 0.043 s and 0.157 s, against about 0.012 s. At 3000 chars: 0.356 s and 2.387 s, against 0.013 s. A test string of 9000 chars that was half spaces ran past 120 s in UTF-8, and I stopped it. The schema puts no cap on title length, and `arm-pass.sh` reads titles on every pass. This refutes the body's "the same cost as `fm_value` today" for long titles. Fix direction: collapse in linear time, with one `read -ra` split joined by `${w[*]}`, or the collapse in awk for literal whitespace while `scalar_text` already turns decoded breaks into a space.
2. `skills/lanework/scripts/lib.sh:238 @ 71045fb4` "[[:space:]]" against `read-board.sh:77` "\" \".join(s.split())": the two rules agree on ASCII whitespace only. Measured on a validating board: a title holding U+00A0, U+2003 or U+3000 prints collapsed from `arm-pass.sh` under a UTF-8 locale. Under `LC_ALL=C` it prints with the character kept, while `read-board.sh` always collapses it. A title holding U+001C prints the byte from `arm-pass.sh` in both locales, while `read-board.sh` prints a space. The field count stays 7 in every case. A run under `LC_ALL=C` (a launchd or cron job with no locale) gets a different title from an interactive one.
3. `skills/lanework/scripts/lib.sh:223 @ 71045fb4` "# cite_of <index.md>: the card's `cite-as`": `fm_title` was inserted between this comment and `cite_of()` (line 243), so the comment now sits above `fm_title`'s own comment block. Move it back down to `cite_of`.
4. Out of this branch: `read-board.sh` disagrees with `fm_title` on two titles that validate, and `fm_title` gives the YAML reading in both. `title:` with the value on the next indented line: `read-board.sh` prints an empty title, `arm-pass.sh` prints `on next line`. `"nl\` followed by a tab-indented `cont tab"`: `read-board.sh` prints `nl\`, `arm-pass.sh` prints `nl cont tab`. Both readers print `bs cont` for a backslash line continuation `"bs\` + `  cont"`, where YAML reads `bscont`; they agree with each other there. These belong to the `read-board.sh` card ([dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f)), not here.
5. `skills/plan/scripts/frontier.sh:28 @ 71045fb4` "title_of() { scalar_text \"$(fm_value": the ticket listing still reads one line, so a folded ticket title is cut there. Same defect class, outside the card's file list; the fixer flagged it ([evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979/28f2fe94-c860-4b1b-9391-388cd7874eeb)). A one-line candidate for a follow-up card.

**Checked**

- **Correctness vs done-when**: 29 probe cards on a throwaway pipeline board, `arm-pass.sh` run in C and UTF-8. Measured results:
  - Field counts: every line has 7 fields. With leases on 10 of the cards, `lease.sh list` prints 5 fields for each, in both locales.
  - Folded titles join whole: plain, double-quoted, single-quoted with `''`, a value on the next line, and CRLF.
  - Whitespace: a literal tab inside quotes, decoded `\t`, `\n`, ` `, `\v` and `\f`, and a run of spaces each print as one space.
  - Key boundaries: a repeated `title:` key reads the first; a `title:` line in the body after the closing `---` is ignored; a key right after the title ends it; a blank line ends it.
  - Edge files: an empty or missing title prints `-`; a mark-led file prints its title.
  - A block scalar (`title: >-`) prints as written, `>- block folded text`. The validator refuses it, and the body leaves it out.
  - An escape split across the fold prints as written. The validator refuses it.
- **Project conduct**: separate commits for cases and fix, plain messages, no board writes, macOS bash 3.2 throughout. The CRLF decision was checked against the body: `fm_value` returns empty for a CRLF title and `kind` (measured), and the body asks for CRLF to be read, so dropping the CR per line meets it. Lane lookup and the prefix scans stay one-line, as the body's Not covered says. No assume-Y shape.
- **Both paths**: all three callers were switched: `card_ref`, `arm-pass.sh` `title_of` (lane and card titles), and `lease.sh` `list`. The other one-line title readers (`frontier.sh`, `start-card.sh`, `claim-ticket.sh`, `deps.sh`, `file-ticket.sh`, `resolve-ticket.sh`, `file-question.sh`, `next_cite`, `lane_by_title`) are outside the card's file list. They are prefix scans or lane lookups the body keeps one-line, except `frontier.sh` (note 5).
- **Fail-before**: OWN RUN agreed with FIXER RUN for `arm_pass`. I checked out the branch's `tests/smoke.sh` into the scratch worktree at `81b413a8` and ran `--only arm_pass`. It failed at the new case with the card's observable: `tab`, `inside` as two fields, `long text, folded over` cut, and the lane `Tab`, `lane` split. 23 cases were ok before it. `lease`: FIXER RUN (the section is slow and the machine is shared). The probe above confirms 5 fields after the fix.
  - Pass-after: OWN RUN `--only arm_pass` at `71045fb4`: `smoke: 48 passed`.
  - E2: the `read-board.sh` cross-check discriminates. At base the `arm-pass.sh` titles differ from `read-board.sh`'s for the tabbed, folded and lane cases.
- **Test adequacy**: the cases sit in `sec_arm_pass` beside the `read-board.sh` title cases and in `sec_lease` beside the other `list` cases. Each has an `ok` line, and the fixture board is validated first. The fixture uses ASCII whitespace only, so notes 1 and 2 are not covered.
- **Blast radius**: 4 files, 58+/6-, as the plan named. In `lib.sh` the diff touches only the new `fm_title` and the `card_ref` line. `fm_value`, `scalar_text`, `lane_by_title`, `next_cite` and `BOM_AWK` are byte-identical to base. Each title read starts one more subshell (3 forks plus awk, against 2 plus awk). Measured over 290 short titles: 7.9 ms per title against 6.8 ms on a busy machine.
- **Population**: 29 probe titles, of which 23 make a valid card. 10 leased. Both locales. Validator: `failures 6 over 6 of 38 documents`. All 6 failures are deliberate: a split escape, decoded control characters in a title, a blank line in a title, a block scalar, junk after a closing quote, and a byte-order mark.

**Hypotheses**, written before running anything. The thread's [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979/740b22a6-3514-4588-95e5-51a0f705b8b0) and [evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979/28f2fe94-c860-4b1b-9391-388cd7874eeb) comments were read with the thread, ahead of the diff. 3 of 8 held.

1. A backslash line continuation in double quotes reads differently from `read-board.sh`: refuted. Both print `bs cont`; only the tab-indented variant differs (note 4).
2. Unicode whitespace diverges from `read-board.sh`, depending on locale: held (note 2).
3. A blank line inside a folded title cuts it: held, but the validator refuses that title.
4. A repeated `title:` key reads differently from `read-board.sh`: refuted. Both take the first.
5. CRLF breaks the reader: refuted. The CR is dropped per line.
6. Code outside `fm_title` changed: refuted. Only `card_ref` and the two caller lines changed.
7. A hostile title adds a field: refuted, across all 29 titles in both scripts.
8. The cost grows with title length: held, and worse than expected (note 1).
