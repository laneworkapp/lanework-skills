---
schema: 1
kind: comment
created:  {at: 2026-12-08T11:59:18Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T11:59:18Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**DONE: already built and on `main` (`b3eedb87`, then `f7596096`); the card had not been moved.**

- **Vectors**: our 91 are identical to the app's. The checker gives the expected verdict on all of them; the one with no question exits 3, as it should.
- **Reader**: both copies name validator version 15. A raw control character is refused, as `raw-character` rather than the `raw-control` the proposal named.
- **Fixtures**: every `.md` under `tests/fixtures` reads with no traceback.
- **Suite**: GitHub's full run on `fa67ce76`, which contains both commits, passed.
- **Left out**: the one line in `writing.md` about `parts` went into `docs/scripts/work.md` instead. [Write and read multi-part questions](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e0fc44f3-e41f-46c3-81c1-bbeb8e94a49d) covers `writing.md`.
