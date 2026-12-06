---
schema: 1
kind: comment
created:  {at: 2026-12-06T09:27:46Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T09:27:46Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built: `start-card.sh` reads `--comment` once into a `start-card-comment.*` temp copy, so a piped START lands whole, at `ede71c6d` on `fix-start-comment`.**

- **Fail-before**: `tests/smoke.sh --only start_card` at red commit `3f0cd13f` (source unchanged from `35482cdf`): `17: a small START through procsub (rc 0): ... (0 of 24 bytes landed)`, exit 1 (measured).
- **Pass-after**: `--only static,founding,lint_leases,start_card,label_kinds,board_writes,commit_board,headers,lease,usage_guard,signature` at `ede71c6d`: 243 passed, exit 0; the new case is `ok 58` in `start_card` (measured). `tests/scope.sh --check` exit 0; `check-sizes.sh` 68 rows, 0 wrong. Case 17 covers a pipe, `/dev/stdin` from a file and from a pipe at 24 B and about 200 KB (byte-identical to a file's START), a directory (unreadable refusal naming the path), a piped non-START (exit 1, board byte for byte), no `start-card-comment.*` left after a success, each refusal, a failed stake, a TERM during the stake and a TERM during the record.
- **Departed from the card**: none. `braces` is in the `scope.sh main` line and was not run (the brief reserves it for the lead).
- **Exit codes and the undo**: no exit code changes (the directory case was exit 1 and stays 1, with the unreadable message). What `cleanup` undoes is unchanged; it gains one `rm -f "$COPY"` placed after its `wait`. An EXIT trap is set earlier (at the copy) and `cleanup` replaces it.
- **Limit seen, unchanged**: a SIGKILL leaves the copy.
- **Not verified**: `braces`, the full run (the lead's).
- **Attached**: [red run](attachments/32009575-04a9-4b5a-94d0-f426b7d6222e/blob.txt): the failing line; [green run](attachments/5ab31946-396a-47bf-9713-3ac15aadbd91/blob.txt): 243 ok lines and the summary.
