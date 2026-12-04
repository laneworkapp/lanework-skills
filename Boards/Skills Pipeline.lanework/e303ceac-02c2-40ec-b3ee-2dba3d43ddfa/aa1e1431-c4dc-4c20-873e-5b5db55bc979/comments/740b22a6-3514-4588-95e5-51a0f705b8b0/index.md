---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:47:17Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:47:17Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Plan: `fm_title` in `lib.sh`, three callers switched, cases first in `sec_arm_pass` and `sec_lease`.**

- **Base**: branch `card/fm-title` at `81b413a8` (`card/scalar-text` head, `scalar_text` present). Fail-before runs there.
- **Reader**: one `awk` takes the `title:` value plus each following line that starts with a space or tab, up to the next key or `---`, joined by one space; a trailing CR dropped per line, a leading mark read through (`BOM_AWK`). Then `scalar_text`, then every whitespace run one space, ends trimmed, in shell parameter expansion (no extra process).
- **Callers**: `card_ref` (cite first, as now), `arm-pass.sh` `title_of`, `lease.sh` `list`. `fm_value` unchanged; lane lookup and prefix scans stay on it (body, Not covered).
- **Cases, one block per section**: `sec_arm_pass`: a tabbed card, a folded card, a plain control, a lane titled with a tab: 7 fields each, titles `tab inside` and `long text, folded over a second line`; `read-board.sh` titles equal the `arm-pass.sh` title field; `card_ref` on the folded card. `sec_lease`: a leased folded card and a leased tabbed card: 5 fields, title whole.
- **Decided**: CRLF read per line. `fm_value` today reads no CRLF frontmatter at all (`---\r` never opens it, measured: empty output); the body asks `fm_title` to read CRLF, so it strips the CR.
