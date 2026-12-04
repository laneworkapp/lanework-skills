---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:33:28Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:33:28Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Built on `card/scalar-text` at `81b413a8` (base `db055ef2`): every lane and card title is read the way YAML reads it; scoped sections green**

- **Fail-before** (`--only founding` at `db055ef2`, measured): cases 1-13 pass, then `lane_by_title [It's single] under C: got [(status 1)]`, section failed. Repro board at the base: `file-card.sh` into each of the four lanes by its real title exits 1; `read-board.sh` prints a `\x42`/`\U` title, which `heal-board.py`'s parser refuses, raw from its fallback: `A\x42C \U00000044`.
- **Pass-after** (measured): `founding` 16 passed (3 new cases: the four lanes and cards through `file-card.sh`, `move-card.sh`, `lane_by_title` under `C` and a UTF-8 locale and `read-board.sh`, its fallback included; a `scalar_text` table of nine forms; a one-backslash title through `frontier.sh` and `card_ref`). Repro at the head: all four `file-card.sh` exit 0, `move-card.sh` into the escaped lane exits 0, the fallback title prints `ABC D`. No `strip_quotes` under `skills/`.
- **Other sections** (measured): `plan` 19, `discovery` 47, `cite_as` 10, `start_card` 18, `watch` 11, `lease` 64 passed at `467fd1e2`; `arm_pass` 45 passed at `81b413a8`.
- **Decided**: `arm_pass` failed at `467fd1e2`: its broken card `title: "Broken card` (a quote never closed) listed as `"Broken card`. A value that is not a valid quoted scalar now keeps `strip_quotes`'s reading (one `"` off each end), so a broken card still lists by name; `81b413a8`.
- **Decided**: `read-board.sh` titles already went through `heal-board.py` (merged since shaping), so the four titles printed decoded at the base. Only its fallback changed: one `bash` call into `lib.sh` `scalar_text`, so the decoder lives in one file.
- **Regression guard** (measured, same before and after): `frontier.sh` prints `back \ slash`, `card_ref` gives `back \\ slash`.
- **Raw logs**: kept by the lead with the branch's evidence (fail-before, each section, both repro runs).
