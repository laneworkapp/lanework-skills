---
schema: 1
kind: card
title: "Smoke fails commit_board when started under nohup"
order: 3072
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T08:39:13Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:39:13Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The smoke commit_board section fails whenever the run starts with SIGHUP ignored, as `nohup` does.** The HUP-forwarding case in `tests/smoke.sh` resets only INT for the wrapped run (`$SIG{INT} = "DEFAULT"`), so a HUP the run inherited as ignored stays ignored in the push, its hook and its `sleep`; the forwarded HUP ends nothing, the 30 s alarm fires, and the section fails with "HUP to the push wrapper did not end the run".

## What is wrong

Found when two full runs of a landing branch, started under `nohup`, failed at the same case while the same code passed from a shell with HUP at its default. `origin/main` fails the same way under `nohup` and passes with HUP reset, so no script is at fault: `commit-board.sh` is right for every real launch, and only the harness depends on how it was started.

## Done when

- The case resets HUP as well as INT for the wrapped run, or smoke resets HUP once at start-up.
- A smoke case, or a documented run line, shows a run started under `nohup` passes `commit_board`.
