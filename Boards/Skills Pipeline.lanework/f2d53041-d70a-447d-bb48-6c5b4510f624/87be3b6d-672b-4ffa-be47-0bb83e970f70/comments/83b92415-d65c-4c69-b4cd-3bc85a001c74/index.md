---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:21:05Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:21:05Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: catch the unreadable card where `union_labels` reads it, and have `label-card.sh` name the real card in one line; every unreadable shape at those two reads, not the hash alone**

- **Approach**: The traceback comes from `union_labels` in `skills/lanework/scripts/lib.sh`, not from `label-card.sh`. Two reads of the card there are unguarded: the document read and the parse of the `labels` span. The board read and the lane read in the same file already catch `OSError`, `ParseError` and `UnicodeDecodeError` and die in one line; the card reads get the same treatment. Runs on a throwaway board show the hash is one case of several with the same traceback: an unclosed flow entry, stray text after a quoted value, the same entry in a block list, a file with no frontmatter, a byte that is not UTF-8. All of them are in scope, since one guard covers them and a hash-only fix would leave the traceback for the rest. The body's "What is wrong" and title-level claim widen to say so.
- **Not**: 
  - Not a change to how a ` #` is cut. An unquoted ` #` starts a comment in YAML, the validator rejects the same card, and the card stays refused.
  - Not a repair or a requote of the entry. Nothing is written.
  - Not a bare `except Exception`, and not a `2>/dev/null` on the Python call: either would hide a real fault in the script.
  - Not the staged path in the message. `union_labels` is handed a copy under a temp dir, so a message built only inside it names a file that is gone when the caller reads it. The line the caller sees must carry the card's own path.
  - Not the non-UTF-8 handling of other scripts. That stays with [post-ask fails unpredictably on a card with a byte that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/64531dfc-77d6-4c1d-b07f-214c4d0d7658/a13bc5a9-9063-43b4-af04-680b557a5cdc); here only the traceback in `label-card.sh` goes.
- **Split and order**: One worker. Files: `skills/lanework/scripts/lib.sh` (`union_labels`), `skills/work/scripts/label-card.sh` (the message and the header's exit-1 causes), `docs/scripts/work.md` (the same cause), `tests/smoke.sh` (new cases). Branch from `main` after `fix-session-name` and `fix-postask-crlf` have merged: between them they touch `lib.sh`, `docs/scripts/work.md` and `tests/smoke.sh`, in other hunks. Other open cards that change `union_labels` or `label-card.sh` land on the same branch as this one, one run for the batch.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: 
  - On a throwaway board, `label-card.sh` on a card with `labels: [{text: a #b, kind: {type: text}}]`: exit 1, stderr holds no `Traceback`, one line holds the card's real path and the parser's reason, the card is byte for byte as before.
  - The same four checks for a card with no frontmatter and for a card with a non-UTF-8 byte.
  - A readable card still gets its label, and the filing scripts that call `union_labels` on their own staged file still pass their cases.
  - A smoke case for the hash and one for another unreadable shape; `bash -n` on both scripts; the sections `tests/scope.sh main` names.
- **Open calls**: none
- **Back if**: 
  - The guard cannot be placed without changing what a filing script (`file-card.sh`, `file-ticket.sh`, `file-question.sh`, `file-record.sh`) prints or exits with.
  - A traceback remains from a third place in `label-card.sh` after both reads are guarded.
  - The fix would need a change in `heal-board.py`, which is a hand port of the board's healer.
