# App heal fixtures

The Lanework app's own fixtures for heal rules H18 to H20 and its stack weight fit, copied unchanged from the app repo (read from its `main` at `8b9c0342f`). They hold `skills/lanework/scripts/heal-board.py` to what the app's healer, `Schema/1/bin/lanework-heal.py` at `lanework-heal v9`, is held to. Synthetic boards: made-up ids, no real content.

| here | app path | last app commit |
|---|---|---|
| `H18/<case>/` | `Schema/1/heal-fixtures/H18/<case>/` | `ffe172f0f` |
| `H19/<case>/` | `Schema/1/heal-fixtures/H19/<case>/` | `5ad439269` |
| `H20/<case>/` | `Schema/1/heal-fixtures/H20/<case>/` | `bd5780c0d` |
| `stack-weight-fit.json` | `Fixtures/stack-weight-fit.json` | `8712371e6` |

Each case is a damaged `before.lanework`, its healed `after.lanework`, and `expect.json` naming the repairs (`<file>: Hnn`), the skipped files and the records. `tests/smoke.sh` section `heal_board` runs every case as the app's `scripts/test-heal.sh` does: the dry run lists exactly those repairs and skips and writes nothing, `--apply` on a copy lands byte for byte on `after.lanework` (the plugin signature aside), and a second `--apply` changes nothing. It runs each fit case through `stack_fit`.

Older rules' fixtures (H01 to H17) are not copied: the side-by-side cases in smoke hold those rules.

Re-copy when the app healer moves on (the repo `CLAUDE.md` names the step): `git -C <app> archive main Schema/1/heal-fixtures/<rule> Fixtures/stack-weight-fit.json`, then replace these folders and the commits above.
