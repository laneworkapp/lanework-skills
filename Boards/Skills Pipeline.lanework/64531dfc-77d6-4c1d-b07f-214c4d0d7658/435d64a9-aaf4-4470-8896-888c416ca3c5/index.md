---
schema: 1
kind: card
title: "One strict format for a question with options, agreed with the app"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T00:33:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T01:20:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
waiting: {for: anyone, since: 2026-12-02T01:19:11Z, comment: 257fd2d4-635b-4ef6-8b69-7fbf1c373cb8}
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

**3. The key is the only reading.** The app drops both body readers (owner, 2026-12-02: no compatibility mode in the thread machinery). A malformed key draws a "malformed question" marker and no buttons.

**4. A malformed key is a visible fault.**

- The schema carries what it can: required fields, the label pattern, non-empty text.
- A validator rule carries the rest: none or two-plus options, unique labels.
- `post-ask.sh` writes the key itself, option text always as a double-quoted string, so a colon, a hash or a quote cannot break it. A scripted question cannot land malformed.

**5. Skills lint only:** option-shaped lines left in the body of a declared question are a warning, since the body is prose. A comment with no key that looks like a question is a sweep report.

**6. A heal rule migrates old questions** (rule H21, healer one version up). It is the last place the old body reading lives. For a comment with no key:

| the old comment | the heal |
|---|---|
| two or more options, under any of the old readings (a leading handle, a question mark on line 1, an `Options:` line) | writes `ask`; removes the option lines and the `Options:` line from the body |
| no options, line 1 opens with `@anyone` | writes `ask` with no options |
| no options, opens with a named handle, and a card `waiting` mark points at it | writes `ask` with no options |
| no options, opens with a named handle, nothing points at it | left alone, not reported: it is most likely an ordinary reply |
| exactly one option | treated as no options; the line stays in the body |
| two labels the same, ignoring case | left exactly as it is, reported as a skip for a hand fix |

`for` is every handle that opens line 1, `anyone` when there are none. Option text is kept as written, the label trimmed. Where removing the options leaves two blank lines together they become one; the rest of the body is byte for byte. No file is restamped, so a healed comment does not show as edited. A second run changes nothing.

The `waiting` test reads the comment own card only, and `waiting` is cleared on answer, so it catches questions still pending at heal time. Answered ones of that shape stay as they are, which costs nothing.

Before-and-after cases to write with the app card: two or more options with a tail; the `Options:` form; the question-mark form with no handle; no options to `@anyone`; no options to a named handle, with and without a `waiting` mark pointing at it; one option; duplicate labels; a CRLF body; an already healed comment.

The rule ships in the healer the app writes into each board and in its hand port, `lanework/scripts/heal-board.py`, with shared before-and-after cases. It must run when the app opens a board, or old questions show no buttons until someone runs the repair by hand. How it is triggered is an app design call. A board with several clones should be healed once and committed, since the heal rewrites every old question file.

**7. One spec, shared test cases.** The spec is `Schema/1/ASK.md` in the app repo. Beside it sits a set of whole comment files with one expected-results file: accept with `for`, question and options, or reject with a reason code from a fixed list. The skills copy the set into `tests/fixtures/` and both test suites run every case.

**8. The guide** teaches only this form. The paragraph that makes the handle optional goes.

## Facts checked in the app checkout (read only, at `004286e55`)

- **Unknown comment keys survive every app write** that was traced: reactions, body edits, restamps, trash moves and heals edit named keys and leave the rest byte for byte. The comment schema already allows extra keys.
- **`Schema/1/` is not copied to boards.** A board `.schema/` is written from a fixed list inside the app. `ASK.md` reaches boards only if the app adds it to that list; the test cases never do.
- **Not yet checked**, both need a test case before sign-off: that the validator script reads a list of maps in frontmatter, and that the app can write one (the heal and a composer control both need it). Also not traced: whether the catalog heal runs when a board opens, or only from the repair command.

## Costs

- **The app draws the option text itself.** Today the text sits in the body beside the buttons. This is new comment interface.
- **Healing rewrites old comment bodies**, the first heal rule to touch a body.
- **An old question with no options to a named person** that no `waiting` mark points at drops out of the question list. It never drew buttons.

Older app builds and raw-file readers are not counted (owner, 2026-12-02: still in beta, and no person is meant to read the raw file).

## Files under `skills/`

- `work/references/writing.md` (§ The ask) and `work/templates/ask.md`
- `work/scripts/post-ask.sh` (takes the options as input, writes `ask`)
- `work/scripts/lint-ask.sh` (checks the key; the body rules for options go; `--shape` goes)
- `work/scripts/lint-waiting-clears.sh`, `watch/scripts/arm-pass.sh`, `discovery/scripts/settle-question.sh` (a question is the key; on a board not yet healed the handle test still applies)
- `work/references/sweep.md` (malformed and look-alike rows)
- `lanework/scripts/heal-board.py` (the migration rule, healer version up by one)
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
- The healer and its port turn every old-style question in the shared cases into a valid key, and leave a healed board unchanged on a second run.

## Waits on

The app side: its own card for the spec, the schema and validator rule, the option and marker interface, and the guide text. Nothing there is started.

## Open, for the owner

- **Questions typed by a person in the app composer.** See the ask on this card. With the body readers gone, a typed question gets buttons only if the composer writes the key.
- **The handle in the body.** `ask.for` now says who is asked. Either that alone satisfies "a handle is a required part of a question", or the body must still open with the same `@handle`. Recommended: `ask.for` is the authority, and skill scripts still open the body with the handle as a plain mention, so the mention notifies. The app and validator do not compare the two; the skills lint does.
- **New app interface:** drawing option text, and the "malformed question" marker.
- **Release order.** 0.13.0 either waits for a guide version that carries the format, or ships first with the handle rule restored and the key in the release after.

## Recommendation

Sign the format off, then let the app card lead: spec, schema and cases first, skills build against them. Ship 0.13.0 first.
