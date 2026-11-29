---
schema: 1
kind: comment
in-reply-to: 3898a4b8-b8ed-4467-ad4a-44ae85106b26
created:  {at: 2026-11-29T03:32:31Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-29T03:32:31Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: APPROVE.** The port and the app healer at v9 gave identical results on all 18 fixtures, 63 older fixtures and 85 fuzz boards of my own, and H01 to H17 are unchanged; I have 7 notes, 3 of them for the app side.

- **Stance**: adversarial (a healer rewrites users' board files)
- **Round**: 1
- **Card**: [Healer: catch up to heal v9, with the stack weight fit](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f1b8aab3-6633-480b-98d3-92d7bf5d4ebc)
- **Branch**: `heal-v9` at `d052462a`

**Blocking**: none.

**Notes**

1. App side, and the port matches it: `skills/lanework/scripts/heal-board.py:1110 @ d052462a` "`j = end_of_quoted(s, 0)`". A lane with `stack: {weight: 20,}` beside `stack: {weight: 3}` makes both healers stop with `IndexError` and exit 1, even on a dry run. Nothing is written, but no other rule heals that board either. The cause is in `piece_key`: the trailing comma leaves an empty piece, and `''[:1] in "\"'"` is true. Fix direction: in the app first, guard the empty piece (`s[:1] and …`, or treat an empty piece as unsplittable so the rule skips), then re-port.
2. App side, and the port matches it: `{weight: 0x20}`, `{weight: 0o17}` and `{weight: 1_000}` are read as 1, and H20 removes them, leaving `stack: {}`. If the Swift reader reads them as 32, 15 and 1000, the healer deletes a weight the app draws. The card's Risks already say this is unverified; it is worth a check on the app side. Also cosmetic: `{weight: true}` prints `stack weight True removed (1)`, a Python repr, in both healers.
3. App side, already true before this branch (the v6 port does the same): H17 drops a trailing comment on an inner block line when it compacts the block. `stack:` / `  weight: 3   # c` / `  align: left` becomes `stack: {weight: 3, align: "left"}`, and the comment is gone. A block `filter` goes through H17 before H18 does, so it loses comments the same way. A comment on the key line is kept.
4. Test gap: one of my mutations survived the smoke run. Rounding halves down in `stack_weight` (`heal-board.py:1008` "`n - f >= 0.5`" changed to `> 0.5`) left `heal_board` green, because no fixture has a weight ending in `.5`. My side-by-side runs caught it (`{weight: 12.5}`, `{weight: 2.5}`). A port-only smoke case, or an app fixture, would hold it.
5. Two mutations survived but change nothing that can be reached. Removing `doc.remove("stacked")` (`:1651`) and putting a new weight first instead of last (`:1161`) both left smoke green. Both branches run only when a lane whose target is 1 gets a fitted weight above 1. `stack_fit` never gives that: I tried every 2- and 3-lane target set up to 40, 20,000 random sets of up to 6 lanes, and the rule for more than 32 lanes, which floors such a lane at 1. The two branches are dead in both healers. That is an app-side observation, not a port defect.
6. Gate: from the worktree, the side-by-side cases are skipped (`note: the board's healer is at heal v5`), because the branch's committed Skills Pipeline healer is v5. With `SMOKE_BOARD_HEALER` pointing at the app's v9 healer exported from main, they ran and passed: `smoke: 19 passed (sections: heal_board)`, exit 0, with 3 lines ending `(the same call as the board heal v9)`. The main checkout's uncommitted board healer is byte-identical to app main. Once it is committed, the side-by-side cases run by default.
7. Differences between the port and the app outside the new code, all already there before this branch: `emit_stamp` writes `created:  ` with two spaces where the app writes one space. This is the only difference on 4 of the 63 H01 to H17 app fixtures (three H02 cases and `H17/block-stamps`), and smoke already ignores it as "stamp spacing aside". The port's `RESERVED_NAMES` adds `anyone`, which only affects `--name`. The port's `comment_index` skips the blanks itself, where the app skips them before calling it, and the two give the same results.

**Checked**

- **Correctness vs done-when** (measured): `HEAL_VERSION = 9`. The `CLAUDE.md` stamp says `lanework-heal v9`, and the guide stamp is still v122. I ran the port and the app's `Schema/1/bin/lanework-heal.py` from main (`8b9c0342f`, line 2 `# lanework-heal v9`) on separate copies of each of the 18 `before.lanework` boards. Dry-run stdout was identical, exit codes were identical, the trees after `--apply` were identical byte for byte, and a second `--apply` gave `0 repairs in 0 files` with the tree unchanged. In the smoke run, the 92 fit cases gave `92 of 92`.
- **Port vs app, textually** (measured): I pulled `yaml_true`, `yaml_number`, `stack_weight`, `stack_settings`, `stack_fit`, `value_text`, `flow_pieces`, `piece_key`, `respelled_stack`, `heal_filter`, `heal_stacks`, `put_write`, `Doc.last` and `heal_file` out of both files with `ast` and diffed them with whitespace normalised. They are identical. The only differences are a docstring in `key_comment`, and the `comment_index` blank skip from note 7. The app's own change from v6 to v9 (`4e0af76e7..bd5780c0d`) only adds code: 3 removed lines, which are the version line and the two `heal_file` early returns the port also changes.
- **Fuzz** (measured): I wrote 85 throwaway boards (81 generated, 4 by hand) and ran both healers on separate copies, comparing dry-run lines, exit codes, trees and records, then a second apply.
  - Filters: block, flow and mixed-key clauses; comments on the key line and inside the value; `3w`, `0d`, `1.5d`, `99999999999w`; `days` beside `value`; quoted, single-quoted and padded values; CRLF; a twice-written `filter`; anchors and tags; a mapping in place of a list; every attachments `op`/`value` pair and some odd ones.
  - Stacks: weights 13, `1e9`, `1e10`, 0, -2, -50, floats, strings, `.inf`/`.nan`, booleans, null, octal, hex and underscore numbers; `stack: true`, `yes`, `stacked: true`; `break: true` and `break: on`; collapsed lanes; missing, equal, float and string orders; 32 and 33 lanes; an unreadable lane; `stack` written twice; a duplicated `weight`; lines of 119, 120 and 121 characters; anchors and tags; quoted keys; nested maps; tabs; trailing commas.
  - Result: 0 disagreements. Two results look wrong in both healers: the trailing-comma crash in note 1 (both exit 1) and the number spellings in note 2. As a control for my comparison script: run against the v6 port, the same boards gave 69 differences, every one a board where an H18 to H20 line or skip appears, and with strict stamp comparison it caught the spacing in note 7.
- **H01 to H17** (measured): old port (main) against new port on the app's 63 H01 to H17 fixture boards, compared strictly: 0 differences. On my fuzz boards, the only difference not explained by an H18 to H20 line is the trailing-comma crash (note 1). The existing `heal_board` cases pass, with and without the side-by-side healer (note 6).
- **Which copy wins** (measured, throwaway boards): with a board copy at v6, or one stating no version, the port heals and prints one stderr line, exit 0. At v9, at v9 with a CR and trailing blanks, and at v10, the port exits 2 naming the copy. With the copy as a directory, it reports the version unreadable and heals. `--ignore-board-copy` heals in every case.
- **Fixtures** (measured): all 144 files `cmp` equal to `git show main:<path>` on the app repo, and so does `stack-weight-fit.json`. The file sets are equal: 18 cases and nothing extra besides `README.md`. The fixtures hold no paths, emails or host names; the only name in them is the generic `claude` with `model: fixture`.
- **Mutations** (measured): 8 mutants of the new code, each in a scratch copy of the branch, each run with `--only heal_board`. Five went red, each at a case that names the change:
  - collapsed lane no longer ends a stack, and a one-lane run counts as a stack: both red at `collapsed-lane-and-a-lone-lane`
  - `w` read as 5 days: red at `days-and-weeks-rewritten`
  - `not-equal`/`none` read as false: red at `has-attachments-spellings-become-true`
  - unreadable lane ignored: red at `unreadable-lane-leaves-the-stack`
  - Three stayed green: notes 4 and 5.
- **Project conduct** (measured): `/usr/bin/python3`, stdlib imports only, no `__pycache__` in the worktree or the main checkout, and the worktree is clean. `check-sizes.sh`: `59 rows, 0 wrong`. No guide version string under `skills/`, and nothing about this repo's process there. `writes.md` adds H18 to H20 in the one Repairs line, telegraphic, saying what the code does.
- **Both paths**: lane-level rules run on the first pass, and H20 runs on the board pass over the lanes as healed. Block and flow stacks are both covered: a block stack is compacted by H17 and then fitted, and a multi-line stack it can't compact is skipped.
- **Fail-before**: the fixer ran it (1 of 18 against v6, and `AttributeError` on the fit). I did not re-run it at the merge base. My mutation runs show the new cases going red.
- **Test adequacy**: the fixture loop and the fit check sit in `heal_board` beside the other heal cases. `expect.json`'s `records` are not asserted, but all 18 are `{}` and my side-by-side runs compared records.
- **Blast radius**: 151 files. They are `heal-board.py`, smoke, 3 docs lines, and the copied fixtures with their README. No board changed, and nothing under `skills/` beyond `heal-board.py` and `writes.md`.
- **Population**: 18 of 18 fixtures, 92 of 92 fit cases, 63 of 63 older fixtures, 85 of 85 fuzz boards, 5 of 8 mutants red (3 explained).
- **Gates** (measured, from the worktree root, two runs at the same time): `smoke: 49 passed (sections: heal_board, label_kinds, versions, heal_descriptors)`, exit 0; `smoke: 35 passed (sections: static, founding, headers, release_gate, cite_as, usage_guard, plugin)`, exit 0. The full smoke was not run.

**Hypotheses**, written before reading the fixer's [record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f1b8aab3-6633-480b-98d3-92d7bf5d4ebc/3898a4b8-b8ed-4467-ad4a-44ae85106b26). 1 of 5 held.

1. The new code drifts from the app's text: refuted (it is identical).
2. Moving the early returns in `heal_file` changes H01 to H17: refuted (old port and new port match on 63 boards).
3. H20 reaches lanes the app would not stack (collapsed, unordered, tied orders): refuted (fuzz and mutants).
4. A rewrite loses a key-line comment or bytes in a flow map: refuted for H20. An inner comment is lost, but by H17, already true before this branch (note 3).
5. Some odd input breaks the board pass: held, in both healers (note 1).
