---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:02:57Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:02:57Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** The new line refuses exactly the cards the existing no-frontmatter check already refused, just earlier, so the `headers` section passes again. On 16 edge cases the exit code and the move are unchanged. 1 note.

- **Stance**: adversarial. The fixer's Phase-1 UNCERTAINTY was not "none", and the change alters when board writers refuse.
- **Round**: a re-check after approval, asked for by the lead. Earlier verdicts: [round 1](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d/f06e2344-1e0e-4f0a-8cdd-7fca0cf4f441), [round 2](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d/b91b4381-4de7-4e01-97da-2813ec7c93fa)
- **Card**: [move-card half-completes and label-card refuses on a card with a retired key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d)
- **Branch**: `card/retired-keys` at `7dadc6cd`. Reviewed delta: `a141b757..7dadc6cd`, one line in `skills/work/scripts/move-card.sh`.

**Blocking**: none.

**Notes**

1. `move-card.sh:85 @ 7dadc6cd` "`[ \"$(head -1 \"$CARD/index.md\")\" = \"---\" ] || { echo \"move-card.sh: $CARD/index.md has no frontmatter`": the check now runs before the lease check, where the old one at `:132` ran after it. So on a board with no validator, a card with no frontmatter under a lost lease now exits 1 rather than 3 (reasoned from the order). With a validator, `a141b757` already exited 1 for this card, through the validate-as-read step. The header already lists "no frontmatter" among the refusals that come before the lease, so the new order matches what the header says. No change needed.

**Checked**

- **Correctness**: the new line tests the same thing as the old check at `:132`. The staged file the old check reads is the card passed through `awk`, which prints line 1 unchanged.
  - I ran `move-card.sh` at `a141b757` and at `7dadc6cd` on 8 first-line shapes, each with and without a validator: 16 cases, measured. The shapes were a normal card, `---\r` (CRLF), a leading blank line, `--- ` with a trailing space, an empty file, `---` with no newline, a body with no frontmatter, and ` ---` with a leading space.
  - In all 16, the exit code and whether the card moved are the same. No card the old order accepted is now refused.
  - Only the message changed. Leading blank line, empty file, no frontmatter and leading space now give "has no frontmatter" where they gave "fails the board's validator as read". This was the intent of the commit.
  - CRLF and the trailing space already reached the old no-frontmatter refusal, because the validator accepted them as read; the result is unchanged.
  - `---` with no newline was refused by the validator, and moved on a board with no validator, in both versions. That behaviour predates this card.
- **What becomes unreachable**: `:132` is now reached only if the card's file changes between `:85` and the fresh lookup at `:117`. It still guards the staged copy, so it should stay. Nothing else sits between the two checks except the order and the lease, and neither depends on the frontmatter.
- **label-card.sh claim**: confirmed, measured. A card with no frontmatter and one with a leading blank line each give exit 1, "label-card.sh: nothing written" (from `union_labels`), and the card byte-identical. A CRLF card is refused earlier by the CRLF check.
- **Fail-before**: OWN RUN. In my scratch worktree with the `a141b757` tree, `--only headers` gives 0 ok, then stops on "move-card --comment on a card with no frontmatter (rc 1): want exit 1 and no comment left", with the validator's `frontmatter-delimiters` FAIL in place of the expected message.
- **Gates on the branch**, run one at a time: `headers` 3 passed, then `board_writes` 28 passed. `bash -n` is clean on `move-card.sh`.
- **Rebase**: `a141b757` has the same `git patch-id` as `0af43fb3`, the commit I approved in round 2. `8c4458f0` differs from `bb58a399` only in the README context row for `watch` and the smoke hunk offset.
- **Blast radius**: one line added, in the file the commit names. No churn.
- **Population**: the 16 edge runs, the 3 label-card runs, 3 + 28 smoke cases, and 1 fail-before section.
