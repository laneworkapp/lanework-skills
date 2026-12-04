---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:06:27Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:06:27Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
Shaped to the bar; recommendation Build. Main finding: the no-break space claim depends on the locale.

- Checked: the `kind` cut in `comment_row()` (lint) and `flush()` in `row()` (arm-pass) on throwaway boards. Block-form `kind: human # me` and a digit key after the value both read as not the owner in both scripts; controls (`kind: human` with `name:` beside it) read as the person.
- Measured: `kind: "human<nbsp>"` reads as the owner under `en_US.UTF-8` (macOS awk collates a trailing Unicode space as equal) and as not the owner under `LC_ALL=C`. The body says so and has the shared function run under `LC_ALL=C` with the spaces spelled as bytes.
- Checked: no other script uses this cut. The app's trim set was not rechecked against app source.
- Changed: body rewritten to the bar, with one shared awk function in `lib.sh` (`BY_KIND_AWK`); this card needs a `lanework` label as well.
