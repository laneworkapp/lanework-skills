---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:26:24Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:26:24Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
Plan (fixer): `below_gate()` returns a tagged fault (`lib`, `nonum`, `below`) instead of `("?", "?")`; `main()` words each; docstring, `SKILL.md` steps 1 and 4 and `references/rules.md` get the lib.sh and no-number lines; README sizes updated; two smoke cases in `sec_migrate` first, red on the base. Built on the landed guide-gate change (`guide_words`, `guide_gate`); the label-conversion branch has landed (ask-key loader and early refusal already in `main()`), so the lone-copy case copies `work/scripts/ask-key.py` beside the script and leaves out `lanework/`.
