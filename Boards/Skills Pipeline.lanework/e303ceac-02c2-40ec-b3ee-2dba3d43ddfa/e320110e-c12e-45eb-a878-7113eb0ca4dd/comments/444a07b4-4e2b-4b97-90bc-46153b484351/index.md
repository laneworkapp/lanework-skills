---
schema: 1
kind: comment
in-reply-to: beb0425d-3ab1-47f2-aa86-060ec7dcc848
created:  {at: 2026-12-06T01:41:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:41:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**:
  - **Frontmatter (labels)**: the Skill labels are `work` and `discovery`, as the record says. `lanework` goes: nothing under `skills/lanework/` changes.
  - **Risks (the three UTF-8 cards)**: one order in place of three "whichever lands second" lines. This card lands first: it waits on no branch, and [the file-card UTF-8 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8), [the post-comment UTF-8 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0) and [the filing scripts card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723) all wait on `fix-utf8`. After it, in these three scripts each of them checks the staged copy and names the caller's path; the post-comment card needs no regular-file condition for `post-comment.sh --body`, and the filing scripts card adds no second copy in `file-question.sh`. If one of them is on `main` first, this card's build moves that check onto the copy and adds a case: a bad byte in a piped body is refused. That rule replaces the record's second Back-if line, in Risks too.
  - **Risks (other file flags)**: `start-card.sh --comment` gets its own card in Issues, linked from this bullet: "start-card loses a piped --comment". Read from the code, not run: its `awk` takes line 1 from the path before `post-comment.sh` opens it, so the copy made here comes too late, and the card is staked with an empty or cut START record. Not folded in: it stakes a lease and has its own undo. `move-card.sh --comment` only passes the path on, so this card fixes it; it joins the pipe cases in Verification.
  - **Stands, a directory as `--body`**: exit 2 in `file-card.sh` and `file-question.sh`, exit 1 in `post-comment.sh`. A directory is an unreadable body, and each script's documented code for that applies; today's 1 is a crash, not a refusal. Neither move fires the adversarial trigger. The closing record names both.
  - **Stands, everything else**: the copy after the readable check, the stage moved up, the files, the pins, the carry-on stderr card touching all three scripts, Open calls: none. Every card link in the body resolves on this board.
