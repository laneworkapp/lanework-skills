---
schema: 1
kind: card
title: "The two Python restamps add a second modified key beside a spaced or quoted one"
order: 32768
labels:
  - {text: "heal", kind: {type: "skill", text: "Skill"}}
  - {text: "merge", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-05T22:27:59Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:45:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T16:15:48Z
---
Both Python programs that restamp `modified` read a frontmatter key by the readers' rule, so a spaced or quoted key is replaced instead of written twice, and the merge judges its side by it.

## What is wrong

Run on main `88fea03f`, on throwaway files.

- **`heal-descriptors.py`** (`render`) matches only a line starting `modified:`. Beside `modified :`, `"modified":` or `'modified':`, one line or block, `--apply` adds a second key. The validator passes the file and a second run finds nothing.
- **`lanework-merge.py`** (`split_doc`) drops blanks before the colon and keeps quotes, so a quoted key is a key of its own:
  - the later side is judged older (`later` falls back to `created`), and its state loses;
  - the merged card holds `modified` and `"modified"`, and the driver exits 0;
  - `restamp` writes a second key beside it.
- **Same reader, other quoted keys**: with `"labels"` on every side and each side adding one label, the later side's list is kept whole. The other label is gone, with no merge comment.
- **A repeated key** is read from its first line and written with that line's value both times: `order: 1` then `order: 2` comes out as `order: 1` twice.

## Proposal

As the [counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711/ba85f2b2-62c7-4c26-80e9-f7ab281f11af) rules it.

- **One key rule**, `fm_key` of `lib.sh`, mirrored by a small function in each script whose comment names it: the text before the first colon, blanks before the colon dropped, one pair of quotes dropped, a line that starts with a blank never a key. No shared module.
- **`heal-descriptors.py`**: `render` tests `modified` by it. Every matching line becomes the canonical stamp and takes its indented lines with it.
- **`lanework-merge.py`**: `split_doc` files each line under that name. `restamp`, `later` and the per-key rules follow, so quoted `labels`, `reactions`, `config`, `title` and `created` are read too.
- **Lines stay as written** unless the merge already rewrites them (a restamp, a union of labels or reactions). The merge can therefore keep a quoted `"modified":` as its one key.
- **A repeated key reads from its last entry** (`fm_get`), as the validator and the readers' `fm_last` do. No collapse: both lines come out as the last one.

Not in this card:

- `title`, `order` and `kind` in `heal-descriptors.py`: [their own card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/365d72e3-699f-4256-b721-68076dfda0c3).
- Line ends and non-UTF-8 bytes in `restamp`: [their own card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89).
- A comment inside a brace value: [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be).
- The merge pass's own `kind: lane` test (`cmd_resolve`), a plain-spelling pattern that does not go through `split_doc`. It reads no stamp.
- Decoding an escape or a colon inside a quoted key, the limit `fm_key` accepts.

## Files

| path | change |
|---|---|
| `skills/merge/scripts/lanework-merge.py` | the key function; `split_doc` names entries by it; `fm_get` returns the last entry |
| `skills/heal/scripts/heal-descriptors.py` | the key function; `render` uses it |
| `skills/merge/references/rules.md` | one line: how a key is named, and that the last of a repeated key is read |
| `docs/scripts/merge.md` | the same, for the user |
| `docs/scripts/heal.md` | the Writes row: `modified` is replaced however its key is spelled |
| `tests/smoke.sh` | cases inside `sec_merge` and `sec_heal_descriptors` |

No flag or exit code changes, and no skill is added or renamed.

## Verification

Tests land first in their own commit. Red today:

- `heal-descriptors.py --apply` on a throwaway board, lanes with `modified :` and `"modified":`, one line and block: exactly one `modified`, canonical, and the validator passes.
- Driver, the later side carrying `"modified":`: that side's state wins and the file holds one `modified` key.
- `restamp` (the trash arrival) on `"modified":`, one line and block: one key.
- A side holding `modified: <old>` above `"modified": <new>`: judged by the new stamp.
- A plain `order` written twice on every side: the last value on both lines.
- Quoted `labels`, each side adding one: both kept.

Green before and after:

- A side holding `"modified": <old>` above `modified: <new>` (what `restamp` and the heal wrote): judged by the new stamp. It guards the last-entry read; the counsel record lists it as red, and today's reader already passes it.
- Every existing merge and heal case. On files with plain keys, each once, both scripts write the same bytes, timestamps and uuids aside.

Smoke: `tests/scope.sh main` decides. By its map today (read, not run) that is `static,founding,braces,lint_ask,watch,merge,lane_actors,label_kinds,heal_descriptors,usage_guard,signature`, as long as no line outside a `sec_` function changes in `tests/smoke.sh`.

## Done when

- Neither script writes a second `modified` key beside a spaced or quoted one.
- The merge picks the later side by a quoted `modified`.
- The cases above pass, and the red ones were seen red.
- `rules.md` and the two docs pages say how a key is read.
- The sections `tests/scope.sh main` names pass.

## Risks

- **Never in parallel with [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be)**: the same reader in `lanework-merge.py` and the same smoke section. One branch, or one after the other. Its counsel record, read while it was being shaped, puts its fault in the value parser and does not name `split_doc`.
- The driver runs with nobody watching. Review is adversarial.
- A respelled key now counts as a change to that key. A later side that only quotes `order` beats an earlier side's new `order`, as `order :` does today.
- A file that already holds a key twice keeps two lines. Where the last one is the older stamp, the merge now reads it, as the validator does.
- It depends on none of the five fixes in build. They share `tests/smoke.sh` (and one of them `tests/scope.sh`), so the branch starts from `main` after they merge.

## Open calls

None.

## Recommendation

Build, after the five fixes merge and not beside [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be): both defects are reproduced and the change is two small readers.

## Source

Split from [the restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195).
