---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:49:22Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:49:22Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: compaction rewrites a key only when the reader took every line of it; any other key stays byte for byte, and the write goes on**

- **Approach**: a guard in `compact_fm` (`lib.sh`), by the same means [the multi-line comment card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1) adds: the key is hidden from `heal_layout`. A key is hidden when its read stops before its last line at any depth (inside a `- ` entry too), yields a second key, or is one of the misread shapes [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534) lists (a key twice in one mapping, a key line indented long). The shaper's prototypes on that card are the starting point. The script's own keys still land: a stake is not refused for a fault in someone's `labels`. The validator fails the card before and after, which is the signal.
- **Not**:
  - Not a change to `heal-board.py`: it is a hand port, compared with the board's healer in smoke.
  - Not a refusal and not a stderr line: compaction is layout, and `lease.sh` runs it at every renewal.
  - Not compacting only the caller's own keys: it changes what a stake does to readable keys, and leaves the filing scripts open.
  - Not `union_labels` or the lane defaults: [the label-card drop](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba) and [the labels-write card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4) hold those.
- **Split and order**: one worker. After the multi-line comment card, never beside it; that card waits on [the label-card read errors card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-7f24-427c-a2d6-ae5bf0a2e91d) (`fix-label-read`), so this one does too. Branch from main after [the restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (`lib.sh`, `lease.sh`) and [the heal v11 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) (`Doc`). Never parallel with the label-card drop or [file-card and UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8): same functions. Files: `skills/lanework/scripts/lib.sh`, `docs/scripts/lanework.md` (the `compact_fm` row), `tests/smoke.sh`.
- **Tier**: sonnet to shape, sonnet to build
- **Review**: adversarial: every script sources `lib.sh`, and the fault is text deleted from files.
- **Verify**: red first, by real `lease.sh stake`, `renew` and `release` on a throwaway board, one card per shape in the heal card's two tables that reaches compaction (`labels`, `icon`, `waiting`, an unknown key, a block `created` stamp): the key's lines byte for byte, the lease landed, exit 0, the validator's verdict unchanged. One filing script on a lane or template that holds such a key. Pins, green before and after: block lists at 2 and 4 spaces and at column 0, a flow value over lines, a comment and a blank line inside a value are compacted as today. No key under `Boards/`, `tests/` and `skills/` that compacts today is hidden.
- **Open calls**: none
- **Back if**: part 3 of the heal card lands first (then its test is called, no second copy); the multi-line comment card lands a different way to hide a key; the guard hides a shape the app writes; a script's own key (`claimed`, a stamp) is ever hidden.
