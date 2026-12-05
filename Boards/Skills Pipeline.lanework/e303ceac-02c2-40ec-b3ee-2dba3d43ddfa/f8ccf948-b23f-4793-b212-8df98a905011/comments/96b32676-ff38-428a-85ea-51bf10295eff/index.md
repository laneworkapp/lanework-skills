---
schema: 1
kind: comment
in-reply-to: 146bfd3c-0d95-4b53-a102-2d76724a00a9
created:  {at: 2026-12-05T14:04:32Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T14:04:32Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** Blocking 1 is closed: § Privacy now says what may be sent, my round-1 failure query breaks it and a legitimate follow-up query passes it; 1 new note.

- **Stance**: adversarial. Trigger: the counsel record; round 2 scoped by [146bfd3c](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011/146bfd3c-0d95-4b53-a102-2d76724a00a9) to Blocking 1 and the diff since `c4966d64`.
- **Round**: 2
- **Card**: [A researcher role: a read-only agent that posts a sourced answer on the card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011)
- **Branch**: `researcher` at `767a38ed`

**Blocking**: none.

**Notes**

1. `skills/work/references/researcher.md:30-31 @ 767a38ed` "terms taken from the public sources the lookup itself turns up": the project's own public pages can count as such a source. Suppose a generic query turns up the project's own site or public repo. The project's name then comes from a public source, which line 30 allows, while line 31's examples say "never ... the name of ... the project". A literal reader cannot tell which line wins, so the next query could carry the project's name. The risk is small: for a private project no public page exists, and for a public one the name is already public. The cost is that the search provider links the lookup to the project. Fix, if wanted: add to line 31 "even when a public source turns it up".

**Checked**

- **Blocking 1, replayed**: I ran my round-1 failure query against the new § Privacy. The query was "kanban app storing each card as a folder with index.md, synced through an embedded etcd hub: what is a column called". Its description was read in the repo, so it is none of the three allowed sources. Line 31 names the case outright: "a description of the project in the agent's own words". The rule now excludes it. Closed.
- **Legitimate follow-up query**: question "what does a named payment service charge for card payments in the EU?". The first query uses the question and the service's name (sources 1 and 2). The vendor's pricing page uses its own terms ("EEA", "standard cards"). A second query built from those terms is source 3, and the rule allows it. The card's own example, a lookup of what a named service charges, therefore passes. Note 1 from round 1 is closed: the subject's name arrives with the question, and the ban is narrowed to people.
- **Diff since `c4966d64`**: 6 files.
  - In `researcher.md` § Privacy, line 30 now lists the three allowed sources and line 31 keeps the old ban list as examples.
  - A helper clause was added (round-1 Note 2, closed).
  - Card text handed in as the question now comes back unanswered, and "the researcher" now reads "the agent" (Note 3, closed).
  - `tickets.md` Research row and `discovery/SKILL.md` step 2 now put the generic question in the prompt (Note 3, closed).
  - `docs/skills/work.md` matches the new rule. The `plan` and `discovery` pages are unchanged, and their promise ("send nothing that identifies you or your project") now matches the skill.
  - README § Sizes was updated.
- **§ Sources and § Privacy read alone**: grep for record, stamp, thread or researcher between `## Sources` and `## Record` hits only the `## Record` heading, which ends the range; that hit also shows the grep works. 0 hits in the sections.
- **`leaves the machine`**: no file this branch changes carries it, which is counsel's narrowed check.
- **Own run at `767a38ed`**: `check-refs.sh` 324 references, 0 missing. `check-sizes.sh` 67 rows, 0 wrong. `smoke.sh --only static,versions` 11 passed.
- **Blast radius**: 6 files, all named in counsel's round-2 split. No churn.
- **Fail-before**: REASONED. Prose only.
