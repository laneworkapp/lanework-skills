---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:30:25Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:30:25Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**: What is wrong, Proposal and Verification hold the characters themselves where the escape was meant, so the lines say the wrong thing or nothing readable. Spell each as its escape in a code span:
  - the table, row 1: raw U+FFFE and U+FFFF → `￾`, `￿`
  - the table, row 3: the pair is shown as an emoji → `😀`
  - Proposal, the surrogate sentence: "an emoji stays an emoji" → `😀` stays `😀`
  - Verification, the range edges: raw U+FFFE, U+FFFF, U+2028, U+2029 and U+FEFF → `￾`, `￿`, ` `, ` `, `﻿`. As written the card file itself holds a line separator and a byte-order mark.
- **Change**: the title is false for every case but U+0085, and understates the fault. Retitle (the session's write): "A frontmatter rewrite writes a control character raw, so the file no longer parses".
- The rest stands: the set as ruled (the three extra code points are also the ones `scalar_text` reads as a line break, so the escape is the safer spelling); the surrogate pair going back as written, unreadable to libyaml before and after, replaces the plan record's line on it; no open calls.
