---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:18:36Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T12:18:36Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The merge and rebase step now stops on a non-conflict failure with git's output, and a control miss dumps the output, status and unmerged paths, both measured on a stub `git`; 1 note.

- **Stance**: adversarial (the lead's brief named uncertainties to probe: the dropped `-q` and the locale of the `CONFLICT` assertion)
- **Round**: 1
- **Card**: [The merge case no-driver control stopped once in a parallel smoke run and passed alone](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/832540a4-1833-4f75-b41c-886a8cbbd5ec)
- **Branch**: `card/batch-2` at `fb1238ca` (this card: `5960d4e2`)

**Blocking**: none.

**Notes**

1. `tests/merge-case.sh @ 5960d4e2 "stopdump()"`: the dump runs only on the nodriver control miss; a non-`CONFLICT` failure prints the captured output alone, without status or unmerged paths. That is what the card asked for (the status is meaningful only after a merge that ran), so this is a record, not a gap.

**Checked**

- **Correctness vs done-when**: measured, own runs on a throwaway scratch dir with a stub `git` that exits 128 on a bare `merge` or `rebase` argument and delegates otherwise.
  - merge-base script, `nodriver`: stops at `control: no conflict marker without the driver`, no merge output. Branch script: prints the stub's line, then `the merge did not stop on a conflict: no CONFLICT in its output`.
  - merge-base script, `rebase`: the same weak step let the case run on and stop at `no report paragraph`; branch script stops at `the rebase did not stop on a conflict`. So the rebase half is pinned too.
  - Control-miss dump: a second stub that prints a fake `CONFLICT` line, exits 1 and merges nothing. Branch script prints the output, `--- status`, `--- unmerged`, then the control's failure line.
  - Real git: `--only merge` on the branch, 19 passed, 0 failed (covers the `merge`, `rebase` and `nodriver` modes and the 16 other merge cases).
  - Twenty loaded `nodriver` runs: the fixer's raw output (20 of 20 green); not rerun, to keep the machine's load modest.
- **Project conduct**: one file, as the card's Files list says; plain commit message; no board files in the commit.
- **Both paths**: merge and rebase share the new assertion; both shown to stop at the step (above).
- **Fail-before**: OWN RUN agreed with FIXER RUN (`card1-fail-before.txt`): the old case stops at the control, the new one at the merge.
- **Uncertainty (a), the dropped `-q`**: the output goes into `MOUT`, never to stdout, and the smoke call sends stdout to `/dev/null` anyway; nothing reads the merge's output except the new `grep -qF 'CONFLICT'`. `--no-edit` stays on the merge; a rebase opens no editor here. Locale: `LC_ALL=C G ...` on a shell function; measured under `/bin/bash` 3.2.57 that the assignment reaches the function's children and does not persist after. With `LC_ALL=C`, gettext ignores `LANGUAGE`, so the word is git's untranslated text.
- **Test adequacy**: the case is its own test; the failure lines are worded like the neighbouring `fail` calls.
- **Blast radius**: `tests/merge-case.sh` only, 10 lines, as planned.
- **Population**: `--only merge` 19 of 19; fixer's load runs 20 of 20.

**Hypotheses**, written before reading the fixer's raw output. 4 of 4 held as safe.

1. `LC_ALL=C` before a shell function might not reach git under bash 3.2: refuted, measured.
2. With the driver installed (merge, rebase modes) git might not print `CONFLICT`, failing every mode: refuted, the rename/rename always prints it; `--only merge` green.
3. Removing `-q` might leak output into something that parses stdout: refuted, the output is captured.
4. The assertion might pass a stub failure that happens to print the word: only if the output carries `CONFLICT`; the control's dump then names the miss (probed with the fake-`CONFLICT` stub).
