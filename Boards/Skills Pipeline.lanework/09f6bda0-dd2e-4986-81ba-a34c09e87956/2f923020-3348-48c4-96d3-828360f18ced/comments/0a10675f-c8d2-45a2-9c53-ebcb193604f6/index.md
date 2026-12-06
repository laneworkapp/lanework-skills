---
schema: 1
kind: comment
created:  {at: 2026-12-06T18:29:16Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:29:16Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Part 1 is merged to main: the strict shape gate in `skills/lanework/scripts/frontmatter.py`, ending at `df48952f`. The card stays Active for parts 2 to 4.**

- **What landed**: the gate (a recognizer that accepts or refuses with a rule id and line, plus key line spans), the value reader copied byte for byte from `ask-key.py` and pinned equal by smoke, the `lib.sh` wrappers `fm_gate`, `fm_spans`, `fm_json`, fixtures under `tests/fixtures/shape/`, the `shape` smoke section, the docs page section and index row. Commits `4f9b1ad0`, `8d15054b`, `7ae4f590`, `e3ee7753`, `fc30de7b`, `df48952f`. No script calls the gate yet.
- **Evidence**: [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced/a6ff25da-6b1c-4e99-9732-fa1b81ff2c88), the independent reviewer approved at `c11eeea7`, with nits fixed at `63b52726`. The owner's rulings were applied: refused stays refused until the named line is edited (call 1), skip and name the scanned sibling (call 2), single-quoted and folded titles read, a comment-mark plain title refused.
- **Not verified**: no single full run covers `df48952f`. The full run at `fc30de7b` passed every section before `usage_guard` and stopped there; after the header-only fix, `static,usage_guard,plugin,signature,import,run_lock,shape` passed (35). The sections between were not re-run.
- **Next**: part 2 (splice, `lib.sh` readers re-seated, guards deleted). Part 4, the merge driver, waits on the owner's call 3.
