---
schema: 1
kind: card
title: "file-card, post-comment and file-question lose a piped --body and exit 0"
order: 29696
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-06T01:27:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:07:39Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:37:39Z
---
`file-card.sh`, `post-comment.sh` and `file-question.sh` read `--body` once, so a pipe or `/dev/stdin` lands whole.

## What is wrong

Each of the three opens the `--body` path more than once. A pipe is drained by the first read. On macOS `/dev/stdin` fed from a file or a here-document shares one offset between opens. All exit 0 ([counsel's measurements](comments/19e342f0-9d90-40f3-84fd-2e41a3e8e288/attachments/dd12874f-5afc-4dae-9eb3-9e012cf89eb5/blob.md), `main` at `88fea03f`; the small-body cases reproduced by the shaper).

| Script | Pipe | `/dev/stdin` from a file or here-document |
|---|---|---|
| `file-card.sh` | Empty under 64 KB; above it the first 64 KB lost | Line 1 lost |
| `post-comment.sh` | Empty comment under 64 KB; cut above it; no warning fires | Line 1 lost (a record's conclusion) |
| `file-question.sh` | Card body empty; the ask loses its prose and recommendation | Card body empty; the ask's prose is the Recommended text |

`post-ask.sh`, `file-ticket.sh` and `file-record.sh` read it once and land it whole.

A directory as `--body`: `post-comment.sh` lands an empty comment, exit 0; `file-card.sh` and `file-question.sh` exit 1 with a bare `cat:` error, nothing written.

Repro, from the repo root:

```sh
T="$(mktemp -d)"; B="$T/R.lanework"
skills/lanework/scripts/found-board.sh "$B" --index skills/lanework/templates/pipeline-index.md --lanes skills/lanework/templates/pipeline-lanes.md --var project=r --var verified=make --model m
printf 'one\ntwo\n' > "$T/body"
cat "$(skills/work/scripts/file-card.sh "$B" Ideas t --body <(cat "$T/body") --model m)/index.md"   # no body
cat "$(skills/work/scripts/file-card.sh "$B" Ideas t --body /dev/stdin --model m < "$T/body")/index.md"   # "two" only
```

## Proposal

As ruled in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd/19e342f0-9d90-40f3-84fd-2e41a3e8e288).

- Each of the three copies the body into its stage folder right after its readable check. Every later check and the write read the copy.
- The stage folder and its exit trap move up to make room: in `file-card.sh` and `post-comment.sh` above the frontmatter check, in `file-question.sh` above the ask block.
- Copy with `cat`, to a name of its own: `post-comment.sh` already writes `$STAGE/body.md`.
- A copy that fails is the script's own unreadable-`--body` refusal: its message, naming the caller's path, and its code (`file-card.sh` 2, `post-comment.sh` 1, `file-question.sh` 2).
- So a directory is refused. `file-card.sh` and `file-question.sh` move from the crash's exit 1 to 2; `post-comment.sh` from exit 0 to 1.

Not changed: no refusal of pipes, no empty-body check, no helper in `lib.sh`, `post-comment.sh --ask`, the three scripts that read once.

One worker, sonnet, standard review (adversarial if the diff touches `lib.sh` or changes a refusal's exit code; the two directory moves above do not count). Tests first, in their own commit, red.

## Files

- `skills/work/scripts/file-card.sh`, `skills/work/scripts/post-comment.sh`, `skills/discovery/scripts/file-question.sh`: the copy; the header says a pipe or `/dev/stdin` is read once and whole.
- `docs/scripts/work.md`, `docs/scripts/discovery.md`: the same for all six `--body` scripts.
- `tests/smoke.sh`: the cases below, beside each script's existing ones.
- `tests/scope.sh`: map rows, only if its check asks for them.

## Verification

For all six scripts, each with a pipe and with `/dev/stdin` from a file, under and over 64 KB, on throwaway boards: the landed body is byte-identical to the source.

| Case | Before | After |
|---|---|---|
| `file-card.sh`, `post-comment.sh`, `file-question.sh` | Bytes lost, exit 0 | Byte-identical |
| `post-ask.sh`, `file-ticket.sh`, `file-record.sh` | Whole | Unchanged (pins) |
| A directory as `--body`, the three fixed scripts | As in What is wrong | The unreadable refusal, nothing written |

- `move-card.sh --comment` through a pipe, under and over 64 KB: bytes lost before, byte-identical after. The script only passes the path on, so it does not change.
- Through a pipe: a body with frontmatter is still refused, `post-comment.sh` warnings and `attach:` links still work, `file-question.sh` writes the same ask as from a file.
- No stage folder is left in `TMPDIR` after a success or a refusal.
- `bash -n` on the three scripts and the sections `tests/scope.sh main` names. The closing record attaches the raw output.

## Done when

- Both repro commands print the two body lines.
- Every case above passes and no existing case changes.
- The headers and both docs pages say the same.
- The closing record gives the changelog sentence and names the two directory exit moves.

## Risks

- **Order with the UTF-8 cards**: this card lands first. It waits on no branch; [the file-card UTF-8 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8), [the post-comment UTF-8 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0) and [the filing scripts card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723) all wait on `fix-utf8`. After it, in these three scripts each of them checks the staged copy and names the caller's path. The post-comment card then needs no regular-file condition for `post-comment.sh --body`, and the filing scripts card adds no second copy in `file-question.sh`. If one of them is on `main` first, this card's build moves that check onto the copy and adds a case: a bad byte in a piped body is refused.
- **Branches in flight**: none is needed first. `fix-side-note` ([card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50)) edits other lines of all three scripts; it and the other four add smoke cases. Branch from whatever has merged.
- **`start-card.sh --comment`** is outside this card: [start-card loses a piped --comment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af14186f-e0bd-4597-b6d0-a86a05f33e6c).
- **Back to counsel if**: a script must read the body before a stage can exist; a pin is red on `main`. A UTF-8 check already on `main` is no reason to come back: the order rule above covers it.

## Open calls

None.

## Recommendation

Build: three scripts lose a body without a word, and one copy in each ends it.

## Source

Found while shaping [the title and body bytes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8).
