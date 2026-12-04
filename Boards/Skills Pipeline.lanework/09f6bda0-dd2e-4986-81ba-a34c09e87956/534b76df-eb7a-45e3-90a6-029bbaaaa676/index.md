---
schema: 1
kind: card
title: "heal skips a lane whose title line has a trailing comment, without saying so"
order: 2048
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:59:32Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:29:31Z
---
This card makes the heal read a lane title that has a trailing YAML comment as YAML does, and makes the dry run name the lanes it leaves out.

## What is wrong

`Document.title()` in `skills/heal/scripts/heal-descriptors.py` returns the raw text after `title:`. So `title: "Proposed"   # gate` reads as `"Proposed"   # gate`, matches no row of the lane set, and the lane gets no change line and no skip line. The report looks complete with a lane missing. YAML, the app and the board's validator all read that title as `Proposed`. `Document.order()` has the same gap: `order: 3072 # x` reads as no order, and the lane sorts last in the report.

## Repro

On a pipeline board founded under `mktemp -d`, the Proposed lane's title line is set to `title: "Proposed"   # gate` and its body emptied. The board's validator passes it (0 failures). The dry run prints `lane set: pipeline` / `0 changes in 0 files`. With the comment taken off, it prints `lane Proposed: fill-body`.

## Proposal

- `title()`: a quoted value is the quoted string up to its closing quote, and anything after it is allowed only as blanks and a `#` comment. A plain value is cut at the first `#` that follows a blank, then trimmed. `order()` accepts a trailing `# comment` the same way.
- After the lane set is matched, the dry run prints one info line when the board has lanes outside the set: `lanes outside the set, left as written: <titles>`. One line rather than a skip line per lane, because lanes such as Rejected or Deferred are outside the set on purpose and are never touched (`skills/heal/references/descriptors.md` § Match). The line still shows any lane the heal did not recognise. It is not part of the digest.

## Files

- `skills/heal/scripts/heal-descriptors.py`: `Document.title()` and `Document.order()` drop a trailing comment. `find_changes` adds the info line.
- `skills/heal/references/descriptors.md` § Match: the `Lanes outside the set` bullet adds `the dry run names them on one line`.
- `tests/smoke.sh`: the cases below.

## Verification

- A founded pipeline board with `title: "Proposed"   # gate` and an empty body: the dry run has `lane Proposed: fill-body`. After `--apply`, the title line is byte-identical and the board validates.
- The same with a plain `title: Proposed # gate`, and with `order: 3072 # x`, which still sorts in place.
- A pipeline board with an extra lane `Rejected`: the dry run has `lanes outside the set, left as written: Rejected`, and that lane's file is unchanged after `--apply`.
- `tests/smoke.sh` passes.

## Done when

- A trailing YAML comment is not part of a lane title or order.
- A lane outside the matched set is named on the info line in every dry run.
- The smoke cases above pass.

## Risks

- A title holding ` #` as text must be quoted to keep it, and YAML reads it the same way, so the heal now agrees with the app.
- Boards with extra lanes get one more line in the report. That line is the point of this card.

## Recommendation

Build, in the same pass as [b0fea4ff](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68): both edit `find_changes` in `heal-descriptors.py` and the same smoke section.
