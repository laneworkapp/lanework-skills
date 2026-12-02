---
schema: 1
kind: card
title: "One strict format for a question with options, agreed with the app"
order: 3072
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T00:33:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T14:49:38Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-02T15:19:38Z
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

**2. The body is the question in plain prose, with no handle. Nothing in it is parsed**, by the app or by the validator. The app shows who is asked from `ask.for`. The retired readings (`- Label: text` lines, the `Options:` line, the bare question mark) mean nothing in a declared question.

**3. The key is the only reading.** The app drops both body readers (owner, 2026-12-02: no compatibility mode in the thread machinery). A malformed key draws a "malformed question" marker and no buttons.

**4. A malformed key is a visible fault.**

- The schema carries what it can: required fields, the label pattern, non-empty text.
- A validator rule carries the rest: none or two-plus options, unique labels.
- `lint-ask.sh` checks the key against every rule here before `post-ask.sh` writes anything, and `post-ask.sh` writes the key itself, option text always as a double-quoted string, so a colon, a hash or a quote cannot break it. A scripted question cannot land malformed.
- The sweep runs the same check over questions already on a board, so one written by hand is reported.

**5. Skills lint only:** option-shaped lines or an opening handle left in the body of a declared question are a warning, since the body is prose. A comment with no key that looks like a question is a sweep report.

**6. A migration converts old questions** (owner, 2026-12-02: a script in a new `migrate` skill, nothing in the app, not a heal rule). It is built on [A migrate skill that converts old questions to the ask key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cd96925a-3b2b-4594-a2ee-ff1be648e6a5) and is the last place the old body reading lives. For a comment with no key:

| the old comment | the migration |
|---|---|
| two or more options, under any of the old readings (a leading handle, a question mark on line 1, an `Options:` line) | writes `ask`; removes the option lines, the `Options:` line and the opening handles from the body |
| no options, line 1 opens with `@anyone` | writes `ask` with no options; removes the opening handle |
| no options, opens with a named handle, and a card `waiting` mark points at it | writes `ask` with no options |
| no options, opens with a named handle, nothing points at it | left alone, not reported: it is most likely an ordinary reply |
| exactly one option | treated as no options; the line stays in the body |
| two labels the same, ignoring case | left exactly as it is, reported as a skip for a hand fix |

`for` is every handle that opens line 1, `anyone` when there are none. Option text is kept as written, the label trimmed. Where removing the options leaves two blank lines together they become one; the rest of the body is byte for byte. No file is restamped, so a migrated comment does not show as edited. A second run changes nothing.

The `waiting` test reads the comment own card only, and `waiting` is cleared on answer, so it catches questions still pending when the migration runs. Answered ones of that shape stay as they are, which costs nothing.

Before-and-after cases to write with the app card: two or more options with a tail; the `Options:` form; the question-mark form with no handle; no options to `@anyone`; no options to a named handle, with and without a `waiting` mark pointing at it; one option; duplicate labels; a CRLF body; an already migrated comment.

A board with several clones should be migrated once and committed, since it rewrites every old question file. A board nobody has migrated shows no buttons on its old questions in the new app build; the skills sweep keeps the handle test for comments with no key, and writes only the new form.

**7. One spec, shared test cases.** The spec is `Schema/1/ASK.md` in the app repo. Beside it sits a set of whole comment files with one expected-results file: accept with `for`, question and options, or reject with a reason code from a fixed list. The skills copy the set into `tests/fixtures/` and both test suites run every case.

**8. The guide** teaches only this form. The paragraph that makes the handle optional goes.

## Facts checked in the app checkout (read only, at `004286e55`)

- **Unknown comment keys survive every app write** that was traced: reactions, body edits, restamps, trash moves and heals edit named keys and leave the rest byte for byte. The comment schema already allows extra keys.
- **`Schema/1/` is not copied to boards.** A board `.schema/` is written from a fixed list inside the app. `ASK.md` reaches boards only if the app adds it to that list; the test cases never do.
- **Not yet checked**, both need a test case before sign-off: that the validator script reads a list of maps in frontmatter, and that the app can write one (only a composer control needs the second).

## Costs

- **The app draws the option text itself.** Today the text sits in the body beside the buttons. This is new comment interface.
- **The migration rewrites old comment bodies.**
- **An old question with no options to a named person** that no `waiting` mark points at drops out of the question list. It never drew buttons.

Older app builds and raw-file readers are not counted (owner, 2026-12-02: still in beta, and no person is meant to read the raw file).

## Files under `skills/`

- `work/references/writing.md` (§ The ask) and `work/templates/ask.md`
- `work/scripts/post-ask.sh` (takes the options as input, writes `ask`)
- `work/scripts/lint-ask.sh` (checks the key; the body rules for options go; `--shape` goes)
- `work/scripts/lint-waiting-clears.sh`, `watch/scripts/arm-pass.sh`, `discovery/scripts/settle-question.sh` (a question is the key; on a board not yet migrated the handle test still applies)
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
- The migrate skill card is built and its script converts every old-style case.

## Waits on

The app side: its own card for the spec, the schema and validator rule, dropping the body readers, the option and marker interface, and the guide text. Nothing there is started.

## Rulings (owner, 2026-12-02)

- **No composer control.** A question typed in the app is a plain comment.
- **The key alone is the handle.** No handle in the body; the app shows `ask.for`.
- **The app handles a malformed question; the skills get a check** that stops one being written and reports one already on a board.
- **0.13.0 waits for this format.** The revert card is not needed.
- Older app builds and raw-file readers are not a concern. No compatibility mode in the app. The conversion is a skills script, nothing in the app.

## Recommendation

Approve. The build starts once the app card has written the spec and the shared cases, and a guide version carries the format. 0.13.0 is cut when this card and the migrate skill card are both merged.
