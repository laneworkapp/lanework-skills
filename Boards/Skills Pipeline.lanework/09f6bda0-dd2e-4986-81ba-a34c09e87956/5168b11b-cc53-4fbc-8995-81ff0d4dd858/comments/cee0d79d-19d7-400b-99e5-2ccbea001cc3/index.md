---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:55:06Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:55:06Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**: Proposal step 2, Verification and Done when. A guard never seen red is unproven, so the new case proves it too, with no timing in it: in a subshell, `svcheck` and `svrefused` with `any` each run a stub that writes `one distinct second per comment` to stderr, exits 1 and writes nothing, and the case passes only when both helpers fail. Still one new `ok` line. Verification gains a fail-before: that case red with the guard taken out of the helpers, on the thread beside the constant-snapshot red run. Done when names both red runs.
