# Pipeline lanes

Read by `scripts/found-board.sh`. `collapsed`: `yes` starts collapsed. `icon`: the lane's `icon` mapping as written, or empty; tint rule and this table's palette: `references/writes.md` § Icons, colors. `body`: owner-facing lane policy, no `|`. A body's 2nd sentence = who acts + what starts it (`references/board-kinds.md`); `heal` reads it.

| order | title | collapsed | icon | body |
|---|---|---|---|---|
| 1024 | Ideas | | {glyph: lightbulb, color: smokey-tangerine} | The inbox and triage queue; a one-line card is fine. The owner moves each card on to Shaping, or out. |
| 1536 | Issues | | {glyph: exclamationmark.triangle, color: carnation} | Something broken in the running system. It waits here until the owner moves it on. |
| 1792 | Tasks | | {glyph: checklist, color: rich-lime} | Small, clear chores that need no shaping. Each waits here until the owner moves it to Approved. Agents file the chores they find in Ideas, never here. |
| 2048 | Shaping | | {glyph: pencil.and.ruler, color: rich-indigo} | Where the owner puts a card to be shaped. An agent develops it into a proposal with its scope and the risks it found, and moves it to Proposed once its open questions are answered. |
| 3072 | Proposed | | {glyph: hand.raised, color: rich-grapefruit} | The review gate. The owner approves each card, bounces it to Shaping, or rejects it; agents only move finished proposals in. |
| 4096 | Approved | | {glyph: checkmark.seal, color: fern} | The build queue: highest priority first, then in lane order. Approval is the go-ahead: an agent takes the first card into Active unasked. A card with an open call the owner has not ruled is asked on, not built. The spec is frozen: a scope change bounces the card to Shaping. |
| 5120 | Active | | {glyph: hammer, color: carnation} | Work in progress. An agent moves a card in as it starts, holds it with a lease while it works, and moves it to Done when its done-when is met. |
| 6144 | Done | | {glyph: checkmark.circle, color: "#FFFFFFD8"} | Shipped work. The agent that built a card moves it in, with a closing comment carrying the evidence. |
