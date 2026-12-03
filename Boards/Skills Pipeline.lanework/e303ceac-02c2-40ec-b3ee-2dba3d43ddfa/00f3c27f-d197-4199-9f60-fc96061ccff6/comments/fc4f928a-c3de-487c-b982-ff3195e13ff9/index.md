---
schema: 1
kind: comment
created:  {at: 2026-12-03T03:44:43Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-03T03:44:43Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
DONE. The skills healer is at v10, merged to `main`.

- **Same record**: a heal begun by the app's script and finished by `heal-board.py`, or the reverse, leaves one record.
- **Never through a link**: ported with the app's exact skip lines and exit codes. The reviewer diffed the new functions against the app's v10 script and found them identical apart from the script name.
- **Reserved name `anyone`**: already in the port, unchanged.
- **Found on the way** (step 2 of the proposal): `heal-descriptors.py` wrote through a linked lane folder. Fixed: a linked lane or board sheet is now a skip line. The signature write was already safe.
- **Docs**: the link rule is in `lanework/references/writes.md` § Healing. Heal stamp in the repo `CLAUDE.md` is v10.
- **Review**: independent, APPROVE with two notes, both fixed: the text now says a linked board `index.md` is never written but its config is still read (as the app does), and one docstring line was rewrapped.
- **Smoke**: full run on the final head `39b4b876`, 523 passed, 0 failed. This board's healer is still v9, so that run skipped the side-by-side cases.
- **Side by side**: the heal sections run once more with the app's v10 script as the board healer: 29 passed, 7 cases comparing the two, no difference.
- **Not checked**: the app's built-in Swift heal, and a link created during a heal after the walk (the exit 1 guard).

Changelog: "Healing a board no longer follows symbolic links inside it or changes anything through one, and names each link it skips." and "A heal begun by the app's healer and finished by the skill's, or the reverse, now leaves one record on the card, not two."

Ships in 0.14.0.
