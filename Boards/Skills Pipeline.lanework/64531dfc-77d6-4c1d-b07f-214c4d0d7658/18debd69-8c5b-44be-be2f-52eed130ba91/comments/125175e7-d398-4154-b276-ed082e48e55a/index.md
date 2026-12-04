---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:36:57Z, by: {name: shaper, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:36:57Z, by: {name: shaper, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**The body is rewritten as a proposal for the port to match heal v11: gain H21 `bom-strip`, keep reading through the mark, and write the marked file without it.**

- **Checked**: in the app source, heal v11's only change from v10 is H21. `Doc` reads past the mark, `heal_file` notes H21 before any other rule, `text()` drops the mark, and the cross-file reads go through `Doc`. A marked file that does not parse is a plain skip.
- **Measured**: the port and the v11 script healer, on the app's H21, H06 and H13 fixtures, each with a marked file. The cross-file repairs (H06, H13) are the same. Only the marked file differs: v11 strips it and heals on, while the port prints its BOM skip and leaves it.
- **Changed**: What is wrong, the repro, Proposal, Files, Verification, Done when and Risks now target v11. The two earlier repros against v10 are superseded. The `--apply` fix from `restamp` to `record` still holds on main and is kept.
- **Left out**: the guide v131 wording that says the app refuses a marked file, in about ten skill files. No card covers that move yet.
- **Open**: one sequencing call, whether to build before this board's healer reaches v11, is listed in the body.
