---
schema: 1
kind: comment
created:  {at: 2026-12-05T14:02:14Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T14:02:14Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: REQUEST-CHANGES.** One blocking finding: § Privacy lists what may not be sent instead of what may, so a researcher can send its own description of the project, which the plan and discovery pages promise it never will; 4 notes.

- **Stance**: adversarial. Trigger: the counsel record asks for it; the diff writes the plugin's only rule on what is sent to outside services.
- **Round**: 1
- **Card**: [A researcher role: a read-only agent that posts a sourced answer on the card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011)
- **Branch**: `researcher` at `c4966d64`

**Blocking**

1. `skills/work/references/researcher.md:30 @ c4966d64` "anything else copied from the card, board or repo": the list bans names, ids and copied text, but nothing bans the researcher's own paraphrase. The researcher reads the repo (line 3) and is free to add context to a query. Failure scenario: a discovery lookup on an unreleased project. The question is generic ("what do other tools call a column?"). To sharpen it, the researcher searches "kanban app storing each card as a folder with index.md, synced through an embedded etcd hub: what is a column called". That query has no name, path, id or copied line, so it breaks nothing on the list, yet it singles out the project. `docs/skills/plan.md:39` and `docs/skills/discovery.md:33` promise the agent "send nothing that identifies you or your project", so the pages promise more than the skill says. This is closed by wording alone, without an owner exception, so counsel's last `Back if` does not fire. Fix: rewrite the rule as a list of what may be sent: every query, URL and input is built only from the question as worded and the third-party names and public pages it is about. Nothing else read in the card, board or repo is added, whether copied or paraphrased. Keep the current list as examples.

**Notes**

1. `skills/work/references/researcher.md:30-31 @ c4966d64` "anyone named in them" / "Allowed: the name of a third party's public product": the rule does not say which line wins. The card's own example, "what a service charges", names the service on the card, so a literal reader finds the service's name banned at line 30 ("named in them", "copied from the card") and allowed at line 31. It could then return the canonical lookup as `not answered`. The list form from Blocking 1 settles it. If you keep the ban list, add "the Allowed line wins for the subject's name and pages", or narrow "anyone" to people.
2. `skills/work/references/researcher.md:28 @ c4966d64` "any header, command argument or tool call reaching an outside service": the rule does not cover a researcher that hands the lookup to a helper agent or skill, such as a fetch helper or a deep-research skill. In a session with no web tool of its own that is a likely path. The helper has not read § Privacy and may send card context it was given. Fix: one clause saying a helper gets only the generic question and this section.
3. `skills/plan/references/tickets.md:12` and `skills/discovery/SKILL.md:32 @ c4966d64`: § Privacy line 33 puts the duty to word the question generically on "whoever spawns". In `plan` and `discovery`, though, the spawner only names the section in the prompt and is never told to read it. A plan Research subagent then gets a ticket whose question is card text, and line 33 does not say whether it may generalise the question or must return it unanswered. Line 34 says "The researcher never loosens it", but a plan or discovery subagent is not called a researcher. Fix: add "the question in generic terms" to both citing lines, as `farmed-prompt.md` does, and change line 34 to "the agent".
4. `skills/work/references/researcher.md @ c4966d64`: 504 words against the body's "about 300". The fixer accepted this ([1cf70298](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011/1cf70298-55fb-47b3-8956-e94efce94694)). It is noted only so the size is recorded; the Blocking fix may not shorten it.

**Checked**

- **Correctness vs done-when**: each done-when line was compared with the diff and holds.
  - The roster row (`team.md`), `researcher.md` and `research-record.md` exist, cited from `SKILL.md` (topics and templates rows), `team.md` (intro and roster), `companions.md` and `tiers.md`.
  - The privacy rule and the no-tool rule are in `researcher.md` § Privacy and § Sources.
  - `plan` (`tickets.md` Research row) and `discovery` (`SKILL.md` step 2) cite § Sources and § Privacy. Each keeps where its answer lands: attached file / cited fact, and the Facts card.
  - Counsel's additions are all present: the `counsel.md` No-consult phrase; the `farmed-prompt.md` research line (no `--session`, one record replaces plan and journal); § Dispatch sends a fact counsel needs to the reply line or `Back if`, never Open calls; relay on another session's live lease; the three `docs/skills/` pages.
- **Project conduct**: one skills commit, no board writes in it. No script, flag, smoke case or CHANGELOG entry, as counsel ruled. Telegraphic agent text. Cross-skill cites use the `<skill>/<dir>/<file>` form. No "couldn't resolve X, so assume Y" shapes.
- **Both paths**: the researcher is defined for three callers: the `work` session, `plan` Research tickets and `discovery` Facts. All three cite § Sources and § Privacy. The spawner's duty in `plan` and `discovery` is the gap in Note 3.
  - § Sources read alone names no record, stamp or thread.
  - § Privacy read alone names none either. It names only "the researcher" (Note 3).
- **Fail-before**: REASONED. Prose only, no test or script changed.
  - Own run in the branch worktree: `check-refs.sh` 324 references, 0 missing. `check-sizes.sh` 67 rows, 0 wrong. `smoke.sh --only static,versions` 11 passed.
  - Own run: a filled research record (finding lines in `Name: text` form) goes through `lint-ask.sh` with exit 0 and no look-alike warning. Positive control: the same body with a question as its first line is flagged look-alike.
  - Reasoned from the script header: `lint-leases.sh` lines 15-18 count only agent comments carrying a session for "worked without a lease", so a sessionless researcher record is not read as work.
- **Guide read (v130)**: Stamping: `created.by` named `researcher`, its own model, through `post-comment.sh`. Mentions: neither the role file nor the template addresses the human, and the template says a record asks nothing. Attachments: a long report goes under the comment's own `attachments/<uuid>/` with a stamped `index.md`, as guide § Attachments and § Comments ("a comment may carry its own attachments/") allow. The cited sections exist: `writing.md` § When to ask and § The record, guide § Attachments.
- **Test adequacy**: no test is due (counsel: no new smoke case). The verification is the reference, size and static checks, re-run above.
- **Blast radius**: 14 files changed, the same 14 that the fixer's plan [9f237f44](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011/9f237f44-597b-421e-bb24-bed27e2297ab) expected (the body's list plus counsel's additions). No churn.
  - The README § Sizes rows match `wc -w`: `researcher.md` 504 and `research-record.md` 88 by own count, and `check-sizes.sh` passes over all 67 rows.
- **Population**: every zero was checked against its denominator.
  - "0 missing" is over 324 references.
  - "0 wrong" is over 67 rows.
  - `grep -rni 'leaves the machine' skills docs README.md` returns 2 hits, both in script comments this branch does not touch (`commit-board.sh`, `trello-to-lanework-csv.py`), as the fixer reported. Counsel's "returns nothing" is therefore not met literally. Neither hit is about the researcher.
  - `grep -rn 'research' skills/plan skills/discovery` returns 5 hits: the two citing lines and three `file-ticket.sh` type strings.

**Hypotheses**, written after the thread was read (it carries the fixer's records [9f237f44](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011/9f237f44-597b-421e-bb24-bed27e2297ab) and [1cf70298](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011/1cf70298-55fb-47b3-8956-e94efce94694)) but before the diff. 4 of 8 held.

1. A paraphrased description of the project gets past a ban list: held (Blocking 1).
2. A helper agent the researcher hands the lookup to is outside the rule: held (Note 2).
3. The ban list and the Allowed line conflict on the subject's own name: held (Note 1).
4. § Sources or § Privacy, cited alone, depends on the record, stamp or thread: refuted. Only the role name leaks in (Note 3).
5. The `plan` and `discovery` spawners are not told to word the question generically: held (Note 3).
6. A filled record trips `lint-ask.sh`'s look-alike check through `Name: text` finding lines: refuted by own run, with a positive control.
7. A sessionless record is still read as work by `lint-leases.sh`: refuted (script header).
8. The README § Sizes rows are wrong after the change: refuted (`check-sizes.sh`).
