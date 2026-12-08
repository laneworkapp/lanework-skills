---
schema: 1
kind: card
title: "Write and read multi-part questions"
order: 3072
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "watch", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-07T11:58:49Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
waiting: {for: rzen, since: 2026-12-08T12:03:12Z, comment: 47ec91ae-e65b-47c3-bffe-51feb1805b1f}
modified: {at: 2026-12-08T12:03:14Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
An agent can post one question in several parts with `post-ask.sh`, and knows how to read a reply that answers some or all of the parts.

## What is wrong

- The app has been able to ask a question in parts since guide v132 (app commit `0d413ffae`). `post-ask.sh` cannot write one: `--part` exits 2 with "unknown argument", and `ask-key.py emit` writes `options` only.
- Checking already works. [The reader refresh](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/92a46d99-0ede-4f7a-9f4f-863156cea796) is on `main`, so `lint-ask.sh` passes a well-formed question in parts. The scripts already count a reply in parts as a human answer. On a scratch board, the thread reader and `lint-waiting-clears.sh` read `- Header colour: A: Keep the bar` as the owner's answer.
- The rule for agents is what is missing. `work/references/writing.md` § The ask and `watch/references/responding.md` describe only `<label>: <text>`. Nothing says that a part with no answer is still open. The app clears `waiting` on any reply, so a half-answered question loses its mark. No lint notices, because a human has replied.
- `writing.md` says `post-ask.sh` "refuses ... a second open ask on the card". It does not: on a scratch board, two `post-ask.sh` runs on one card both exit 0. The text it was cut from described the same-second refusal.

## Proposal

- **Writing**: `post-ask.sh --part "<title>"` starts a part, and the `--option` flags after it belong to that part. A question has one to four parts, and each part has two or more options. Mixing `--option` before the first `--part` with parts is a usage error. Recap goes last in the last part. The app lifts it out of that part and draws it once for the whole question, as its own tests do.
- **Gate**: open call 1. Under A, the gate's number is a bare number in `lib.sh`, beside `GUIDE_FLOOR`. Script headers and prose cite `lib.sh`, never the number, because smoke fails on a guide version anywhere under `skills/`.
- **Reading**, in `writing.md` § The ask, with `responding.md` linking to it:
  - A reply to a question in parts has one line per answered part: `- <title>: <label>: <text>`. Match each line to the question's titles, longest first.
  - Each answered part rules its open call. A part with no line stays open. Fold the answered parts, then set `waiting` again on the same ask. Do not post it again.
  - A later reply may answer a part again. The newest line for a part wins.
  - A Recap click posts `Recap: <text>` on its own, as it does today.
- **When to ask in parts**: open call 2.
- **Wording**: the wrong "second open ask" clause in `writing.md` is corrected to the same-second refusal.

## Files

| path | change |
|---|---|
| `skills/work/scripts/ask-key.py` | `emit --part`; with `--recap`, Recap last in the last part; `recap` checks the last part; header |
| `skills/work/scripts/post-ask.sh` | `--part` passed to `emit`; the gate (open call 1); header |
| `skills/lanework/scripts/lib.sh` | if open call 1 is A: the gate's number, bare, beside `GUIDE_FLOOR`, and a check beside `guide_floor`. Text elsewhere cites `lib.sh`, not the number |
| `skills/work/references/writing.md` | § The ask: the flag, the reply's shape, a part left open, the corrected clause. § When to ask: as open call 2 rules |
| `skills/watch/references/responding.md` | "a button click arrives as" also names the reply in parts, linking `writing.md` |
| `tests/smoke.sh` | the cases under Verification |
| `docs/scripts/work.md` | `post-ask.sh` and `ask-key.py emit` flags |
| `docs/skills/work.md` | its paragraph on asks, if the text there changes |
| `docs/skills/watch.md` | its line on a clicked option, if the text there changes |
| `README.md`, `CHANGELOG.md` | word counts where they change; entry at release |

## Verification

- **Fail-before**: on a scratch board whose guide reads v132, `post-ask.sh` with `--part "Colour" --option "A: x" --option "B: y"` exits 2.
- **Pass-after**, same board: two parts post with exit 0. The comment passes `lint-ask.sh` (`ask-key.py check`), Recap is the last option of the last part, and `waiting` names the ask. The board's validator still exits 0. It is no proof here: it does not read `parts`, and passes a part with one option that `ask-key.py check` refuses.
- **Refused, nothing written**, each with the spec's reason code or a usage line: five parts; a part with one option, in the first part and in the last part (one option plus the added Recap would make two, so the refusal comes before Recap is added, as for plain options); two titles that match ignoring case; `--option` before the first `--part`.
- **Gate (A)**: on a board whose guide reads v131, `--part` exits 1 and writes nothing. A question with plain options still posts.
- The sections `tests/scope.sh main` names pass.

## Done when

- `post-ask.sh` writes a question in parts that `lint-ask.sh` passes, with Recap last in the last part.
- Each refusal above has a smoke case, and none writes anything.
- `writing.md` says how to read a reply in parts and what to do with a part left open. `responding.md` links to it.

## Risks

- **No installed app draws parts yet.** The installed build's guide reads v131, and so does this board's. Nothing changes for the owner until a build at v132 or later opens a board.
- **[The .bin move](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0f1f231e-f445-4022-b1f8-22d9f7e8f4bb)** moves the skills' stamp to guide v137. This card lands after it. The reply's shape and the rule to write `parts` only from v132 on are text of a later guide than the skills' stamp today, and the skills carry no rule above their stamp ([3e1d6a28](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14), Decided: they "cannot require a guide they do not yet target").
- **[The shared reader](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced)** has no shared file left in its open parts. Its last step fails on a frontmatter key pattern outside its module. This card adds none: `ask-key.py` writes the key and `post-comment.sh` posts it. No release goes out before that step, so this card ships after it.
- **A half-answered question is caught only by the agent handling the reply.** No lint flags it. Accepted: a lint would have to match reply lines against titles, and the reply is read in that same pass.
- **Eighty words is tight for four parts.** The titles carry each call, and the body links the record.

## Open calls

1. **The gate.** A: refuse `--part` on a board whose guide reads below v132 (recommended). B: build only once the guide floor reaches v132.
2. **When to ask in parts.** The guide allows both. A: two to four open calls on one card go out as one question in parts, one comment and one Send, sharing one body of eighty words (recommended). B: one question per call, each with its own body and default, and parts only for calls that make sense only together.

## Recommendation

Build, sonnet, once both calls are ruled and after [the .bin move](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0f1f231e-f445-4022-b1f8-22d9f7e8f4bb) has moved the skills' stamp past v132, since the skills carry no rule above their stamp. It ships after the shared reader's last step.
