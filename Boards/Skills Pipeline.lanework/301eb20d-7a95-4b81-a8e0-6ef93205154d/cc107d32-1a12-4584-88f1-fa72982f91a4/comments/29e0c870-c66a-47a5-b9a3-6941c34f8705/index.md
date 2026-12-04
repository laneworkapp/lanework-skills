---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:53:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:53:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Confirmed: `read-board.sh` cuts a folded title to its first line and prints a wrong id for a title with a tab.**

- **Decided**: fixed by the one-pass rewrite on [dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f), titles parsed by `heal-board.py` and whitespace flattened. `fm_value` unchanged.
- **Rejected**: a multi-line `fm_value`, because every script shares it and the change is wider than this card.
- **Evidence**: throwaway board. Today: `long text, folded over  [dddddddd]` and `tab  [inside^Ic]`. Prototype: `long text, folded over a second line  [dddddddd]` and `tab inside  [cccccccc]`.
- **Evidence**: `arm-pass.sh` printed the tabbed title as two fields, shifting its seven-field line.
