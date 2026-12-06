# Refused-start repro, main at 88fea03f

Throwaway pipeline boards from found-board.sh with the board's .schema copied in; cards filed by file-card.sh into Approved; a fake session id and a TMPDIR of its own; start-card.sh run once per input. Card file compared before and after.

| input | exit | message | card file after |
|---|---|---|---|
| title `Fix: broken` (unparseable) | 1 | move-card.sh: the card fails the board's validator as read; the move failed (exit 1) | `modified` differs |
| folder of the card's id in Active | 1 | move-card.sh: ... already exists; the move failed (exit 1) | `modified` differs |
| `kind: lane` removed from the Approved lane | 1 | move-card.sh: 0 cards match; the move failed (exit 2) | `modified` differs |
| START with `Options:`, `- Yes: do it`, `- No: do not` | 1 | post-comment.sh: the body reads like a question; the record failed (exit 1) | `modified` differs (`order` restored) |
| START with `](attach:plan.md)` | 1 | post-comment.sh: the body links attach:plan.md but no --attach file is named that; the record failed (exit 2) | `modified` differs |
| same, card with a block-form `icon` | 1 | same | `modified` differs and `icon` rewritten compact |
| `modified: [1, 2]` (validator exit 1 as read) | 0 | started | moved, stamped, leased |
| START with `Options:` over a plain list (no `Label: text`) | 0 | started | moved, stamped, leased |
| title `Fix: broken` on a board with no validator | 0 | move-card.sh: note: no validator; started | moved, stamped, leased |

lint-ask.sh on the bare Options file with the board: exit 0 with `warning: look-alike`, so the verdict is exit code plus that line.
