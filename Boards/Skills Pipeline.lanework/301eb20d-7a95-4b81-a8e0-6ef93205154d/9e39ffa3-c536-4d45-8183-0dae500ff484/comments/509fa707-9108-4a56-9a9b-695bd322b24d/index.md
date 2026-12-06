---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:35:59Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:35:59Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: real, and worse than an error: from a read-only working directory under a sandbox some shipped scripts write with a check skipped. Take every here-document and here-string out of the shipped shell scripts, and have smoke refuse a new one.**

- **Finding**: reproduced on a throwaway board under `sandbox-exec` (`/private/var/tmp`, `/tmp` and the working directory denied, `TMPDIR` writable, as a sandboxed session has it).
  - **Count**: 29 sites in 15 of the 28 `.sh` files under `skills/*/scripts`. 7 here-documents: 6 in `lanework/scripts/lib.sh`, 1 in `lanework/scripts/read-board.sh`, 540 lines of Python between them. 22 here-strings in 14 files: 13 feed `grep` or `sed`, 9 feed `read` or a `while read` loop. The `.py` scripts hold none.
  - **Every script is hit**: `lib.sh` lines 405 and 544 are here-documents read when the file is sourced, each followed by `|| true`, so the error is swallowed and `COMMENT_RULE_PY` and `HIDDEN_KEYS_PY` are left unset.
  - **Fails with a wrong message**: `read-board.sh` prints nothing but the bash error; `file-card.sh` and `lease.sh stake` stop on `COMMENT_RULE_PY: unbound variable`; `start-card.sh` says "no working lane" on a board that has one (`lib.sh` 165).
  - **Writes with a check skipped**: `post-comment.sh` posted a body that opens with a handle and lists options, exit 0. From a writable directory the same call is refused ("the body reads like a question ... nothing written"); the refusal sits behind a here-string (line 127). `move-card.sh` moved the card, its `DEPRECATED` note behind a here-string too.
  - **By reading, not run** (it runs git): `commit-board.sh` 250 builds its `.DS_Store` and `comments/.draft` refusal list from a here-string followed by `|| true`, so the refusal is off in the same state.
  - **Who meets it**: a session with the sandbox on, whose agent runs `cd <plugin folder>/skills && <skill>/scripts/x.sh`. The skills cite scripts in that relative form, and the kept scenario runs on [940ea507](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/940ea507-ad74-4d34-9543-9a948c41602a) show agents doing it in 11 of 25 runs of scenarios 09 and 10. Outside a sandbox nothing fails.
  - **Same lines, second fault**: `python3 -B -` puts the working directory first on Python's import path. `read-board.sh` run from a folder holding a `math.py` imported that file instead of the standard one (reproduced, no sandbox needed). A user project with a `json.py` or `math.py` at its root breaks the scripts today.
- **Approach**: one change, three deliveries.
  1. No here-document and no here-string in any `skills/*/scripts/*.sh`. Here-strings become a pipe (`printf '%s\n' "$x" | grep`) or, where the reader sets a variable the script uses afterwards, a process substitution (`< <(printf '%s\n' "$x")`). Both passed from the denied directory; `printf '%s\n'` keeps the one trailing newline a here-string adds.
  2. The inline Python moves out of `lib.sh` and `read-board.sh` into `.py` files under `lanework/scripts/`, run by path with `-B`. Function bodies move byte for byte. The comment rule and the hidden-keys guard stop travelling as source in `LW_COMMENT_RULE` and `LW_HIDDEN_KEYS`; each is still defined in one place. The working directory is no longer on the import path. Each new file gets its row in `tests/scope.sh` and its line in `docs/scripts/lanework.md`.
  3. Smoke's static section fails on a here-document or here-string in a shipped `.sh` file, so one cannot come back.
  - Beats a guard at the top of `lib.sh` that probes and exits with a clear line: the guard closes the skipped checks, but the scripts still cannot run from a read-only directory (the agents in the kept runs retried the wrong fix), every here-document still drops and removes a `sh-thd-<n>` file in the user's working directory, and the import-path fault stays. 22 of the 29 sites are one-line swaps.
- **Not**: a `TMPDIR` export or a `cd` inside the scripts. Bash 3.2 never reads `TMPDIR` for this, and a `cd` breaks every relative path argument.
- **Not**: a line in the skills telling agents to call scripts by absolute path. It costs tokens on every load and holds only when followed.
- **Not**: folding the moved Python into `heal-board.py`. That file is a hand port kept side by side with the board's healer.
- **Not**: `tests/` (`scope.sh`, `smoke.sh` hold here-documents). They run in the repo, not for a user; the runner side is 940ea507.
- **Split and order**: one worker, one branch, two commits: the here-strings and the static check first, the Python move second. `lib.sh` is in both. Independent of 940ea507 (no shared file). User-facing fix: a `CHANGELOG.md` entry; a patch bump at the next release.
- **Tier**: sonnet
- **Review**: adversarial. `lib.sh` is under every board write, and the fault class is a check that silently stops running.
- **Verify**:
  - Fail-before: the static check finds 29 sites on main; after, none.
  - A new smoke case under `sandbox-exec` (a profile denying `/private/var/tmp`, `/tmp` outside the case's own dir, and the working directory): `read-board.sh`, `file-card.sh`, `post-comment.sh`, `move-card.sh` and `lease.sh stake` give the same exit code and stdout as from a writable directory, with no "here document" on stderr; `post-comment.sh` refuses the question-shaped body and writes nothing. Before the change this case fails. Where `sandbox-exec` cannot apply a profile (smoke already inside a sandbox), the case prints a skip note and the static check holds.
  - A smoke case from a working directory holding `math.py` and `json.py` that raise: `read-board.sh` and `file-card.sh --label` still pass. Fails before.
  - The full smoke run (`lib.sh` is a `full` row), with no existing case's expected output changed.
- **Open calls**: none
- **Back if**: a site cannot be replaced without changing a script's output or exit code; an existing smoke expectation has to change; process substitution fails in the sandbox case; the Python move needs an edit to `heal-board.py`; the `sandbox-exec` case cannot run on the GitHub runner.
