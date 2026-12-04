---
schema: 1
kind: card
title: "A failing migrate fixture prints a cat usage error instead of its diff on macOS"
order: 167936
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T12:00:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:14:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`tests/smoke.sh` prints a readable diff, not a `cat` usage error, when a migrate fixture fails, because it uses `cat -vet`, which BSD and GNU `cat` both take.

## What is wrong

`mg_check()` in the `migrate` section of `tests/smoke.sh` reports a mismatch with `diff <(cat -A "$c/after.md") <(cat -A ...) | head -20`. The scripts target macOS, where `cat` is the BSD one and has no `-A`. Measured on macOS: `cat -A file` prints `cat: illegal option -- A` and `usage: cat [-belnstuv] [file ...]`. A failing fixture therefore prints the usage text in place of the diff, so the person sees that a case failed and nothing about how.

Repro: `printf 'a\tb\n' > x; cat -A x` on macOS prints the usage error; `cat -vet x` prints `a^Ib$`.

It is the only `cat -A` under `tests/`, `skills/` and `scripts/` (grep). The other `cat` calls with a flag, `cat -v` and `cat -t`, are valid on BSD. The line is reached only on failure, so a green run never shows it.

## Proposal

- Replace both `cat -A` calls in `mg_check()` with `cat -vet`: `-e` and `-t` are in the BSD `cat` and in GNU `cat`, and together they show line ends as `$`, tabs as `^I` and control characters, as `-A` does.
- Add one permanent case in `sec_migrate`, after the migrated boards are checked, so the line is exercised on a green run: copy the migrated board to a scratch folder, change one case's comment file there, run `mg_check` on the copy with its output captured, and require exit 1, a `migrate case` line, a `$` line end in the diff and no `illegal option`. This supersedes the "throwaway copy of the fixtures" in the original verification, which cannot work: `FX` is fixed to the repo's `tests/fixtures/migrate`.

## Files

- `tests/smoke.sh`: the failure line in `mg_check()` (`cat -A` to `cat -vet`, twice); one new case with its `ok` line in `sec_migrate`, after the cases that use `mg_check`.

## Verification

`tests/smoke.sh --only migrate`.

- Fail before: add the new case first, with `cat -A` still in place; it fails because the output holds `illegal option` and no `$` line end.
- Pass after: the case passes with `cat -vet`.
- `grep -n 'cat -A' tests/smoke.sh` prints nothing.

## Done when

- A failing migrate fixture prints a diff with `$` line ends on macOS, with no `cat` usage text.
- No `cat -A` remains in `tests/smoke.sh`.
- The new case is part of a green `--only migrate` run.

## Risks

- `mg_check` writes its mismatch to stdout and returns 1; the new case must not let that return end the section. Run it as `mg_check ... || rc=$?` with the output captured.
- The scratch copy must live under the section's scratch dir (`$T/mg`), never beside the fixtures.

## Recommendation

Build, as the first step of the one pass that also builds [the joiner card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8) and the card folded into it, so their fail-before runs print a diff. It is a different file and a different label (`repo`), so it stays its own card.

## Source

A note from the review of [migrate turns some working questions into malformed ones](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c).
