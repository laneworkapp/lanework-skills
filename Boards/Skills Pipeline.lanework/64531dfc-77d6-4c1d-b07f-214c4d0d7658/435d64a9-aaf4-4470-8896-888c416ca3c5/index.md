---
schema: 1
kind: card
title: "One strict format for a question with options, agreed with the app"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T00:33:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T00:41:55Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
waiting: {for: anyone, since: 2026-12-02T00:40:36Z, comment: 257fd2d4-635b-4ef6-8b69-7fbf1c373cb8}
---
Owner direction, 2026-12-02: the skills and the app agree one strict, documented format for a question with options, so that no malformed question lands on a board and the app never misses one. This card holds the format the two sessions agreed, as revised by the owner comments below (options go in the key, the narrative stays in the body). It replaces the looser rule that [Asks no longer need a leading handle once the app draws buttons without one](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/675df1a2-580f-4171-a744-262eca11d380) put on `main`, and absorbs [Every ask leads with a handle again: revert the handle-free default](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9809ff82-d5fb-4582-b517-3d0454b653a5).

## Why questions are missed today

The app decides whether a comment is a question, and what its options are, from how its body looks. A near miss is silently an ordinary comment: no buttons, nobody told.

## The format

**1. A question is declared in the comment frontmatter, options included.**

```yaml
ask:
  for: anyone
  options:
    - {label: Keep, text: "Leave the lane as it is"}
    - {label: Split, text: "Make two lanes"}
```

| field | rule |
|---|---|
| `for` | `anyone`, one handle, or a list of handles. Required |
| `options` | a list of `{label, text}`. Absent or empty means no options. Otherwise two or more; exactly one is a fault |
| `label` | an ASCII letter first, no colon, 24 characters or fewer. Unique within the list, ignoring case |
| `text` | one line, not empty. Inline Markdown allowed. A mention in it notifies nobody |

A comment is a question if and only if it has this key.

**2. The body is the question in plain prose. Nothing in it is parsed**, by the app or by the validator. The retired readings (`- Label: text` lines, the `Options:` line, the bare question mark) mean nothing in a declared question.

**3. The key wins, always.** When `ask` is present the old body readers are never consulted, even when the key is malformed. A malformed key draws a "malformed question" marker and no buttons. It never falls back to the body.

**4. A malformed key is a visible fault.**

- The schema carries what it can: required fields, the label pattern, non-empty text.
- A validator rule carries the rest: none or two-plus options, unique labels.
- `post-ask.sh` writes the key itself, option text always as a double-quoted string, so a colon, a hash or a quote cannot break it. A scripted question cannot land malformed.

**5. Skills lint only:** option-shaped lines left in the body of a declared question are a warning, since the body is prose. A comment with no key that looks like a question is a sweep report.

**6. Comments already on boards keep working.** The app keeps its two existing readers, frozen, for comments with no key.

**7. One spec, shared test cases.** The spec is `Schema/1/ASK.md` in the app repo. Beside it sits a set of whole comment files with one expected-results file: accept with `for`, question and options, or reject with a reason code from a fixed list. The skills copy the set into `tests/fixtures/` and both test suites run every case.

**8. The guide** teaches only this form. The paragraph that makes the handle optional goes.

## Facts checked in the app checkout (read only, at `004286e55`)

- **Unknown comment keys survive every app write** that was traced: reactions, body edits, restamps, trash moves and heals edit named keys and leave the rest byte for byte. The comment schema already allows extra keys.
- **`Schema/1/` is not copied to boards.** A board `.schema/` is written from a fixed list inside the app. `ASK.md` reaches boards only if the app adds it to that list; the test cases never do.
- **Not yet checked**, both need a test case before sign-off: that the validator script reads a list of maps in frontmatter, and that the app can write one (needed only for a composer control).

## Costs

- **Older app builds draw no buttons** for a question written this way. If the body opens with `@anyone`, they still list it as a question with no options. With no handle in the body they see an ordinary comment.
- **The app draws the option text itself.** Today the text sits in the body beside the buttons. This is new comment interface.
- **A raw-file reader** sees the options in the frontmatter, not under the question.

## Files under `skills/`

- `work/references/writing.md` (§ The ask) and `work/templates/ask.md`
- `work/scripts/post-ask.sh` (takes the options as input, writes `ask`)
- `work/scripts/lint-ask.sh` (checks the key; the body rules for options go; `--shape` goes)
- `work/scripts/lint-waiting-clears.sh`, `watch/scripts/arm-pass.sh`, `discovery/scripts/settle-question.sh` (a question is the key; the handle test stays for older comments)
- `work/references/sweep.md` (malformed and look-alike rows)
- `lanework/scripts/lib.sh` (the version gate moves to the guide version that carries this format)
- `discovery/` and `plan/` ask wording and the scripts that post questions

Also `tests/fixtures/` (the shared cases), `tests/smoke.sh`, `README.md`, `CHANGELOG.md`.

## Verified by

`tests/smoke.sh` runs every shared case through `lint-ask.sh` and asserts the expected result and reason code. On scratch boards: `post-ask.sh` writes a key the validator passes for option text holding a colon, a hash, quotes and a leading `@`; it refuses each reject case; the sweep reports a malformed key and a look-alike; below the gating guide version output is byte for byte the last release.

## Done when

- `Schema/1/ASK.md` and the shared cases exist in the app repo and the owner has signed the format off.
- Every question a skill script posts carries `ask` and passes the validator.
- No reject case can be posted by a skill script.
- Both test suites run the same cases.

## Waits on

The app side: its own card for the spec, the schema and validator rule, the option and marker interface, and the guide text. Nothing there is started.

## Open, for the owner

- **Questions typed by a person in the app composer.** See the ask on this card. Under this design a typed question gets buttons only if the composer writes the key.
- **The handle in the body.** `ask.for` now says who is asked. Either that alone satisfies "a handle is a required part of a question", or the body must still open with the same `@handle`. Recommended: `ask.for` is the authority, and skill scripts still open the body with the handle as a plain mention, so the mention notifies and older builds list the question. The app and validator do not compare the two; the skills lint does.
- **New app interface:** drawing option text, and the "malformed question" marker.
- **Release order.** 0.13.0 either waits for a guide version that carries the format, or ships first with the handle rule restored and the key in the release after.

## Recommendation

Sign the format off, then let the app card lead: spec, schema and cases first, skills build against them. Ship 0.13.0 first.
