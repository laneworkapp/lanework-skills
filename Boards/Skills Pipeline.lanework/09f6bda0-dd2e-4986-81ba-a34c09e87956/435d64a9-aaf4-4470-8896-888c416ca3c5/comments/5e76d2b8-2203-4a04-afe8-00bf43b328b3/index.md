---
schema: 1
kind: comment
created:  {at: 2026-12-02T14:28:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T14:28:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. Round 3 is on branch `ask-key` in three more commits (`8ac6b862`, `210dd056`, `3040fc81`), not merged. As reported by the builder, not yet reviewed.

- **Blocking, fixed**: `file-question.sh` checks the options against the key rules only at guide v130 and above. Below it the card is filed as v0.12.0 filed it. Against a v0.12.0 tree: 66 runs, 0 differences.
- **`post-ask.sh` below v130, fixed**: called the v0.12.0 way, the body is written byte for byte and v0.12.0's own checks decide. 60 bodies on three boards, 180 runs, 0 differences in exit code or written bytes. The round 2 lint comparison re-run: 264 runs, 0 differences.
- **At v130**: a body that opens with a byte-order mark is refused by name. Prose such as `@Observable models:` now posts. The cost: `@kim Ship: yes?` is no longer caught as an opening handle.
- **Docs**: the three lines the reviewer named now match the scripts.
- **Evidence**: `smoke: 33 passed (sections: static, lint_ask, post_comment, headers, usage_guard)`.
- **Not run**: the discovery section, although `file-question.sh` changed; the full smoke.

Next: a third review, of this round only.
