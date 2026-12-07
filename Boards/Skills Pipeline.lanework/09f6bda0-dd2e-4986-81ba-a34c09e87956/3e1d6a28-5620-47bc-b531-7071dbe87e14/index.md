---
schema: 1
kind: card
title: "Cut the skill text: delete what scripts enforce, pin a guide floor, split, budget, then tighten"
order: 28672
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T12:35:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-07T15:56:19Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "fba9a872-a619-4f77-a44c-f3e1fbfb38ac"}
  until: 2026-12-06T23:07:47Z
---
The skill text an agent loads is 33,000 words across nine skills (`work` 10,060, `lanework` 7,325). Make it describe the wanted behavior in the most concise way, in structure and in copy style. Word count is a measure, not the target: no cut that removes copy with value. Owner's direction in chat, 2026-12-05.

**Rows 4 to 7 start after [the shared reader](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced) lands** (owner, 2026-12-07). The parked findings bar does not hold them.

## Work, in order

1. **Catalog the inefficiencies** across all nine skills: duplication, script internals narrated, history and provenance, a rule stated both ways, one thing in several representations, rare cases inline with the common path, overloaded sentences, text restating the in-board guide.
2. **Pilot on `work/references/writing.md`**: rewrite it against the catalog, for the owner to judge side by side.
3. **Apply skill by skill**, each rule in one place (one topic, one file).
4. **Script messages and checks** that let prose go: the three messages and the linted-only rules in the audit record.
5. **Pin a minimum guide version**, if ruled: branches for older boards go.
6. **Script headers → usage and exit codes.** `docs/scripts/` holds the long form.

## Gate

Smoke proves scripts, not that an agent still follows a shortened rule. A small set of scenario prompts, run on sonnet against the text before and after, gates each cut.

## Done when

- Every rule is stated once, in the file that owns it.
- Each skill's word count before and after is on this card, as a measure.
- Scenario runs show no rule lost.
- `tests/smoke.sh` green.

## Apply order

Steps 1 and 2 are done (catalogue and pilot, both on this card). Steps 3 to 6 land in this order, one landing commit per row:

| # | what | files | why here |
|---|---|---|---|
| 0 | Scenario set: about ten prompts, each testing one rule an agent must still follow. Run on sonnet against today's text as the baseline. | `tests/scenarios/` (new) | The gate has to exist before the first cut. |
| 1 | Guide floor 130: one refusal in `lib.sh` for a board whose guide is older or missing, naming heal and migrate as the way up. The version branches go (`guide_gate`, `cite_enabled`, `relations_enabled`, `ASK_KEY_ONLY_GUIDE`) with the text that describes them. | `lanework/scripts/lib.sh`, the scripts that call those, `lanework/references/writes.md`, `migrate`, `discovery`, `plan` | It deletes text the later rows would otherwise rewrite. `heal` and `migrate` keep reading older boards, since they are the way up. |
| 2 | `lanework` (7,379 words): `writes.md` loses the guide restatements and the `lib.sh` internals. Lease and Healing split into their own files. `format.md` and `reading.md` likewise. | `lanework/references/` | Every other skill cites it, so its file names settle first. |
| 3 | `work` (11,770): the 19 duplicated rules go to their owner files, and the references other than `writing.md` take the pilot style. | `work/references/`, `work/templates/` | Largest, and loaded most often. |
| 4 | `discovery` and `plan` (6,901): one neutral asking file and one neutral records file replace about eight restatements. | both skills | They share the files, so they land together. |
| 5 | `merge` and `migrate` (4,541): `rules.md` keeps the principle, what each report line means, the limits and the next step. The script spec moves to `docs/scripts/`. | both skills, `docs/scripts/` | |
| 6 | `watch`, `heal`, `import` (4,313). | those skills | |
| 7 | The three script messages and the linted-only rules from the audit, then script headers cut to usage and exit codes. | `skills/*/scripts/`, `docs/scripts/` | Last, because the prose they replace is settled by then. |

Each row: the catalogue's findings for its files, the six faults fixed in the row that owns the file, word counts before and after recorded here, the sections `tests/scope.sh` names passing, the scenario set rerun with no rule lost.

The catalogue: [the record on this card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14/0d5d8252-df7e-4565-8d1a-2bba644bf830).

## Decided

- **Style**: the pilot `work/references/writing.md` is the style for every skill file. ruled 2026-12-05: Apply.
- **Guide floor**: 130. Every older-board branch goes. ruled 2026-12-05: Guide 130.
  - The option read "Require the current guide". The app moved this board to guide 131 the same day, after the question was posted. The floor stays 130 in row 1, because the skills are stamped 130 and cannot require a guide they do not yet target. It rises to 131 with [the card that moves the skills to guide 131](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138), if the owner wants the floor to follow the stamp.
- **No word budget.** ruled 2026-12-05.

## Risks

- **A rule lost in a cut.** Smoke cannot see it. The scenario set is the only guard, and it covers about ten rules of several hundred. Each row's diff is also read against the catalogue's "kept on purpose" list.
- **The floor refuses boards that work today.** A board whose guide is below 130 gets a refusal from every writing script until an app build at 130 or later has opened it. In this repo the Skills Pipeline board is at 131, and the two discovery boards are at 107 and 118 on disk, so they would be refused until the app opens them. Users on an older app build are affected the same way, from the release that carries row 1.
- **Other cards edit the same files.** `lib.sh` and `writes.md` are touched by cards in flight. Each row rebases on what has landed and lands in one commit.
- **Citations break when files split.** `tests/check-refs.sh` catches a cited file that no longer exists. It does not catch a citation to a section that moved.
- **Release**: plugin users see none of this until a release. Row 1 is new behavior, so that release is a minor bump.

## Recommendation

Build, row by row in the order above. Row 0 first, and no cut lands before its baseline run.

## Not in scope

What agents write when using the skills (record and chat length): a separate card.
