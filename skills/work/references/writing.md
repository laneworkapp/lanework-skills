# Writing cards and comments

Two readers: the owner, who decides, and the next agent, who resumes cold. Both read a card-width column, often on a phone. Authority: the guide's "Use the thread". This page: procedure + checks.

## Short form

Pasted verbatim into every farmed prompt (`templates/farmed-prompt.md`):

> - A comment is a **record** or an **ask**, never both.
> - **Record**: context and evidence. Never mentions the human.
> - **Ask**: one request to the human, under 80 words, body shaped as `work/templates/ask.md`. Post it only with `work/scripts/post-ask.sh`, after the record it depends on. Choices go in `--option` flags, which become the buttons (`work/references/writing.md` § The ask).
> - A choice or an action only the human can make is always an ask, never left in a body or a record.
> - A farmed worker (a fixer, a shaper) hands the question to its session instead.

## Record vs ask

| kind | carries | names the human | shape |
|---|---|---|---|
| **record** | reasoning, decisions, routes not taken, evidence, attachments | never | § The record |
| **ask** | one request the human must act on | in `ask.for` only | § The ask |

- Belong together → two comments, record first. The ask lands last in the thread, where the bell opens.
- **The handle is a bell, not a cc.** It appears nowhere but an ask's `ask.for`. Rung on records, it stops meaning anything.
- A record ending in a question gets no buttons. Split it.

## When to ask

**Open call** = a call only the owner can make: between options, taste, scope, anything a done-when hangs on. It is ruled only on the card:

1. Body: the options under an open-call line, the recommendation marked.
2. Thread: a record laying out the options, then the ask. Options as buttons, the recommendation in its default line.
3. The ruling edits the open-call line in place (§ Card bodies).

When:

- **Filing a card with an open call** → its asks go out in the same pass as the founding record.
- **Found later** (in Approved, Active, a review) → ask then, and stop the work that depends on it.
- **Approval rules nothing.** Approving moves the card; its open calls stay open (`lanework/references/board-kinds.md`). No build until each has a ruling comment.
- **Owner in a live chat** → the ask still goes on the card. The chat only links to it ("asked on [<short id>](lanework://…)"). Before sending a reply, scan it for questions on a card's options, scope or next step: each is an ask on that card first. No card yet → file it, then ask on it. A ruling given in chat: § Rulings given off the board.

**Owner action** = something only the owner can do that the card's next step waits on: run a trial, cut a release, run commands on their machine.

- One imperative ask, no options: the action, the card linked, "reply here when done", `If no answer: blocked`.
- Not a choice: no open-call line in the body, no ruling edit.
- A gate lane's own step (the owner's review or move) is not an owner action. Surface it (`lanework/references/board-kinds.md`, Lane actors).

## The ask

A comment is a question **if and only if** its frontmatter carries `ask` (spec: the app's `Schema/1/ASK.md`). The body is prose and is never parsed.

**Write the body** from `templates/ask.md`:

- Line 1: the ask, one sentence, a question or an imperative.
- One ask per comment. Two asks = two comments.
- Under 80 words. One clause per sentence: no em-dash, no semicolon.
- The default and when it applies, or "blocked".
- No hashes, counts, log names or paths: those live in the record the ask points at.
- Every card named is a link.
- No hedging ("worth a try", "a note on whether" → imperative).
- No handle, no `Options:` block, no Recap line: the flags carry those. A prose bullet list is fine.
- Blank line after every list, or Markdown folds the next line into the last item.

**Post it** with `scripts/post-ask.sh`, never by hand and never with `post-comment.sh`:

```sh
scripts/post-ask.sh <board> <card> --body F --model m --for <anyone|handle> [--for <handle>]... [--option "<Label>: <text>"]...
```

It writes the key, adds Recap, orders the ask after the card's newest comment and sets `waiting`. It refuses a malformed key, a body shaped like the old form, and a second open ask on the card. That last check is not a lock: concurrent posters can collide.

| flag | rule |
|---|---|
| `--for` | `anyone` by default (any human). A handle for a question that is theirs alone, or a gate the board's sheet names. Repeat for several people. Never taken from the guide's "answers to" line, which names whose machine ran. Agents never act on `anyone` |
| `--option` | none, or two or more. Label: ASCII letter first, no colon, 24 characters or fewer, unique ignoring case. Text: one line, inline Markdown; a mention in it notifies nobody |

The key it writes:

```yaml
ask:
  for: anyone
  options:
    - {label: Keep, text: "Leave the lane as it is"}
    - {label: "Yes", text: "Do it: now"}
    - {label: Recap, text: "Explain this in plain terms first"}
```

**Reading one.** A key that breaks a rule is a **malformed question**: the app draws a marker and no buttons, and never falls back to the body. `scripts/lint-ask.sh <file>` names each fault by the spec's reason code.

**The answer.** A click posts `<label>: <option text>` as the human's comment, `in-reply-to` the ask.

**`waiting`** is what marks the card, counts it in the lane header and chimes. Buttons alert nobody. The app clears it when a human comments after `since` or replies to the ask; any one of several handles clears it. An agent's reply never does, and an agent clears it only under § Rulings given off the board.

### Recap

Every ask with options ends in the Recap option. A click on it is a request, not a ruling. Same pass:

1. Record, `in-reply-to` the click: the decision in everyday words (what is decided, why now, what each option does). No new options.
2. Re-post the same ask (`post-ask.sh`, the same flags). `waiting` moves to it.
3. Change nothing else: no body edit, no lane exit.

A second click gets a second recap.

### Context

The app's Add Context action on an agent record posts a human comment, body exactly `Context: Add the context this record leaves out`, `in-reply-to` that record (an agent comment with no `ask` key). A click is a request for more, never a ruling or a pick. Same pass:

1. Record, `in-reply-to` the click: what the record leaves out, from the body, the thread and the commits it only links. No options. Nothing the record already says.
2. The card's newest ask unanswered → set `waiting` on it again (`sweep.md` "Ask, no mark"). Do not re-post the ask.
3. Change nothing else: no body edit, no lane exit.

A second click gets a second record. Any watching session answers, whoever wrote the record. The same body anywhere else (in reply to an ask or a human comment, top level) is an ordinary comment. `lanework/scripts/lib.sh is_context_click` is the one test; the scripts that count owner comments call it.

### Rulings given off the board

The owner's standing exception to the in-board guide, on trial (card "Let an agent clear waiting when it records an owner ruling given off the board"). When the owner rules in chat, on a call or in a note:

1. Record, `in-reply-to` the ask: line 1 `**Owner ruled off the board.**`, then the owner's words verbatim as a `>` quote, then `**Given**: <where>, <date>`.
2. Clear `waiting` in the same pass, only if `waiting.comment` is the ask that ruling answers. Read the card's `index.md` fresh, delete the `waiting` key whole (block lines too), restamp `modified`, change nothing else.

- A newer or different ask stays marked. A human comment already after `since` → leave it to the app.
- Not a ruling, the mark stays: a lean ("inclined"), a Recap click, an answer to another question, your own summary with no owner words.
- Nothing else clears it. `move-card.sh` and `resolve-ticket.sh` keep it. `discovery/scripts/settle-question.sh` clears it, and refuses without owner words.
- Cleared before the reply you needed → set it again.
- `scripts/lint-waiting-clears.sh <board>` lists every agent clear.

### Older boards

A board whose guide predates the `ask` key draws no buttons for it. `post-ask.sh` detects this and takes the same flags:

- It writes the old form, no key: the handles lead line 1, then `Options:` and `- <Label>: <text>` lines, Recap last.
- There a key-less comment whose line 1 opens with a handle is an ask.
- Two or more `--for` handles are refused on a guide that predates lists in `waiting.for`: ask one handle, or `anyone`.
- `migrate/` converts the old form once the board's guide is current.
- A board with no guide file (no app has opened it) counts as current.

## The record

- Line 1: the conclusion, bold, one sentence.
- Then labeled one-liners, dropping empty ones: **Decided**, **Rejected** (route + why), **Accepted limitation**, **Evidence** (what ran, what it showed, population beside every zero), **Attached**.
- **Original stays; derivable goes.** Original = what this session found, decided or ran. Derivable = anything the body, the thread or a commit already holds: link it, never retell it.
- Original but bulky (a run's output, a long walk) → attached, never inline: `scripts/post-comment.sh … --attach <file>`, linked from the body as `[<what it is>](attach:<file name>)`, on the **Attached** line with what it showed. Name paths; don't quote files.
- A code fence carries its language (`sh`, `yaml`, `json`, `diff`, `swift`): the app colours those.
- Cut: narrating tool use; candor self-narration; ceremonial tags ("as ruled", "is not owed"); a bold headline chaining four clauses with dashes.
- A long thought trace = its own "more context" comment, before the conclusion.
- A build's result and a card's closing → `templates/result-record.md`. The closing links the build record and the verdicts: it never summarises them again.
- `post-comment.sh` warns, never refuses: first line over 40 words; over 340 words with nothing attached; a line ending in `?` (→ `post-ask.sh`). The comment is posted all the same: edit it, or leave it when the warning is wrong.
- **A reply to an owner comment**: `in-reply-to` it. Line 1 answers what was asked, in the owner's terms. Then only what the answer needs. A call found on the way → its own ask.
- **A ruling picked on the board**: `**Ruled <label>: <what now holds>.**`, `in-reply-to` the pick, then what changed (the body section, the lane). Never the options again.

## START

The record a session posts when it starts working a card, after staking it. It says what. Who and until when = the lease (`lanework/references/writes.md` § Lease).

```markdown
**START: <the plan in one line>**

- **Scope**: <what changes>
- **Verify**: <the check that proves it>
- **Where**: <branch and worktree, or the lanes it passes>
```

- About 40 words. Drop a label that has nothing; add none.
- **One per start**, from the session starting the card. A second reads as a second builder.

| who | posts |
|---|---|
| build start | `scripts/start-card.sh`: the lease, the move and the START in one call |
| shaping start | `scripts/post-comment.sh`, line 1 `**START: shaping: <plan>**` |
| any other worker (fixer, subagent) | its plan as a record (§ The record), never a START |

- A choice made while planning → its own record, never inside START.

## Card references

Every card named, anywhere (comment, body, commit, report), is `[<link text>](lanework://<board-id>/<card-id>)`. A bare id is a search; a link is a click.

- **Link text**: the card's `cite-as` alone (`[Q7](…)`, `[T3](…)`), else its short id or title (`lanework/scripts/lib.sh` `card_ref`). The title follows in running text where it helps.
- Written link text is never rewritten.
- A link may arrive short (each segment 8+ hex digits): read it by prefix, write the full form.

```bash
bid=$(awk '/^id:/{print $2}' "$BOARD/index.md"); cid=$(basename "$CARD")
printf '[%s](lanework://%s/%s)\n' "${cid:0:8}" "$bid" "$cid"
```

## Card bodies

- Body = the spec, not a journal. Sections = what the board's instruction sheet asks for, one short paragraph or list each.
- **Open with one plain sentence**: with `show-card-body` on, the card's face previews the first paragraph only when it's prose. A heading first = a title-only face.
- Title: imperative, lane-glance short, double-quoted (`lanework/references/writes.md`).
- **A ruling edits the body in place**: `~~<the open call>~~ **ruled <YYYY-MM-DD>: <ruling>**`, plus a record comment. A retraction: same.
- How the card got here → thread, never the body. Original stays, derivable goes, as in a record (§ The record): link a counsel record or a repro run, don't paraphrase or paste it.
- Founding comment on every filed card: the why, not a restatement. Filing and starting in one sitting: one comment does both, reasoning then plan. None for a mechanical card (a moved duplicate, a sweep artifact).

## Before posting

Would a cold reader need anything missing? Skip anything present? For an ask: can the owner answer in one line without opening anything else?
