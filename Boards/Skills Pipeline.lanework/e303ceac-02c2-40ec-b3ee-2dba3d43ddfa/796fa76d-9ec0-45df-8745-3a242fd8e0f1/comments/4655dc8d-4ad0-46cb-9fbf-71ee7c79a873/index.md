---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:23:12Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:23:12Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: scripts read a value with its comments out, by the app's rule; compaction leaves a commented key as written; `heal-board.py` untouched**

- **Measured**: the reader and the compaction pass alone (the same call `compact_fm` makes), on throwaway files; no script run.
  - Compaction writes the wrong key on any key, a stamp included: `created: {at: …, # why` with `by: {…}}` under it becomes `"# why by"`, and the stamp loses its `by`.
  - `{a: 1,#c` with `b: 2}` under it: `uncomment` in `lib.sh` sees no comment, and compaction writes `"#c b"`. The same with the `#` straight after `{`.
  - A comment trailing a line of a block value (`- a # why`) is read rightly, and compaction drops it without a word.
  - The board's `config` reads wrong too: a commented entry of `config.labels` gains a `# why text` key. `union_labels` stamps cards from that read.
  - A comment that cuts an entry short: `[a # why` with `b]` under it reads as one item `a b` once the comment is out. The app's parser refuses that value ([the heal-side card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc), its check).
- **Approach**: two things in `lib.sh`.
  1. **One comment rule, one copy.** `uncomment` leaves `union_labels` and becomes the one definition every script path uses. It takes the app's rule now: a `#` straight after `{`, `[` or `,` opens a comment too. A guard that sees fewer comments than the app does lets the wrong key through.
  2. **Compaction guard.** `compact_fm` leaves as written any key whose lines hold a comment, the one on the key's own line that a rewrite already carries excepted. It is layout only. Seeing a comment where there is none costs nothing; missing one writes a wrong key. So any doubt leaves the key.
  3. **Reads.** Every script read whose result is written into a file takes the comments out first: the card's own `labels` (today), a lane's `card-defaults`, the board's `config`.
  4. **A comment that cuts an entry short** (more of the value follows on a later line with no separator between) makes the value unreadable, as it is to the app. Compaction leaves the key. A read refuses with the script's existing unreadable-file exit, nothing written. No guessed item.
- **Not**:
  - Not changing the reader in `heal-board.py`: that is the port, and it waits for the app's healer. The guard and the reads sit in front of it.
  - Not a guard limited to `{…}` and `[…]` values: the block case loses the comment by the same write, and one rule is simpler than two.
  - Not refusing the lease on a commented card: the lease writes `modified` and `claimed` only, and every other key can stay as written.
  - Not the refusal of `{a: b: c}` with no comment in it: that stays with the heal-side card.
  - Not the read-only paths (`read-board.sh`, `priorities_of`): they print and write nothing. The shaper lists them and what they print, and they wait for the port.
- **Split and order**: one worker. Build after [the label-card read errors card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-7f24-427c-a2d6-ae5bf0a2e91d) has merged: it guards the same reads in `union_labels`, and the refusal in point 4 exits through its guard. [The restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) edits `lease.sh` and `lib.sh` elsewhere: a rebase, no dependency. The other three in flight: none. It lands before the heal port, which then moves `uncomment` into `heal-board.py`; the compaction guard stays.
- **Tier**: sonnet
- **Review**: adversarial. Every script sources `lib.sh`, and a wrong reading is written into files.
- **Verify**: each fails today unless marked.
  - `lease.sh stake`, then `renew` and `release`, on a card whose `icon` holds a comment over several lines: `icon` byte for byte as written, the lease landed.
  - The same with the comment inside `created`, and with `{a: 1,#c` then `b: 2}`.
  - A block value with a comment trailing an item: the comment is still there after a stake.
  - `file-card.sh` into a lane with a commented `card-defaults.labels` list: the real labels only. The same through `file-ticket.sh`, `file-record.sh` and `file-question.sh`, or one case that covers their shared call.
  - `file-card.sh --label` of a kind whose `config.labels` entry holds a comment over two lines: the card's stamp carries the kind's real keys. The shaper measures today's result first.
  - `[a # why` then `b]` in a lane default, and in a card's `labels` under `label-card.sh`: exit 1, nothing written.
  - A `#` inside quotes or inside a word (`a#b`), and a quoted scalar over two lines holding ` #`: compacted as today (passes before and after).
  - A comment on the key's own line above a block: compacted and carried, as today (passes before and after).
  - `label-card.sh` on a commented `labels` value still ends right (passes before and after).
  - `heal-board.py` unchanged against `main`; the full `tests/smoke.sh` passes (`lib.sh` is a `full` row).
- **Also delivered**: the body's list of every script path that reads a value over several lines through this reader, each marked write or print. `docs/scripts/lanework.md` rows for `compact_fm`, `union_labels` and `union_lane_defaults` say what a comment does.
- **Open calls**: none
- **Back if**: a script path is found that writes a wrong key or item and that neither the guard nor a read in `lib.sh` can reach without changing `heal-board.py`; the no-blank rule changes what `label-card.sh` writes on a card it handles rightly today; the cut-short refusal turns away a value the app reads; the read-errors card lands in a shape that gives the refusal no clean exit.
