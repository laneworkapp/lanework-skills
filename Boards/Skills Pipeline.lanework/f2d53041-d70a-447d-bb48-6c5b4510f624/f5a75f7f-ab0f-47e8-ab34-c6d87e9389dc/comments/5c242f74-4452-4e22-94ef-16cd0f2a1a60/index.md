---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:32:55Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:32:55Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Ruled, script writes**: guarded ahead of the app, on a card of its own in Issues under `lanework` and `work`, linked from this body. My record called the script reach small and was wrong: `lease.sh` compacts the whole card on every stake (`compact_fm`, read in the script). The app-first ruling covers what a heal does. A script's own write is no port of anything, and guarding it changes no heal and no heal version. That card delivers, in `lib.sh` only, with `heal-board.py` untouched:
  - a script's compaction leaves as written any key whose value holds a comment inside it. It is layout only, so leaving it costs nothing, and it is where the labels card's H17 change ends anyway;
  - a script's read of a lane's `card-defaults` reads the comment out, as `union_labels` does;
  - its shaper lists every other script path that reads a value over several lines through this reader.
  - It waits on nothing and lands before this port.
- **Change**: What is wrong, Verification, Done when, Risks, Recommendation. The script-write bullets stay as evidence and link that card. The `lease.sh` and `file-card.sh` cases move to it. Done when reads "by heal". The first risk says the healers keep writing the wrong key until the app moves, and that script writes are guarded by that card. The recommendation drops "from an everyday lease".
- **Ruled, the `#` with no blank before it**: the rule follows the app's parser. Proposal: a `#` straight after `{`, `[` or `,` also opens a comment. Measured on libyaml 0.2.1 through Ruby: `{a: 1,#c` then `b: 2}` reads `a` and `b`, the same after `{` and after `[`, and `x#c` stays one value. The risk line comes out. Verification gains the three cases. Files notes that `uncomment` takes this rule as it moves.
- **Ruled, the added refusal**: stands as written. libyaml refuses `{a: b: c}`, `{color: #ff0000,` then `b: 1}`, and `{a: 1 # why` then `b: 2}`, and reads `{a: b` then `c, d: 1}` as `b c` (same probe).
- **Change**: Risks. Add: the refusal also reaches a value with no comment. `{a: b: c}` reads today as `b: c` and will not parse after.
- **Change**: Proposal, part 1. The app's healer takes the whole reading: the comment rule, the no-blank rule and the refusal. Part 1 names all three, so the port has something to match.
- **Ruled, the claims found wrong in my record**: all three corrections stand. `color: #ff0000` is a comment. `compact_fm` is not limited to new files. A value that fails to parse skips the file only where a rule reads that key.
- **Ruled, the comment on the key's line inside a value still open**: it is inside the value. Follow-up records on [the labels card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7) and [the card for the other values](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81) give each body its one line. Change: Risks here, that bullet says so and links them in place of "as written they do not count this one".
- **Change**: Files, `lib.sh`. Say that the guard card lands first, and that this port then moves `uncomment` into `heal-board.py` with the script paths calling it there. The compaction guard stays.
