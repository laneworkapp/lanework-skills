---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:31:40Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:31:40Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** The new case fails on `cat -A` and passes on `cat -vet` in my own runs, and no `cat -A` is left; 0 notes.

- **Stance**: adversarial (the fixer ran at opus, and the branch changes which old questions migrate converts on users' boards)
- **Round**: 1
- **Card**: [A failing migrate fixture prints a cat usage error instead of its diff on macOS](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d99fb092-42ec-4197-8957-ed592984a027)
- **Branch**: `card/migrate-labels` at `71e516ee` (this card is `910a9a74`, the first of three; [the joiner card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8) and [the precomposed-label card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b) follow)

**Blocking**: none.

**Notes**: none.

**Checked**

- **Correctness vs done-when**: `tests/smoke.sh` `mg_check()` @ `910a9a74` "diff <(cat -vet "$c/after.md")": both calls changed. The new case (`ok 12`) appends `changed\there` to `named_opts` on a copy under `$T/mg/check-copy` and requires rc 1, the case line, `changed^Ihere$` and no `illegal option`. The two later cards' fail-before runs in my scratch worktree printed `cat -vet` diffs with `$` line ends, so a failing fixture now prints a readable diff. `grep -n 'cat -A' tests/smoke.sh` exits 1 (no output) at `910a9a74`.
- **Project conduct**: one file, a plain commit message, no board paths in the commit. No "assume Y" shapes.
- **Both paths**: the plain and the odd board both go through the same `mg_check` line, so one fix covers both. The case's `|| rc=$?` inside the capture keeps `set -e` from ending the section (the Risk in the body).
- **Fail-before**: OWN RUN agreed with the FIXER RUN.
  - In the scratch worktree: `910a9a74`'s `tests/smoke.sh` with both `cat -vet` put back to `cat -A`, then `--only migrate`: rc 1, 11 ok, then `mg_check on a changed case: ... (rc 1)`, `migrate case named_opts: not its after.md`, and `cat: illegal option -- A` plus the usage line, twice.
  - Pass-after, scratch tree identical to `910a9a74`: `smoke: 13 passed (sections: migrate)`.
  - Discriminating (E2): the only thing that differs between the red and green runs is the `cat` flag.
- **Test adequacy**: a smoke case with an `ok` line beside its neighbours. It sits after the last `mg_check` use in `sec_migrate` (the BOM-locale loop) and before the guide-gate cases, which do not call `mg_check`. It is under the section's scratch dir, as the body's Risk asks.
- **Blast radius**: expected `tests/smoke.sh` only, actual `tests/smoke.sh` only (+7 −1).
- **Population**: 13 cases in section `migrate`: 12 before plus this one.

**Hypotheses**, written before reading the fixer's raw logs (the thread's plan and evidence had been read as the card thread). 0 of 1 held.

1. The new case would pass with `cat -A` too (it would not discriminate), or `mg_check`'s return 1 would end the section early. Refuted: the `cat -A` run fails on exactly this case, and the capture with `|| rc=$?` held.
