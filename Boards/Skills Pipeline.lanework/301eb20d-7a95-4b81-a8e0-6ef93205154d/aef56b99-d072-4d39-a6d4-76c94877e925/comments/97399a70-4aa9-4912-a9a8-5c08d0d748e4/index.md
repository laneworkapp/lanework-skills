---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:57:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:57:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build as the first commit of the compaction-guard branch; an error in either guard hides the key, a surrogate escape counts as one, and the write lands**

- **Scope**: stands, wider than the body. On `main` at `4cbe68b5`, `compact_fm` run directly exits 1 on (libyaml refuses each file):
  - `- "\uZZZZ"` and `- "\u12"` under a key, the same one level down under `- x:`, and as a quoted key inside a block mapping: `ValueError` out of `uncomment`, in `hide_commented`.
  - `- "\ud800"` and `- "\ud83d\ude00"`: no guard fires, the key is rewritten, and the write dies with `UnicodeEncodeError` after the staged file was opened, which leaves it empty. The callers stop there, so the card is untouched and the write is refused.

  Already right: the escape in a flow list or as a mapping's value is hidden by `hide_unread`, as 0.
- **Approach**:
  - `hide_commented` takes any error as doubt and hides the key, as `hide_unread` does.
  - `hide_unread` hides a key whose value, as read, cannot be written as UTF-8.
  - `compact_fm` has the whole text in hand before it opens the file: no error leaves an empty stage.
- **Not**:
  - Not `read_double` in `heal-board.py`, where the unguarded `int()` sits: a hand port, run beside the board's healer in smoke.
  - Not inside `uncomment`: `union_labels` and `read_value` share it, and `label-card.sh` has its own unreadable-card line.
  - Not a bad escape in a quoted key at column 0: `Doc()` raises before any guard, as it does for a quote left open there. It stays a refusal, and the docs row says so.
  - Not an escape that decodes to a control character: see [the lossy-shapes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566).
- **Split and order**: one worker and one branch with the lossy-shapes card; this card is the first commit, red cases before it. Files: `skills/lanework/scripts/lib.sh` (`hide_commented`, `hide_unread`, the python in `compact_fm`, their comment blocks), `docs/scripts/lanework.md` (the `compact_fm` row), `tests/smoke.sh` (the guard's block in `sec_lease`).
- **Tier**: sonnet to shape, sonnet to build
- **Review**: adversarial, opus, one review for the branch: every script sources `lib.sh`. Attack: a script's own key (`claimed`, a stamp) hidden by the wider catch; a healthy key beside the bad one that no longer compacts; a valid escape (`"\u00e9"`, `"\\u12"`) now hidden; an error that still escapes `compact_fm`.
- **Verify**:
  - Red first, by real `lease.sh stake`, `renew` and `release` on a throwaway board, one card per shape under Scope: exit 0, the lease landed, the key's lines byte for byte, the validator's verdict unchanged.
  - Pins, green at both ends: a key holding a valid `\u` escape and a key holding an escaped backslash before `u` are written as on `main`.
  - The population run of the lossy-shapes card covers this commit too: 0 files differ from `main`.
- **Open calls**: none
- **Back if**:
  - the key can be hidden only by editing `heal-board.py` or `uncomment`
  - a script's own key is ever hidden
