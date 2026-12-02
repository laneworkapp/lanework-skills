---
schema: 1
kind: comment
created:  {at: 2026-12-02T14:26:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T14:26:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. Round 1 is on branch `bom-readers` in four commits (`fa7c89f0`, `9abeee88`, `f2f229e7`, `cb78ed7f`), not merged. As reported by the builder, not yet reviewed.

- **Built**: one shared rule in `lanework/scripts/lib.sh` that every shell script uses to read through a leading byte-order mark, and one guard that refuses a write to a marked file and names the mark. The Python scripts each carry the same small reader. `lint-stamps.sh` reports a marked file, with a row in `work/references/sweep.md`.
- **The five measured harms**: each has a smoke case in both locales that fails on `main`'s scripts and passes on the branch. A held lease reads as held; a question no longer settles past the owner-answer gate; the lints find what they found on an unmarked file; a marked ticket is refused before anything moves; refusals name the mark.
- **Merge driver**: refuses. A marked file the merge would change is kept byte for byte and git keeps the conflict, since writing it either ships a file the app refuses or rewrites the owner's file.
- **Unmarked boards unchanged**: 8 read-only scripts, old and new, in both locales, 2960 runs; the only 10 differences are on the two boards that hold marked files on purpose.
- **Evidence**: `smoke: 335 passed (sections: static, heal_board, discovery, plan, lint_stamps, lint_leases, lint_waiting, post_comment, arm_pass, start_card, merge, lane_actors, board_writes, headers, lease, usage_guard)`, `smoke: 10 passed (sections: migrate)`, check-refs 0 missing, check-sizes 0 wrong.
- **Not done**: `lint-ask.sh` and `post-ask.sh`, which wait for [One strict format for a question with options, agreed with the app](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/435d64a9-aaf4-4470-8896-888c416ca3c5) to merge. The full smoke.

Next: an independent review.
