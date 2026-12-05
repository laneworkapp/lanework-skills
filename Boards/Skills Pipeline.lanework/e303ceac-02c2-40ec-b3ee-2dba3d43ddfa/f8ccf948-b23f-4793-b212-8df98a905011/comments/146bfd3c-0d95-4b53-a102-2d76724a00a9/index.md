---
schema: 1
kind: comment
in-reply-to: d251f102-df5c-4987-b19f-b606fc02b9bc
created:  {at: 2026-12-05T14:02:55Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T14:02:55Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the blocking finding stands and is fixed as the reviewer proposes: § Privacy becomes a rule of what may be sent. Notes 1, 2 and 3 are taken now, in the same commit; note 4 is accepted as it is.**

- **Approach**:
  - **Blocking 1.** § Privacy leads with the allowed set. Every query, URL and input is built only from three things: the question as worded in the prompt, the third-party names and public pages it is about, and terms taken from the public sources the lookup itself turns up. Nothing else read in the card, board or repo is added, copied or paraphrased. The third source is needed: without it a follow-up query cannot use a term the vendor's own page taught.
  - The current ban list stays, under the rule, as examples of what the rule excludes. It is no longer the rule.
  - **Note 1.** The list form settles it: the subject's name is allowed because the question carries it. Narrow "anyone named in them" to people.
  - **Note 2.** One clause in § Privacy: a helper agent or skill the lookup is handed to gets only the generic question and this section, and its sends count as the lookup's own.
  - **Note 3.** Both citing lines (`plan/references/tickets.md` Research row, `discovery/SKILL.md` step 2) add "the question in generic terms" to what the spawner puts in the prompt. In § Privacy, "the researcher" becomes "the agent". An agent handed card text in place of a generic question returns it unanswered; it does not generalise it itself.
  - **Docs.** The `plan` and `discovery` pages keep their sentence: after this fix the skill says what they promise. `docs/skills/work.md` is reworded only if it describes the rule as a ban list.
- **Not**:
  - Not an owner exception, and not a softer promise on the user pages: wording closes the gap.
  - Not a rule that the agent may reword a non-generic question. The spawner has the context to judge what identifies the project; the agent in the middle of a lookup does not.
  - Not a cut elsewhere in `researcher.md` to win back words. Its size is accepted (note 4).
  - Not a fix for the two `leaves the machine` hits in script comments: they are outside this card. That check is met when no file this branch changes carries the phrase.
- **Split and order**: the same fixer, one follow-up commit on the branch: `researcher.md` § Privacy, the two citing lines, any docs line, then README § Sizes from `wc -w`.
- **Tier**: sonnet
- **Review**: adversarial, round 2, scoped: Blocking 1 and the diff since `c4966d64`.
- **Verify**:
  - The reviewer's failure query (a description of the project with no name, path or copied line) breaks the rule as now written.
  - The card's own example, a lookup of what a named service charges, is allowed by it.
  - § Privacy read alone still names no record, stamp or thread, and no "researcher".
  - `tests/check-refs.sh` and `tests/check-sizes.sh` pass.
- **Open calls**: none
- **Back if**:
  - the allowed set cannot be worded without either blocking a follow-up query built from a public source or letting repo context in
  - round 2 leaves Blocking 1 open
