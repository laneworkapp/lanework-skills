---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:33:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:33:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: keep the comments through a labels write; an add that matches an entry the app cannot read is refused with a message naming the heal, never written beside it.**

- **Approach**:
  - **Comments**: a `label-card.sh` write loses no comment text from the old `labels` value. Comment lines inside the list, and a comment trailing an entry line, come back in file order as comment lines directly under `labels:`, and the list is then written as a block whatever its length. Entries are re-stamped, folded and reordered by the write, so a comment has no entry left to stay beside; the top of the list is the one stable place. H17 leaves a list with a comment inside alone, so the heal still finds nothing. Keeping beats documenting the drop: the comment is a person's text, and every other path here that drops one records it first.
  - **Match**: reproduced on a scratch board, wider than the title says. An add is skipped silently (exit 0, nothing written) when it matches, exactly or by case, any entry in a retired spelling: no `kind`, a bare string, a string `kind`. The app does not draw those, so the caller is told nothing and sees no label. Deliver: under `--strict`, exit 1, nothing written, one stderr line naming the entry as the card wrote it and `lanework/scripts/heal-board.py`. Several labels in one call: the whole call is refused, as for every other strict refusal. Non-strict callers (lane defaults) keep the silent skip.
  - **Wording**: fix the "Run it before compact_fm" comment to say which caller it holds for. `writes.md` and the script header say what the bytes do: an unreadable entry comes back with its value and place at the tail, strings re-quoted, not byte for byte. Check that claim against a plain-written entry before writing it.
  - **Docs**: the `label-card.sh` section of `docs/scripts/work.md` takes the new exit-1 cause and the comment rule in the same change.
- **Not**:
  - Not writing the label beside the unreadable entry, though the app's picker would. Checked: the heal then stamps the old entry with the `text` kind and folds nothing, so the card ends with `old` and `Old`, which the guide rules out.
  - Not promoting the matched entry in place. That is the heal's H07 to H09 run on one entry with no record, and it departs from "unreadable entries stay as written, at the tail".
  - Not exit 0 with a note. Callers discard stderr, and the label the caller asked for is not on the card as the app reads it.
  - Not a change to `Doc.set` or anything else in `heal-board.py`. It is a hand port of the board's healer and smoke runs the two side by side. The comment handling lives in `union_labels`.
  - Not a refusal for a list with a comment inside. It would send the caller to a hand edit of `labels`, the write the script exists to replace.
- **Split and order**: one worker, one branch. Files: `skills/lanework/scripts/lib.sh`, `skills/work/scripts/label-card.sh` (header only), `skills/lanework/references/writes.md`, `docs/scripts/work.md`, `tests/smoke.sh`. Both cards that also touch `label-card.sh` or `lib.sh` in Shaping merge around this one in any order, but not in parallel on the same lines of the header.
- **Tier**: sonnet
- **Review**: standard. Adversarial if the diff reaches `heal-board.py`.
- **Verify**: new cases in `sec_board_writes`, each failing before the change:
  - a block list with a comment line between entries and a trailing comment on an entry: after an add, every comment's text is in the file once, the key-line comment still on the key line, the board validates, the heal finds nothing;
  - a flow list with a key-line comment: unchanged behavior, the comment stays on the key line;
  - an add matching a kindless entry by case, one matching exactly, one matching a bare string: exit 1, the file byte-identical, the message names the entry and the heal;
  - after `heal-board.py --apply` on that card, the same add is a no-op with exit 0.
- **Open calls**: none
- **Back if**:
  - keeping a comment cannot be done without touching `heal-board.py`;
  - the refusal turns out to reach a `file-*.sh` path or a lane-defaults union;
  - the new exit 1 breaks an existing smoke case that relied on the silent skip;
  - the board's own healer is found to treat a comment inside `labels` differently from H17's "left alone".
