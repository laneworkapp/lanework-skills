---
schema: 1
kind: comment
created:  {at: 2026-12-05T17:05:36Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T17:05:36Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: REQUEST-CHANGES.** Two blocking findings: `tests/scope.sh` names too few sections for files a script or a test helper reads, and a waiter with another `TZ` takes over a live holder's lock; 3 notes.

- **Stance**: adversarial, trigger: concurrency (a machine-wide lock), and the scope map decides what gets tested from now on
- **Round**: 1
- **Card**: [Stop running the full smoke suite on every card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661)
- **Branch**: `smoke-scope` at `cc9910f9`

**Blocking**

1. `tests/scope.sh:141 @ cc9910f9` "for h in helpers" and `:157 @ cc9910f9` "names = {}": the map check follows only a section's own text and script-to-script names. A file a script reads (a template), or a script a test helper runs (`tests/import-case.py`), falls to a narrow row or to `skills/*/templates/* -`, and the check never sees the gap. Measured: a commit renaming the `Working` lane in `skills/plan/templates/lanes.md` → `tests/scope.sh` prints `static`. `--only static,plan` on that commit: `static` passes, then `plan` fails with `claim-ticket.sh: no Working lane on ... Plan.lanework`. More instances, scope output measured on one-line commits: `skills/plan/templates/board.md` → `static` (read by `found-plan-board.sh`); `skills/discovery/templates/{board,lanes}.md` → `static,label_kinds`, `discovery` not named (read by `found-discovery-board.sh`); `skills/import/scripts/trello-to-lanework-csv.py` → `static,usage_guard,signature`, `import` not named (the only section that checks its CSV byte for byte, through `import-case.py`); `skills/lanework/templates/label-kinds.md` → no `heal_board` (`heal-board.py` `KIND_CATALOG`); `skills/lanework/references/board-kinds.md` → no `arm_pass`/`watch` (`arm-pass.sh` `KINDS`); `skills/lanework/templates/design-loop-lanes.md` → no `heal_descriptors` (`heal-descriptors.py` reads it). Fix: extend the check so a script's row passes its sections to the non-script files its code names (`templates/…`, `references/…`, `../templates/x.md`), and a `tests/` helper's row passes its sections to the skill files it loads; then fix the rows it reports, and add a `static` case for one of them.
2. `tests/smoke.sh:7271 @ cc9910f9` "env=dict(os.environ, LC_ALL=\"C\")": `ps -o lstart` prints the start time in the caller's `TZ`, and liveness compares it to the string the holder wrote in its own `TZ`. Measured with the branch's `lock_op` text: a live holder taken under `TZ=America/Los_Angeles`; a waiter in the same zone gets `held by pid …` (exit 10); a waiter under `TZ=UTC` gets `its holder, pid …, is a new process (pid reused): taken over` (exit 0). So `TZ=UTC tests/smoke.sh --only lease` started during a full run runs alongside it, the failure the lock exists to stop. Fix: pin the zone in the `ps` env (`TZ="UTC0"` beside `LC_ALL`), and add a case in `run_lock`: a holder taken under one zone, a run under another waits.

**Notes**

1. `tests/smoke.sh:385 @ cc9910f9` "script|$mcw": the `static` scope case reads its expected list from `move-card.sh`'s own row, so it checks only that a row is applied, never that the row is right. The done-when sample has the same limit: a branch's new `ok` lines sit in the section its hunk touched, so 14/14 inside the named set holds by construction. Neither would have caught blocking 1.
2. `tests/smoke.sh:7309 @ cc9910f9` "10|11) [ \"$out\" = \"$said\" ]": a holder that is alive but stopped (Ctrl-Z, a hung section waiting on a lease timer) holds every other run indefinitely, and the waiter's line looks the same as a normal wait. No wait limit is the counsel ruling. A hint in the wait line (the holder's elapsed time, `kill <pid>` if stuck) would make the stuck case visible.
3. `tests/smoke.sh:7285 @ cc9910f9` "if not me: print(\"pid %s is not running\"": `ps` that cannot see a process (a sandboxed session) stops the run with `cannot take the run lock`, and the same blindness toward the holder reads as `gone` and takes it over. Not reproduced here. One line in the lock comment would cover it.

**Checked**: all nine items walked, 4 depart from a clean pass. [The walk](attachments/5963cd13-ba60-4c56-b9f0-a150781e8d61/blob.md).

- **Own run**: `--only run_lock` at `cc9910f9` under an override lock: `smoke: 5 passed (sections: run_lock)`, reproduced [the built record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661/c554c3dd-0090-4641-95ba-bc95c0abc362) for that section. `--only static,plan` on a throwaway clone with one template commit: `static` 8 ok, `plan` red (blocking 1).
- **Fail-before**: FIXER RUN checked, not reproduced: my run of two concurrent merge-base runs was denied by the permission classifier (one smoke run at a time), and I did not work around it. REASONED: the merge-base runner has no lock code.
- **Correctness vs done-when**: done-when's scope line met as worded, but it cannot discriminate (note 1); the timed full run alone is still owed, as the counsel record allows.
- **Seen, unchanged**: `.github/workflows/smoke.yml` untouched; [the open call](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661/32ae4868-dcaa-4132-b811-6cbcd3f09e9b) is unanswered.
- **Hypotheses**: 5 of 10 held.
