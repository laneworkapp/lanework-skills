---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:09:48Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T01:09:48Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced: a tab in a title gives `arm-pass.sh` an eighth field, and a folded title is cut to its first line in `arm-pass.sh`, `lease.sh list` and `card_ref`.**

- **Decided**: a new `fm_title` in `lib.sh` joins folded continuation lines, decodes through `scalar_text` from [cf082d44](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cf082d44-f164-414d-86e0-04870c43bbbc), and collapses every whitespace run to one space, the rule [dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f) uses in `read-board.sh`. `arm-pass.sh`, `lease.sh list` and `card_ref` call it.
- **Decided**: build after cf082d44 and dbe6b312. One cross-check case compares `arm-pass.sh` titles with `read-board.sh`'s.
- **Rejected**: a multi-line `fm_value` for every key. [cc107d32](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4) kept it one-line, and no other key the scripts read folds.
- **Rejected**: `heal-board.py`'s parser per title, as `read-board.sh` will use. One Python start per card is too slow for `arm-pass.sh`'s per-card loop.
- **Rejected**: lane lookup and the citation-prefix scans. A prefix is on the first line, and lane titles are written on one line.
- **Evidence**: a throwaway board from the pipeline templates, three Shaping cards, validator `failures 0`. `arm-pass.sh <board> Shaping`: 8 fields for `"tab<TAB>inside"`, 7 with `long text, folded over` for the folded card, 7 for the plain control. `lease.sh list` on the two leased: 6 fields and the cut title. `card_ref`: the cut title, and the tab kept. An awk prototype of the join printed `long text, folded over a second line`.
- **Evidence**: a `title: >-` block scalar fails the board validator as outside its dialect, so it is left out.
