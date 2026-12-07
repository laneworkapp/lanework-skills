---
schema: 1
kind: card
title: "hide_commented raises on a bad unicode escape and the write is refused"
order: 232448
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T11:50:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T04:36:57Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A script write on a card whose key holds a quoted escape the reader cannot read, or cannot write, leaves the key as written and the write lands, where today it is refused or dies with the staged file emptied.

## What is wrong

`compact_fm` run directly on a throwaway file, as `lease.sh` runs it at every stake, renew and release (`compact_fm "$stage/index.md" || { rm -rf "$stage"; return 1; }`). Exit 1 on `main` (`4cbe68b5`) for each, and libyaml 0.2.5 refuses each file:

| Key's lines | Today |
|---|---|
| `tags:` / `  - "\uZZZZ"`, and `  - "\u12"` | `ValueError` out of `uncomment` (`holder`, then `split_key`, then `read_double`'s `int(..., 16)`), caught nowhere in `hide_commented`: exit 1, the write refused |
| `tags:` / `  - x:` / `      - "\uZZZZ"` (one level down); `tags:` / `  - "\uZZZZ": 1` / `    b: 2`; `tags:` / `  "\uZZZZ": 1` | the same `ValueError` |
| `tags:` / `  - "\ud800"`, and `  - "\ud83d\ude00"` | no guard fires and the key is rewritten; the write then dies with `UnicodeEncodeError` after the staged file was opened for write, which leaves it empty (0 bytes). The callers stop there: the card is untouched and the write refused |
| `"\uZZZZ": 1` at column 0 | `ValueError` out of `hb.Doc()`, before any guard; the file is not opened for write |

- A healthy key in the same file is not compacted either, because the whole write dies.
- Already right: a bad escape in a flow list or as a mapping's value is hidden by `hide_unread`, as 0. A valid escape (`"\u00e9"`) and an escaped backslash (`"\\u12"`) are written as text and stay so.
- Found different from the cards' first wording: a literal emoji (`- "😀"`) is not a fault: it compacts to `tags: ["😀"]`, exit 0. Only the escaped surrogates fail.
- Seen on the way, not here: Python's `int(x, 16)` takes `\u+041`, `\u 41a` and `\u1_23` as characters. libyaml refuses all three, and the key is written as `["A"]`, `["К"]`, `["ģ"]`: the text changes with no error. The reader is `read_double` in `heal-board.py`, which counsel keeps out. Kept out of scope, filed as [its own Issue](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1); a guard that hides a `\u` not followed by four hex digits needs no edit to `heal-board.py`.

## Proposal

As [counsel ruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925/97399a70-4aa9-4912-a9a8-5c08d0d748e4): the first commit of the branch it shares with [the lossy-shapes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566), red cases before it.

- **`hide_commented`** catches any error from `uncomment` (it catches `hb.ParseError` only): the key is hidden, the write lands, as `hide_unread` already does for an error.
- **`hide_unread`** hides a key whose read value, strings and keys at any depth, cannot be encoded as UTF-8 (a lone surrogate from an escape). Reported as 0, the number of a guard doubt and of every error, so the hidden-key report keeps its shape.
- **`compact_fm`** builds the whole text (`doc.text()`, encoded) before it opens the file. What the guards miss then exits 1 with the staged file as it was, never empty. It does not swallow the error.
- Not `read_double` in `heal-board.py` (a hand port, run beside the board's healer in smoke); not inside `uncomment` (`union_labels` and `read_value` share it, and `label-card.sh` has its own unreadable-card line).
- A bad escape in a quoted key at column 0 stays a refusal: `hb.Doc()` raises before any guard, as it does for a quote left open there. The docs row says so.
- Not an escape that decodes to a control character: [its Issue](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c554ecf-b72b-449a-b7bb-5a7c94f97fcc).
- The docs row of `compact_fm`: a value the reader cannot read or write is left as written; a bad escape in a quoted key at column 0 is still refused.

## Files

- `skills/lanework/scripts/lib.sh`: `hide_commented`, `hide_unread`/`judge_key` (HIDDEN_KEYS_PY), the python in `compact_fm`, and their comment blocks.
- `docs/scripts/lanework.md`: the `compact_fm` row (the same edit as the lossy-shapes card's; one row, written once).
- `tests/smoke.sh`: the guard's block in `sec_lease`.

## Verification

Red first, as the branch's first commit.

- Real `lease.sh stake`, `renew` and `release` on a throwaway board, one card per shape: `- "\uZZZZ"`, `- "\u12"`, the same under `- x:`, a quoted key in an item, a quoted key in a block mapping, `- "\ud800"`, `- "\ud83d\ude00"`. Each: exit 0, the lease landed, the key's lines byte for byte, the validator's verdict unchanged.
- A healthy key beside a bad one is compacted.
- The column-0 case: `lease.sh stake` exits as today (the refusal), the card untouched.
- The safety net: `compact_fm` called with `HIDDEN_KEYS_PY` replaced by a `hide_unread` that returns `{}` on a file holding `- "\ud800"` exits 1 and leaves the file byte for byte (on `main` it leaves 0 bytes).
- Pins, green before and after: a key holding `"\u00e9"` and one holding `"\\u12"` are written as on `main`; a literal `"😀"` compacts as on `main`; a script's own key (`claimed`, a stamp) is never hidden: the lease lands in every case above.
- The population run of the lossy-shapes card covers this commit too: 0 files differ from `main`, 0 keys hidden.
- `bash -n`; `heal-board.py` unchanged against `main`; `tests/scope.sh main` names `full` (`lib.sh`): owed once, on the landing branch.

## Done when

- Every shape in the table but column 0 is left as written with the write landed, the safety net leaves a file whole, every pin holds, and the docs row says what is hidden and what is still refused.

## Risks

- The wider catch in `hide_commented` could hide a key it should compact. Attack: a script's own key hidden, a healthy key beside the bad one left alone, a valid escape now hidden, an error that still escapes `compact_fm`.
- Same files and range as the lossy-shapes card: one branch, one full run, one adversarial review at opus. Never beside a branch that edits `lib.sh` between `frontmatter_of` and `union_labels`.
- Back to counsel if the key can be hidden only by editing `heal-board.py` or `uncomment`, or if a script's own key is ever hidden.

## Open calls

None.

## Recommendation

Build: a routine lease write is refused, or dies leaving a staged file empty, on a card an owner can hand-edit (sonnet to build, with the lossy-shapes card).

## Source

Found by the adversarial reviewer of the guard card ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7/920165e4-5643-4540-be01-43b90af4690b), note 4).
