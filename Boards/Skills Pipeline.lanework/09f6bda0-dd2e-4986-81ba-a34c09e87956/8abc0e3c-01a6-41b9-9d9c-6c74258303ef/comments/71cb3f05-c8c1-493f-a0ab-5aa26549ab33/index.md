---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:32:30Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:32:30Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the protected names win over the public-source allowance, for the whole never list and every send; one clause in § Privacy, one in the user page.**

- **Approach**:
  - **Precedence, not a new rule.** `skills/work/references/researcher.md` § Privacy: the never line holds even when a public source the lookup turns up carries the item. Reason: the name in a query links the lookup to the project at the search provider, and the same gap lets out the owner's name.
  - **Whole list.** Owner, project, board, repo, people, paths, hosts, emails, ids. Not the project's name alone.
  - **Every send.** The section's first line already covers a fetched URL, so the project's own public page is not opened. No extra sentence for it.
  - **Extend the existing bullet.** No new bullet (repo rule: entries replace).
  - **User page follows.** `docs/skills/work.md` § Research, the "Nothing else" sentence, gains the same clause.
- **Not**:
  - A never list that beats all three sources. The question as worded and the third-party subject it names are still sent, even where the card names that subject (review round 1, note 1, on [f8ccf948](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011)).
  - Allowing a public project's name because it is public. That loosens the plugin's only rule on what is sent.
  - Edits to `plan/references/tickets.md` or `discovery/SKILL.md`. They cite the section and need none.
- **Split and order**: one worker, one commit. `README.md` § Sizes row for `researcher.md` and the `work` totals from `wc -w`, counted last. Depends on none of the five fixes in flight. `README.md` is the one shared file, so sizes are recounted at landing.
- **Tier**: sonnet
- **Review**: adversarial. Trigger: the diff edits the rule on what is sent to outside services (security).
- **Verify**:
  - `tests/check-refs.sh`, `tests/check-sizes.sh` and the sections `tests/scope.sh main` names.
  - Three replays against the new text. A generic query turns up the project's public site, and a next query with its name breaks the rule (it passes today). A follow-up built from a vendor page's own terms passes. A named service that the card also names passes.
  - § Privacy read alone still names no record, stamp, thread or researcher.
- **Open calls**: none
- **Back if**:
  - the clause cannot be worded without banning a third-party subject's name
  - another file restates the rule and disagrees with it
  - the wording has to say what happens to terms, other than the listed items, taken from the project's own public pages
