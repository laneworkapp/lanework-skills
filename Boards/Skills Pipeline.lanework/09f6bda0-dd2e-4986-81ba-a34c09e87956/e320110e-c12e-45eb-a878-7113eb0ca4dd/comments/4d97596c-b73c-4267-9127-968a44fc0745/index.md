---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:51:52Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:51:52Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**COUNSEL (build): start now from `main`; no branch in flight lands first, and none touches a line this card edits.**

Read at `main` `8197922a`, nothing run: [the overlap, branch by branch](attachments/6c293308-ba4c-497c-988d-62c346e0707e/blob.md).

- **Approach**: the body as approved. One branch from `main`, the copy in the three scripts, every later read on the copy. The refusal for a failed copy is the script's one line, with no bare `cat:` line beside it.
- **Not**:
  - Not waiting for `fix-side-note`. It names other lines of all three scripts and has edited none yet; either order merges clean.
  - Not one section for all the cases. Each case sits in its script's own section, beside an existing case of that script, so `tests/scope.sh` needs no row and stays clear of the rows `fix-side-note` rewrites.
  - Not at the end of `sec_discovery`, `sec_plan` or `sec_board_writes`, and not straight after the last `post-ask.sh` case: four branches append there.
  - No header edit in `post-ask.sh`, `file-ticket.sh` or `file-record.sh`; no edit to a docs exit row. The sentence goes in each `--body F` option row, which keeps clear of the rows `fix-utf8` and the three UTF-8 cards change.
- **Added to Files**: `docs/scripts/plan.md`, the `--body F` row of `file-ticket.sh`. The body says all six scripts and names two pages; the sixth is documented there.
- **Split and order**: one worker. This card, then [686550c2](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8), [fc347644](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0) and [8bec7514](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723), each also after `fix-utf8`. Whichever of this card and a fix in flight lands second rebases its `tests/smoke.sh` hunks.
- **Tier**: sonnet
- **Review**: standard. Adversarial if the diff touches `lib.sh` or changes a refusal's exit code beyond the two directory moves.
- **Verify**:
  - The body's cases, red first in their own commit: three scripts red, three pins and nothing else changed.
  - In each of the three scripts the caller's path is opened once: after the copy it appears only in messages.
  - `tests/scope.sh --check` is clean with no map edit.
  - A trial merge with `fix-side-note` once its script edits exist: no conflict in the three scripts.
- **Open calls**: none
- **Back if**:
  - A script must read the body before a stage can exist.
  - A pin is red on `main`.
  - The fix needs `lib.sh`, or an existing smoke case must change.
  - `tests/scope.sh --check` asks for a row.
  - Another file flag is found losing piped bytes, beyond `start-card.sh --comment`.
