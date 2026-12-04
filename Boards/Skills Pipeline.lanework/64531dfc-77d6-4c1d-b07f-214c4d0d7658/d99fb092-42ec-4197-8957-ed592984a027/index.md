---
schema: 1
kind: card
title: "A failing migrate fixture prints a cat usage error instead of its diff on macOS"
order: 17408
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T12:00:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:41:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T13:11:25Z
---
`tests/smoke.sh` prints a `cat` usage error instead of the diff when a migrate fixture fails, because `cat -A` is GNU-only.

## What is wrong

The migrate fixture loop in `tests/smoke.sh` reports a mismatch with `diff <(cat -A "$c/after.md") <(cat -A ...)`. The scripts target macOS, where `cat` is the BSD one and has no `-A`. A failing fixture therefore prints `cat: illegal option -- A` and its usage line in place of the diff, so the person sees that a case failed and nothing about how. This showed up in both fail-before runs of the migrate-check review.

It is the only `cat -A` in the file. The other `cat` calls with a flag, `cat -v` and `cat -t`, are valid on BSD. The line predates the migrate-check branch.

## Proposal

Replace both `cat -A` calls with `cat -vet`, which BSD and GNU `cat` both accept and which shows tabs, line ends and control characters the same way.

## Files

- `tests/smoke.sh`: the failure message in the migrate fixture loop, the one line that holds `cat -A`.

## Verification

Temporarily change one `after.md` in a throwaway copy of the fixtures and run `tests/smoke.sh --only migrate`. The output shows a diff with `$` line ends and no `cat` usage text. Restore the fixture. Then run `grep -n 'cat -A' tests/smoke.sh`: no match.

## Done when

- A failing migrate fixture prints a readable diff on macOS.
- No `cat -A` remains in `tests/smoke.sh`.

## Risks

- None known. The line runs only on failure, so a green smoke run does not exercise it.

## Source

A note from the review of [migrate turns some working questions into malformed ones](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c).
