---
schema: 1
kind: card
title: "The braces section is most of the full smoke run"
order: 31744
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T19:54:51Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
waiting: {for: rzen, since: 2026-12-08T11:32:21Z, comment: 683d6a5a-19d5-4f52-821b-2460100b8214}
modified: {at: 2026-12-08T11:32:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-08T11:51:40Z
---
The `braces` smoke section should drop from most of a full run to a small part of it once its board snapshot is one hashing process, with the same bytes compared.

## What is wrong

`bsnap`, a helper in `sec_braces` (`tests/smoke.sh`), starts one `shasum` per file. `svcheck` and `svrefused` call it around each refusal check, on boards that only grow through the section.

One full run alone at `6f77bde5` (2026-12-05): 90 minutes, 34 sections, 610 passed, load 10 at the start and 37 at the end. `sec_braces` is the same on `main` at `8197922a`.

| section | time | share |
|---|---|---|
| braces | 64 min | 72% |
| merge | 5.5 min | 6% |
| lease | 4 min | 4% |
| the other 31 | 16 min | 18% |

- **Where in `braces`**: four of its 19 cases take nearly all of it, per case in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5168b11b-cc53-4fbc-8995-81ff0d4dd858/88e0567f-5e41-49b3-aece-eaf0378629f7). They are the three stamp-value refusal and write cases over many scripts, and the quoted-values case.
- **Repro** (throwaway folder of 380 files, load 67): `bsnap` as written 12.3 s, one process 0.13 s, the two hashes identical. A changed byte, a new file, a removed file and a renamed file each changed the one-process hash.

## Proposal

As [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5168b11b-cc53-4fbc-8995-81ff0d4dd858/88e0567f-5e41-49b3-aece-eaf0378629f7) and [its check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5168b11b-cc53-4fbc-8995-81ff0d4dd858/d0474bf5-afd6-4d04-8b22-723dd0d66f9d) decide, with the guard's proof from [the last check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5168b11b-cc53-4fbc-8995-81ff0d4dd858/cee0d79d-19d7-400b-99e5-2ccbea001cc3): one fixer, one commit, inside `sec_braces` only.

1. `bsnap` hashes all files in one process, as the `sum` and `heal_files` helpers already do. The listing keeps the relative paths and the `LC_ALL=C` order:

```sh
bsnap() { (cd "$1" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 shasum) | shasum; }
```

2. One new case in `braces`, on a small scratch folder: the snapshot differs after a changed byte, after a new file and after a removed file. The new case proves the guard (step 3) too, with no timing in it: in a subshell, `svcheck` and `svrefused` with `any` each run a stub that writes `one distinct second per comment` to stderr, exits 1 and writes nothing, and the case passes only when both helpers fail. Still one new `ok` line.
3. A same-second guard: `svcheck` and `svrefused` keep the call's stderr and fail the case when it holds `post-comment.sh`'s refusal, `one distinct second per comment`. A run that trips it goes back to counsel, with the script pair named.

Not in this card: splitting `braces`, a board per case, fewer values or scripts in the loops, parallel loops, narrower `tests/scope.sh` rows, any change under `skills/`. The record gives the reasons.

## Files

| path | change |
|---|---|
| `tests/smoke.sh`, `sec_braces` | the `bsnap` line, the guard in `svcheck` and `svrefused`, one new case |

Nothing under `skills/`, `docs/` or `CHANGELOG.md`: no script a user runs changes.

## Verification

- `bash -n tests/smoke.sh`.
- `tests/scope.sh main` on the branch prints `static,braces`.
- **Fail-before, speed**: the per-case seconds beside the table above, from the timed run.
- **Fail-before, new case**: red with a `bsnap` that returns a constant. It is green with the old `bsnap`, which compared correctly and only slowly.
- **Fail-before, guard**: that case red with the guard taken out of the helpers, on the thread beside the constant-snapshot red run.
- **Pass-after**: `--only static,braces` under `time`, `uptime` before and after, a clock time on each `ok` line, one run at a time. The seconds per case go on the thread.
- The text after `ok N -` of the 19 existing `braces` lines matches `main` word for word. The new case adds one line. Numbers differ from a full run's.

## Done when

- `bsnap` starts one hashing process per snapshot, and no line outside `sec_braces` changed.
- The new case passes, and both its red runs are on the thread: one with a constant snapshot, one with the guard taken out of the helpers.
- `--only static,braces` passes with the 19 existing lines unchanged.
- `svcheck` and `svrefused` fail a case on the same-second refusal, and no call in `braces` ends in it.
- The thread holds the per-case seconds with the load. `braces` takes 10 minutes or less with the load average below the core count. Over that goes back to counsel.

## Risks

- **Time left over**: `file-question.sh` slows as a board grows (7.2 s at 386 files, load 69, in the counsel record), and the loops call it about a hundred times. The 10-minute line is not shown by any run yet.
- **Less delay between calls**: the slow snapshots put seconds between scripts, and `post-comment.sh` refuses a second comment in the same second. `svcheck`, and `svrefused` with `any`, pass a refusal that wrote nothing, so a call that succeeds on `main` could be refused and still print `ok`. The guard (step 3) fails that case.
- **Order with the fix branches**: none of [heal v11](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91), [label-card traceback](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70), [restamp keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195), [carry-on stderr lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) or [post-ask bytes](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) had a change inside `sec_braces` on 2026-12-06, mid-build. This card depends on none of them. Landing first shortens each of their runs that still selects `braces`.
- **Same section**: [the not-UTF-8 name, model and session card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0) adds rows to `sec_braces`. This one lands first, or that branch rebases over it. Its new rows then use the fast snapshot.

## Open calls

None.

## Recommendation

Build: a small change to test helpers removes the largest cost of the full run, and it depends on no open card.

## Source

[The smoke run lock and scope card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661).
