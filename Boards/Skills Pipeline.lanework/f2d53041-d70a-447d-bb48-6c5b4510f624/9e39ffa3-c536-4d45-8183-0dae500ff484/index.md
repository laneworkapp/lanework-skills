---
schema: 1
kind: card
title: "Shipped scripts skip checks or fail from a read-only working directory because they use here-documents and here-strings"
order: -102.39999999999998
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T15:31:08Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:32:26Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
A user whose agent works from a read-only folder under a sandbox gets scripts that fail with a wrong message, and some that write with a check skipped; after this card no shipped shell script uses a here-document or a here-string, and smoke refuses a new one.

## What is wrong

macOS `/bin/bash` 3.2 writes a here-document or here-string to a temp file in the first writable of `/var/tmp`, `/tmp`, then the working directory, and never reads `TMPDIR`. A session with the sandbox on, whose agent runs `cd <plugin folder>/skills && <skill>/scripts/x.sh` (the form the skills cite), has none of the three. Outside a sandbox nothing fails; from a writable directory every here-document still drops and removes an `sh-thd-<n>` file there. Reproduced on a throwaway board under `sandbox-exec` (the two temp folders and the working directory denied, `TMPDIR` writable).

- **Sites on main**: 29 in 15 of the 28 `skills/*/scripts/*.sh`. 7 here-documents (6 in `lib.sh`: the `COMMENT_RULE_PY` and `HIDDEN_KEYS_PY` definitions, `compact_fm`, `union_labels`, `union_lane_defaults`, `priorities_of`; 1 in `read-board.sh`), about 540 lines of Python. 22 here-strings in 14 files: 13 feed `grep` or `sed`, 9 feed `read` or a `while read` loop. The `.py` scripts hold none.
- **Fails with a wrong message**: the two definitions in `lib.sh` end `|| true`, so the error is swallowed and both variables stay unset. `read-board.sh` prints only the bash error; `file-card.sh` and `lease.sh stake` stop on `COMMENT_RULE_PY: unbound variable`; `start-card.sh` says "no working lane" on a board that has one (`working_lane`).
- **Writes with a check skipped**: `post-comment.sh` posts a body that opens with a handle and lists options, exit 0 (from a writable directory the same call is refused; the refusal sits behind a here-string). `move-card.sh` moves the card with its `DEPRECATED` note skipped, also behind a here-string. By reading, not run: `commit-board.sh` builds its `.DS_Store` and `comments/.draft` refusal list from a here-string followed by `|| true`, so the refusal is off in the same state.
- **Second fault, same lines**: `python3 -B -` puts the working directory first on Python's import path. `read-board.sh` run from a folder holding a `math.py` imports that file instead of the standard one (reproduces without a sandbox). A user project with a `json.py` or `math.py` at its root breaks the scripts today.
- **Who meets it**: the kept scenario runs on [940ea507](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/940ea507-ad74-4d34-9543-9a948c41602a) show agents doing exactly this in 11 of 25 runs of scenarios 09 and 10.

## Proposal

One change, two commits, one worker, adversarial review (`lib.sh` is under every board write, and the fault class is a check that silently stops running).

1. **Commit 1: the here-strings and the static check.** All 22 here-strings go. The rule for the swap, because the scripts run under `set -e` and `pipefail`:
   - a reader that stops early (`grep -q`, `grep -qxF`) or that sets a variable used afterwards (`read`, `while read`): process substitution, `< <(printf '%s\n' "$x")`, so an early close never reaches a pipeline's status and no loop runs in a subshell;
   - a reader that consumes everything (`grep`, `sed` printing): a pipe, `printf '%s\n' "$x" | grep ...`; `printf '%s\n'` keeps the one trailing newline a here-string adds.
   - `lease.sh`'s `read_claim /dev/stdin <<<"$t"` becomes `read_claim /dev/stdin < <(printf '%s\n' "$t")`.
   - Smoke's static section fails on a here-document or here-string in any `skills/*/scripts/*.sh`: non-comment lines, `<<<` or `<<` / `<<-` followed by an optional quote and a word that starts with a letter or `_`. The pattern must not hit the `<< 10` Perl shift inside `lib.sh`'s `perl` block or an arithmetic shift, and carries a sample of each form it hits and each it must not, as the section's other patterns do.
2. **Commit 2: the Python move.** The six inline programs leave `lib.sh` and `read-board.sh` for `.py` files in `lanework/scripts/`, run by path as `python3 -I -B <file>` (`-I` keeps both the working directory and the script's folder off the import path; the files `heal-board.py` and `sign-board.py` load by path already). Function bodies move byte for byte. The comment rule and the hidden-keys guard stop travelling as source in `LW_COMMENT_RULE` and `LW_HIDDEN_KEYS`: each becomes a file the programs read and `exec`, still defined once. Each new file gets a row in `tests/scope.sh` (the scripts that run it decide the row; one run by `lib.sh` is `full`) and a line in `docs/scripts/lanework.md`. The `scope.sh --check` and static syntax pass cover the new files.
3. **No change to** `heal-board.py` (a hand port kept beside the board's healer), `tests/` helpers (`scope.sh` and `smoke.sh` hold here-documents; they run in the repo, not for a user, and the runner side is [940ea507](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/940ea507-ad74-4d34-9543-9a948c41602a)), the skills' text, or any script's output or exit code.

Rejected, with the reasons on the thread: a guard at the top of `lib.sh` that probes and exits with a clear line (closes the skipped checks, but the scripts still cannot run from a read-only folder, each here-document still drops a temp file, the import-path fault stays); a `TMPDIR` export (bash 3.2 never reads it) or a `cd` inside the scripts (breaks relative path arguments); a line in the skills telling agents to use absolute paths (costs tokens on every load, holds only when followed).

## Files

- `skills/lanework/scripts/lib.sh`: 2 here-strings; 6 here-documents become file runs (commit 2).
- `skills/lanework/scripts/read-board.sh`: 1 here-document (commit 2).
- `skills/lanework/scripts/lease.sh`: 1 here-string.
- `skills/lanework/scripts/` new `.py` files: one per moved program (`compact_fm`, `union_labels`, `union_lane_defaults`, `priorities_of`, the `read-board.sh` pass) and the two exec'd fragments (comment rule, hidden-keys guard). Names for the worker to choose; none ends in `-board.py`.
- `skills/work/scripts/`: `commit-board.sh` (4), `file-card.sh`, `label-card.sh`, `lint-ask.sh` (2), `lint-waiting-clears.sh`, `move-card.sh`, `post-comment.sh`, `start-card.sh` (2).
- `skills/discovery/scripts/file-question.sh` (2), `skills/plan/scripts/claim-ticket.sh`, `skills/plan/scripts/resolve-ticket.sh` (2), `skills/watch/scripts/arm-pass.sh`: one swap each, as counted.
- `tests/smoke.sh`: the static check (commit 1); the new cases below.
- `tests/scope.sh`: a row per new `.py`. `docs/scripts/lanework.md`: a line per new `.py`, and the `lib.sh` and `read-board.sh` entries where they name the inline Python.
- `CHANGELOG.md`: one user-facing entry, shipped as a patch bump at the next release (the owner's call, `scripts/release.sh`).

## Verification

- **Fail-before**: the static check finds 29 sites on main; after, none.
- **Sandbox case** (a new smoke case, under `sandbox-exec` with a profile denying `/private/var/tmp`, `/tmp` outside the case's own folder, and the working directory): `read-board.sh`, `file-card.sh`, `post-comment.sh`, `move-card.sh` and `lease.sh stake` give the same exit code and stdout as from a writable directory, with no "here document" on stderr; `post-comment.sh` refuses the question-shaped body and writes nothing. Fails before. Where `sandbox-exec` cannot apply a profile (smoke already inside a sandbox), the case prints a skip note and the static check holds.
- **Import-path case**: from a folder holding a `math.py` and a `json.py` that raise, `read-board.sh` and `file-card.sh --label` still pass. Fails before.
- **Full smoke run** (`lib.sh` is a `full` row), with no existing case's expected output changed.
- `bash -n` on every touched script; a new `.py` is parsed by the static section.

## Done when

- `grep` for a here-document or here-string over `skills/*/scripts/*.sh` finds nothing, and smoke's static section fails when one is added.
- The two new cases pass after the change and fail before it.
- Every site's script gives the same stdout and exit code it did, and the full run is green with no expectation edited.
- Each new `.py` has a `tests/scope.sh` row and a `docs/scripts/lanework.md` line; `scope.sh --check` is clean.
- The `CHANGELOG.md` entry is written.

## Risks

- **Overlap on the moved text.** [db6a9f7a](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566), [aef56b99](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925), [3439b409](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1) and [8c554ecf](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c554ecf-b72b-449a-b7bb-5a7c94f97fcc) edit the comment rule, the hidden-keys guard or `compact_fm` inside `lib.sh`; [2f923020](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced), in Shaping, would replace the readers altogether. Commit 2 moves that text, so a card built first against `lib.sh` conflicts with it. Land this card's commit 2 before the others build, or have each rebase onto the moved files; the worker's landing note names whichever. Commit 1 touches single lines and conflicts with little.
- **Pipelines under `pipefail`**: a `printf | grep -q` can end 141 on a long input. The swap rule above avoids it; the reviewer checks every swapped site against it.
- **`read_claim /dev/stdin`** reads its input once; the worker confirms the process-substitution form behaves the same in `lease.sh`'s timer loop.
- **A stray `__pycache__`** under `skills/` fails the static section ([1b0ad039](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1b0ad039-9770-4a6e-975b-7b5b105f0011)): every run of the moved files uses `-B`.
- Back if: a site cannot be replaced without changing a script's output or exit code; an existing smoke expectation has to change; process substitution fails in the sandbox case; the Python move needs an edit to `heal-board.py`; the `sandbox-exec` case cannot run on the GitHub runner. Each sends the card back to the counsel.

## Open calls

None. Settled by the counsel record: take every here-document and here-string out, move the Python to files, refuse a new one in smoke, one worker and two commits, independent of [940ea507](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/940ea507-ad74-4d34-9543-9a948c41602a) (no shared file).

## Recommendation

Build, tier sonnet, adversarial review: a fault that makes checks silently stop running, fixed once and made unable to return.
