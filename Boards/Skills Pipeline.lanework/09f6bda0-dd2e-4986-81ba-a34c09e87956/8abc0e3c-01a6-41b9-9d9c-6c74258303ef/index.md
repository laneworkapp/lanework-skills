---
schema: 1
kind: card
title: "Say that a public project's own name still never goes into a researcher's query"
order: 21504
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T15:32:00Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:13:07Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:43:07Z
---
The researcher's privacy rule says in so many words that a protected name or identifier, such as a public project's own name, stays out of everything sent even when a public source turns it up.

## What is wrong

`skills/work/references/researcher.md` § Privacy allows "terms taken from the public sources the lookup itself turns up", then says "So never, for example: the name of the owner, the project, ...". A generic search can turn up the project's own public site or repo. Its name (or the owner's) then comes from a public source, so one line allows what the other forbids, and nothing says which wins. A next query carrying it would link the lookup to the project at the search provider.

## Proposal

- The never list's names, paths, hosts, emails, ids and secrets win over the public-source allowance, in every send. No new bullet.
- Card text and the project description are not in that set: the bullet's first sentence already limits them to what was read in the card, board or repo.
- Append to the bullet that starts "Nothing else read in the card, board or repo": "The listed names, paths, hosts, emails, ids and secrets stay out even when a public source the lookup turns up carries them."
- The project's own public page is therefore not opened either: § Privacy already covers a fetched URL. No extra sentence.
- The question as worded and the third-party names it is about are still sent, even where the card names them too. The new sentence limits only the third source.
- `plan` `tickets.md` and `discovery` `SKILL.md` cite the section and need no edit.

## Files

- `skills/work/references/researcher.md` § Privacy: the sentence above.
- `docs/skills/work.md` § Research: the sentence starting "Nothing else from your card, board or repo goes in" is followed by "Those names, and your paths, hosts, emails, ids and secrets, stay out even when a public page the lookup finds carries them."
- `README.md` § Sizes: the `researcher.md` row and both `work` totals, from `wc -w`, counted last.

One worker, one commit.

## Verification

Prose only, so fail-before and pass-after are replays read against the text:

1. A generic query turns up the project's public site, and the next query carries the project's name: passes today on the public-source line, breaks the rule after.
2. A follow-up built from a vendor page's own terms: allowed.
3. A question about a named service that the card also names: allowed.

Then: § Privacy read alone still names no record, stamp, thread or researcher; `tests/check-refs.sh` and `tests/check-sizes.sh` pass; the sections `tests/scope.sh main` names pass.

## Done when

- § Privacy and the user page both say the listed names, paths, hosts, emails, ids and secrets stay out even when a public source carries them.
- README § Sizes matches `wc -w`.
- The three replays and the checks above pass.

## Risks

- Text from the project's own public pages that is outside that set (a product tagline, say) is still allowed as a public-source term. Left as it is: the card is about names and identifiers.
- "card text" is on the never list, but the new sentence leaves it out, so a vendor's term that a card also quotes is not banned by it. Replay 2 still runs with such a term.
- This is an instruction to the agent, not a control that blocks a send.
- `README.md` is shared with other work in flight: recount sizes at landing.

Review: adversarial, since the diff edits the rule on what is sent to outside services. Tier: sonnet.

## Open calls

None.

## Recommendation

Build: one clause closes a two-way reading in the plugin's rule on what is sent.

## Source

A note from the second review of [A researcher role: a read-only agent that posts a sourced answer on the card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011).
