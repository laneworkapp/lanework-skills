---
schema: 1
kind: card
title: "One strict format for a question with options, agreed with the app"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T00:33:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T00:38:27Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
waiting: {for: anyone, since: 2026-12-02T00:38:27Z, comment: 257fd2d4-635b-4ef6-8b69-7fbf1c373cb8}
---
Owner direction, 2026-12-02: the skills and the app agree one strict, documented format for a question with options, so that no malformed question lands on a board and the app never misses one. This card holds the format the two sessions agreed. It replaces the looser rule that [Asks no longer need a leading handle once the app draws buttons without one](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/675df1a2-580f-4171-a744-262eca11d380) put on `main`, and absorbs [Every ask leads with a handle again: revert the handle-free default](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9809ff82-d5fb-4582-b517-3d0454b653a5).

## Why questions are missed today

The app decides whether a comment is a question from how its body looks. A near miss is silently an ordinary comment: no buttons, nobody told. Loosening the rule added guesses and could not remove the silent miss.

## The format

**1. A question is declared.** The comment frontmatter carries one key:

```yaml
ask: {for: anyone}
```

`for` is `anyone`, one handle, or a list of handles. A comment is a question if and only if it has this key.

**2. A declared question has one body grammar.**

| line | rule |
|---|---|
| 1 | opens with the handle or handles named in `ask.for`, each as `@handle`, then the question. Handles compare by the app canonical fold, in any order |
| 2 | blank |
| 3 onward | the option block: the unbroken run of option lines. None, or two or more. Exactly one is a fault |
| after the block | one blank line, then free text. Nothing here is parsed. An option-shaped line here is a fault |

An option line is exactly `- <Label>: <text>`, starting in column 0, on one physical line. Label: an ASCII letter first, no colon, 24 characters or fewer, no space at either end. Split at the first colon-space. Text is not empty. Labels are unique ignoring case.

Line endings are LF. A CR or a byte-order mark is a fault.

The `Options:` line and the bare question-mark reading are retired. `Why now:`, `If no answer:` and `Context:` stay as convention in the free text, no longer grammar.

**3. A malformed question is a visible fault, never a silent miss.**

- The board validator fails a declared question that breaks the grammar, with a reason code.
- The app draws it with a "malformed question" marker.
- `post-ask.sh` writes the key and lints first, so a scripted question cannot land malformed.

**4. A look-alike is reported.** A comment with no key that opens with a handle above option-shaped lines gets a validator warning and a sweep report.

**5. Comments already on boards keep working.** The app keeps its two existing readers, frozen, for comments with no key.

**6. One spec, shared test cases.** The spec is `Schema/1/ASK.md` in the app repo. Beside it sits a set of comment files with one expected-results file: accept with handle, question and options, or reject with a reason code from a fixed list. The skills copy the set into `tests/fixtures/` and both test suites run every case.

**7. The guide.** A handle is always required. The paragraph that makes it optional goes.

## Facts checked in the app checkout (read only, at `004286e55`)

- **Unknown comment keys survive every app write.** Reactions, body edits, restamps, trash moves and heals all edit named keys in the raw frontmatter and leave the rest byte for byte. The comment schema already allows extra keys, so today the validator passes `ask`.
- **Older app builds** ignore the key and read the body with the existing readers. The strict body is a subset of what they accept, so they still draw buttons.
- **`Schema/1/` is not copied to boards.** A board `.schema/` is written from a fixed list inside the app. `ASK.md` reaches boards only if the app adds it to that list; the test cases never do.

## Files under `skills/`

- `work/references/writing.md` (§ The ask)
- `work/templates/ask.md`
- `work/scripts/post-ask.sh` (writes `ask`, refuses a body that fails the grammar)
- `work/scripts/lint-ask.sh` (the grammar, reason codes; `--shape` replaced by the key)
- `work/scripts/lint-waiting-clears.sh`, `watch/scripts/arm-pass.sh`, `discovery/scripts/settle-question.sh` (a question is the key; the handle test stays for older comments)
- `work/references/sweep.md` (malformed and look-alike rows)
- `lanework/scripts/lib.sh` (the version gate moves to the guide version that carries this format)
- `discovery/` and `plan/` ask wording and scripts that post questions

Also `tests/fixtures/` (the shared cases), `tests/smoke.sh`, `README.md`, `CHANGELOG.md`.

## Verified by

`tests/smoke.sh` runs every shared case through `lint-ask.sh` and asserts the expected result and reason code. On scratch boards: `post-ask.sh` writes the key and refuses each reject case; the sweep reports a declared malformed question and a look-alike; below the gating guide version output is byte for byte the last release.

## Done when

- `Schema/1/ASK.md` and the shared cases exist in the app repo and the owner has signed the format off.
- Every question a skill script posts carries `ask` and passes every accept rule.
- No reject case can be posted by a skill script.
- Both test suites run the same cases.

## Waits on

The app side: its own card for the spec, the validator rule, the marker and the guide text. Nothing there is started.

## Open, for the owner

- **Questions typed by a person in the app composer** have no key. See the ask on this card.
- **The "malformed question" marker** is new app interface.
- **Release order.** The skills can only write the key usefully once a guide version carries the format. 0.13.0 either waits for that, or ships first with the handle rule restored and the key in the release after.

## Recommendation

Sign the format off, then let the app card lead: spec and cases first, skills build against them.
