---
schema: 1
kind: comment
created:  {at: 2026-12-05T18:22:43Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T18:22:43Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The rebase changes no patch, the map check holds on the rebased tree, and the workflow does what ruling A asked without touching the release path; 1 note.

- **Stance**: adversarial, trigger: concurrency (a machine-wide lock), and the scope map decides what gets tested from now on
- **Round**: lead-ruled re-check, the delta since `718de16e` only
- **Card**: [Stop running the full smoke suite on every card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661)
- **Branch**: `smoke-scope` at `6f77bde5`

**Blocking**: none.

**Notes**

1. `.github/workflows/smoke.yml:11 @ 6f77bde5` "group: smoke-${{ github.ref }}": the cancel applies to `main` too. While skill commits land on `main` faster than one hosted run (64 to 119 minutes, measured in the counsel record), each push cancels the run before it, and `main` gets no finished full run until the pushes stop. Each tip's run covers every commit under it, so nothing goes unchecked once the pushes stop, but a red can surface hours late on a busy day. The ruling's wording ("a newer push to a branch cancels that branch's older run") covers this. If the full run on `main` should always finish, `cancel-in-progress: ${{ github.event_name == 'pull_request' }}` keeps the cancel for pull requests only.

**Checked**: the delta alone, against [the fixer's evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661/074495b2-bcc5-4966-ac1b-a92fa61f2b82).

- **Rebase**: `git range-diff 4d9ca48d..718de16e 2a4e04b7..5ffe1660`: all 5 commits `=`, patches unchanged. Main's 11 fixes between the two bases add no script under `skills/` and no section (`SECTIONS` text identical at `4d9ca48d` and `2a4e04b7`); one new fixture directory sits under `tests/fixtures/migrate/*`, which has a row. None of the counsel record's back-if lines applies.
- **Map on the new tree**: `tests/scope.sh --check` at `6f77bde5` exits 0 (own run, throwaway clone).
- **Workflow against ruling A**: the YAML parses. Push to `main` or `stable` → `paths-ignore: ["Boards/**"]`, so a push that changes only boards runs nothing and any other file runs. `pull_request` has no filter, so pull requests still run. `concurrency` per `github.ref`: a branch's newer run cancels its older one, and a pull request (`refs/pull/<n>/merge`) never cancels a `main` run.
- **Release path**: `scripts/release.sh` runs `tests/smoke.sh` itself (line 48) and reads no CI run. It pushes `main` only when `HEAD` already equals `origin/main`, so no new `main` run starts. Its `stable` push is a separate ref and runs under the filter. Unaffected.
- **Own run**: `--only static,run_lock` at `6f77bde5` with the lock in my own temp dir: `smoke: 14 passed (sections: static, run_lock)`, reproduced.
- **Seen, unchanged**: the timed full run alone is still owed.
