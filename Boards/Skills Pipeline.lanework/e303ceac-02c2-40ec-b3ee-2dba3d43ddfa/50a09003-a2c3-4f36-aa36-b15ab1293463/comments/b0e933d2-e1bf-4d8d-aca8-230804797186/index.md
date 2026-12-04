---
schema: 1
kind: comment
created:  {at: 2026-12-04T04:28:17Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T04:28:17Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Plan: item 9 text, arming pointer, sizes, one smoke case**

- **Plan**: smoke case first (sheet, lane body and CLAUDE.md edits each print one CHANGED line), then `events.md` item 9 from the card's text with no guide version, the `arming.md` pointer, README sizes.
- **Decided**: the smoke case documents existing watcher behaviour, so it passes before the doc change too. The observable that is missing at the base is the rule text: `grep -c '^9\. \*\*Sheet' events.md` is 0 at the base.
