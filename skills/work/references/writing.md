# Writing cards and comments

Two readers: the owner, who decides, and the next agent, who resumes cold. Both read a card-width column, often on a phone. Authority: the guide's "Use the thread". This page: procedure + checks.

## Short form

Pasted verbatim into every farmed prompt (`templates/farmed-prompt.md`):

> A comment is a **record** or an **ask**, never both. A record carries context and evidence and never mentions the human. An ask is one request for the human: a question: the comment's `ask` frontmatter key names who is asked and holds the options, the body is prose with no handle (`work/references/writing.md` § The ask), under 80 words, the shape in `work/templates/ask.md`, posted with `work/scripts/post-ask.sh` one second after the record it depends on, which writes the key and sets the card's `waiting` in the same pass. A choice or an action only the human can make is always an ask: never left in the body or a record alone. A farmed worker (a fixer, a shaper) hands the question to its session instead.

## Record vs ask

| kind | carries | mentions human | shape |
|---|---|---|---|
| **record** | reasoning, decisions, routes not taken, evidence, attachments | never | conclusion first, then labeled one-liners |
| **ask** | one request the human must act on | `ask.for` names them; never the body | `templates/ask.md` |

- Belong together → two comments, the ask 1s after, so it's last in the thread and the bell opens on it.
- **The handle is a bell, not a cc.** Only in an ask's `ask.for`: never a founding comment, START, closing report, or felt check inside a landing note. Measured: 167 of 618 agent comments mentioned the owner, typically 250–700 words with the request last, and the bell stopped meaning anything.
- A record ending in a question for the human renders without option buttons (the app draws them only for the `ask` key). Split it.

## When to ask

A call only the owner can make (between options, taste, scope, anything a done-when hangs on) = an **open call**. It is ruled only on the card:

1. Body: the options under an open-call line, the recommendation marked.
2. Record laying out the options, then the ask 1s later: options as buttons, recommendation in the default line, `waiting` set.
3. The ruling edits the open-call line in place (§ Card bodies).

- **Approval rules nothing.** Approving a card moves it; its open calls stay open (`lanework/references/board-kinds.md`). No build until each one has a ruling comment.
- **Owner in a live chat**: the ask still goes on the card, where the ruling is recorded. The chat only links to it ("asked on [<short id>](lanework://…)"). Never ask in chat instead. A chat ruling is recorded on the card and may clear `waiting`: § The ask. Before sending a reply, scan it for questions on a card's options, scope or next step: each is an ask on that card first. A question with no card yet → file the card, then ask on it.
- **Filing a card with an open call** → its asks go out in the same pass as the founding record. An open-call list in a fresh body with no asks under it is the miss.
- Open call or owner action found later (in Approved, Active, a review) → post the ask then, and stop work that depends on it.
- **Owner action**: something only the owner can do that the card's next step waits on (run a trial, cut a release, run commands on their machine). A gate lane's own step (owner's review or move out) is not one: surface it (`lanework/references/board-kinds.md`, Lane actors). Not a choice: no options, no open-call line in the body, no ruling edit. One imperative ask, no options (`post-ask.sh --for anyone`): the action, the card linked, "reply here when done" (clearing: § The ask), `If no answer: blocked`, `waiting` set in the same pass. A record alone ("stays with the owner") is the miss.

## The ask

A comment is a question **if and only if** its frontmatter carries `ask` (the app's `Schema/1/ASK.md`, the spec; its writer form below). The body is prose: never parsed, by the app or a script.

```yaml
ask:
  for: anyone
  options:
    - {label: Keep, text: "Leave the lane as it is"}
    - {label: "Yes", text: "Do it: now"}
    - {label: Recap, text: "Explain this in plain terms first"}
```

| key | rule |
|---|---|
| `for` | required: `anyone` (default, any human), or a person's handle for a question that is theirs alone or a gate the board's sheet names, or several handles. Never from the guide's "answers to" line (whose machine ran). Agents never act on `anyone` |
| `options` | none, or two or more `{label, text}` in order, the standing Recap last. One is a fault |
| `label` | ASCII letter first, no colon, no padding, 24 characters or fewer; unique ignoring case. A label YAML reads as another type (`Yes`, `No`, `null`) is quoted |
| `text` | one line, not blank; always double-quoted. Inline Markdown; a mention in it notifies nobody |

A key breaking a rule = a **malformed question**: the app draws a marker and no buttons, and never falls back to the body. `scripts/lint-ask.sh <file>` reports each fault by the spec's reason code (`ask-options-one`, `ask-label-not-a-string`, ...).

Fill `templates/ask.md`. The body's budget:

- line 1: the ask, one sentence, a question mark or an imperative. No handle: `ask.for` says who
- one ask per comment; two asks = two comments
- under 80 words; one clause per sentence (no em-dash, no semicolon)
- no hashes, counts, log names or paths; those live in the record the ask points at
- every card named is a link
- no hedging ("worth a try", "a note on whether" → imperative)
- the default and when it applies, or "blocked"
- no opening handle, no `Options:` block, no Recap line: `for` and `options` live in the key (writing the key, the scripts refuse them; a prose bullet list is fine)
- blank line after every list: Markdown folds the next line into the last item (2026-09-14)

Post it with `scripts/post-ask.sh <board> <card> --body F --model m --for <anyone|handle> [--for <handle>]... [--option "<Label>: <text>"]...`. One step: the key written from the flags (Recap added last when there are options), every fault refused before anything is written, the comment linted (`lint-ask.sh --writing`: faults, prose and those body shapes fail, warnings print), a wait until one second past the card's newest comment, the ask stamped from the clock, then the card's `waiting` (shape: the guide's § Mentions; `for` the same handles, `comment` = the ask's uuid) and `modified` restamped. It refuses a second already on the card, a check not a lock: concurrent posters can collide. Never hand-write the key or post a question with `post-comment.sh`: at the gate it refuses a body that reads like one; below it, it lints one as an old-form ask.

Buttons alert nobody; `waiting` is what marks, counts and chimes, so a blocking ask sets it either way. With several handles any one answer clears it. It marks the card and counts it in the lane header for that human. **The app clears it**, once a human comment lands after `since` or replies to the ask by `in-reply-to`; an agent's reply never does.

**Older boards.** The key is written only on a board whose guide line is at `lanework/scripts/lib.sh` `ASK_KEY_ONLY_GUIDE` or later: an older build draws no buttons for it. A board with no guide file (no app has opened it) reads as current: the key is written, for `anyone` by default. A guide file with no readable number, or one that cannot be read, reads as older (`lib.sh` `guide_gate`). Below the gate `post-ask.sh` takes the same flags and writes the old form, no key: the `--for` handles leading line 1, then `Options:` and `- <Label>: <text>` lines, Recap last. There a key-less comment whose line 1 opens with a handle is still an ask to the readers (`lint-waiting-clears.sh`, `watch/scripts/arm-pass.sh`, `discovery/scripts/settle-question.sh`); at the gate only the key is. `migrate/` converts the old form once the board's guide reaches the gate. `post-comment.sh --ask` and `migrate/` refuse below it. A list in `waiting.for` is likewise gated (`lib.sh` `WAITING_LIST_GUIDE`): `post-ask.sh` with two or more `--for` handles refuses below it (ask one handle, or `anyone`).

**The owner's exception, a trial.** This one rule is the owner's standing exception to the in-board guide, ruled on the card "Let an agent clear waiting when it records an owner ruling given off the board". Until the guide takes it in or the trial fails, clear `waiting` only when you record an owner ruling given off the board (chat, a call, a note), in the same pass, and only if `waiting.comment` is the ask that ruling answers. A newer or different ask stays marked. `scripts/lint-waiting-clears.sh <board>` lists every agent clear. The trial ends when `lint-waiting-clears.sh <board> --since <0.9.0 release time>` shows ten `QUOTED` and no `NO-QUOTE` (release time: the commit date of the `v0.9.0` tag, in UTC; filled in when 0.9.0 is cut).

- Record, `in-reply-to` that ask, no handle: line 1 `**Owner ruled off the board.**`, then the owner's words verbatim as a `>` quote line, then `**Given**: <where>, <date>`.
- Write: read the card's `index.md` fresh, delete the `waiting` key whole (block lines too), restamp `modified`, change nothing else. A human comment already after `since` → leave it to the app.
- Not a ruling, the mark stays: a lean ("inclined"), a `Recap:` click, an answer to another question, your own summary with no owner words.
- Nothing else lets you clear it: no flag on `move-card.sh`, and `resolve-ticket.sh` keeps it. `discovery/scripts/settle-question.sh` is the one script that drops it, and it refuses without owner words. Cleared before the reply you needed → set it again.

Options become buttons. A click posts `<label>: <option text>` as the human's comment, `in-reply-to` the question.

**The standing option.** An ask with options ends them with `{label: Recap, text: "Explain this in plain terms first"}`; `post-ask.sh` adds it, `lint-ask.sh` warns where it is missing. An ask with no options gets none. A click on it (`Recap: Explain this in plain terms first`) is a request, not a ruling. Same pass:

1. Record, `in-reply-to` the click: the decision in everyday words (what is decided, why now, what each option does). No new options, no handle.
2. One second later, re-post the same ask as a new comment (`post-ask.sh`, the same flags).
3. Set `waiting` to the new ask (the app clears it on any human comment).
4. Change nothing else: no body edit, no lane exit.

A second click gets a second recap.

## The record

- Line 1: the conclusion, bold, one sentence.
- Then labeled one-liners, dropping empty ones: **Decided**, **Rejected** (route + why), **Accepted limitation**, **Evidence** (what ran, what it showed, population beside every zero), **Attached**.
- Raw output → attachments, never inline. Name paths; don't quote files.
- A code fence carries its language (`sh`, `yaml`, `json`, `diff`, `swift`): the app colours those.
- Cut: restating body or thread; narrating tool use; candor self-narration; ceremonial tags ("as ruled", "is not owed"); a bold headline chaining four clauses with dashes.
- A long thought trace = its own "more context" comment, before the conclusion.

## START

The record a session posts when it starts working a card, after staking it. It says what. Who and until when = the lease (`lanework/references/writes.md` § Lease).

```markdown
**START: <the plan in one line>**

- **Scope**: <what changes>
- **Verify**: <the check that proves it>
- **Where**: <branch and worktree, or the lanes it passes>
```

- About 40 words. Drop a label that has nothing; add none.
- Opens with `START:` (bold or not): a scan for two on one thread keys on it. A shaping start reads `**START: shaping: <plan>**` (the plan line opens with `shaping`): the scan skips it as a handoff, not a second builder.
- A choice made while planning → its own record (§ The record), never inside START.
- **One per start**, posted by the session starting or shaping the card. A build start → `scripts/start-card.sh` (the lease, the move, the START in one call). A shaping start → the shaping session's own record write (`scripts/post-comment.sh`), not `start-card.sh` (it refuses a shaping body). Any other worker on the card (fixer, subagent) posts its plan as a record (§ The record), never a START of either kind: one from another `--session` label reads as a second builder.

## Card references

Every card named, anywhere (comment, body, commit, report), is `[<link text>](lanework://<board-id>/<card-id>)`. **Link text**: the card's `cite-as` alone (`[Q7](…)`, `[T3](…)`), else its short id or title (`lanework/scripts/lib.sh` `card_ref`); the title follows in running text where it helps. Written link text is never rewritten. A bare id is a search; a link is a click. A link may arrive short (each segment 8+ hex digits): read it by prefix, write the full form.

```bash
bid=$(awk '/^id:/{print $2}' "$BOARD/index.md"); cid=$(basename "$CARD")
printf '[%s](lanework://%s/%s)\n' "${cid:0:8}" "$bid" "$cid"
```

## Card bodies

- Body = the spec, not a journal. Sections = what the board's instruction sheet asks for, one short paragraph or list each.
- **Open with one plain sentence**: with `show-card-body` on, the card's face previews the first paragraph only when it's prose. A heading first = a title-only face.
- Title: imperative, lane-glance short, double-quoted (`lanework/references/writes.md`).
- **A ruling edits the body in place**: `~~<the open call>~~ **ruled <YYYY-MM-DD>: <ruling>**`, plus a record comment. A retraction: same.
- How the card got here → thread, never the body.
- Founding comment on every filed card: the why, not a restatement. Filing and starting in one sitting: one comment does both, reasoning then plan. None for a mechanical card (a moved duplicate, a sweep artifact).

## Before posting

Would a cold reader need anything missing? Skip anything present? For an ask: can the owner answer in one line without opening anything else?
