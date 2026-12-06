# Branches in flight against the piped-body card

Read at `main` `8197922a`. Committed diffs from `git diff main...<branch>`; uncommitted from each worktree's `git status` and `git diff -U0`. Nothing run, no smoke section.

## Files this card edits

| File | Lines on `main` this card touches |
|---|---|
| `skills/work/scripts/file-card.sh` | 37-50: readable check, frontmatter check, stage and trap, the write |
| `skills/work/scripts/post-comment.sh` | 62-67 (readable check, frontmatter check, stage), 99 (attach pass), 160 (warning pass) |
| `skills/discovery/scripts/file-question.sh` | 45 (readable check), 69-87 (ask block reads), 93 (stage), 124 (the write) |
| `docs/scripts/work.md`, `discovery.md`, `plan.md` | the `--body F` option rows |
| `tests/smoke.sh` | new cases in `sec_board_writes`, `sec_post_comment`, `sec_discovery`, `sec_plan` |

## Branch by branch

| Branch | Base | Holds now | Same file | Same lines |
|---|---|---|---|---|
| `fix-side-note` | `88fea03f` | uncommitted: `tests/smoke.sh` (+138 after line 5606), `tests/scope.sh` (map rows 270-278, 322-331, 353) | Its card names all three scripts: `file-card.sh` the no-validator note (58); `post-comment.sh` 130, 134, 170; `file-question.sh` 112, 114. Not edited yet. | No. Nearest pair is `post-comment.sh` 160 and 170. `tests/scope.sh`: only if this card adds a row. |
| `fix-utf8` | `88fea03f` | uncommitted: `tests/smoke.sh` (+51 after line 3139) | Will edit `lib.sh`, `post-ask.sh`, `docs/scripts/work.md` (the `post-ask.sh` exit rows). None of the three scripts. | No, if this card's `post-ask.sh` pin is not placed after line 3139 and its docs sentence stays in the `--body F` rows. |
| `fix-restamp` | `88fea03f` | uncommitted: `tests/smoke.sh` after lines 188, 1493, 1786, 5672, 7250 | `tests/smoke.sh` only | No, if no case is appended at the end of `sec_discovery`, `sec_plan` or `sec_board_writes`, and no helper after line 188. |
| `fix-label-read` | `88fea03f` | uncommitted: `tests/smoke.sh` (+36 after line 5664) | `tests/smoke.sh` only | No, same condition. |
| `fix-heal-bom` | `88fea03f` | 1 commit: `tests/smoke.sh` 1041-1092 (`sec_heal_board`) | `tests/smoke.sh` only | No. |
| `build-sweep-rules` | `8197922a` | 3 commits: `README.md`, `docs/skills/work.md`, four `skills/work/references/` files, `counsel-record.md` | None | No. |
| `build-merge-reader` | `8197922a` | 1 commit: `tests/smoke.sh` (+151 after 4406); uncommitted: `docs/scripts/merge.md`, merge skill files | `tests/smoke.sh` only | No. |
| `build-guide-leftovers` | `8197922a` | 1 commit: `lib.sh` 194, 197; `docs/scripts/lanework.md`; `writing.md`; `tests/smoke.sh` (+7 after 2260) | `tests/smoke.sh` only | No. |
| `build-migrate-pair` | `8197922a` | 2 commits: `migrate-asks.py`; `tests/smoke.sh` 4580 | `tests/smoke.sh` only | No. |

## `tests/scope.sh` rows on `main`

Each of the seven scripts already lists the section its own cases sit in, so cases placed there need no new row:

| Script | Section | In its row |
|---|---|---|
| `file-card.sh`, `move-card.sh` | `board_writes` | yes |
| `post-comment.sh`, `post-ask.sh` | `post_comment` | yes |
| `file-question.sh`, `file-record.sh` | `discovery` | yes |
| `file-ticket.sh` | `plan` | yes |

`fix-side-note` adds `board_writes` to the `file-question.sh` and `file-ticket.sh` rows. A case here that runs either from `sec_board_writes` would need the same row edit, on the same lines.
