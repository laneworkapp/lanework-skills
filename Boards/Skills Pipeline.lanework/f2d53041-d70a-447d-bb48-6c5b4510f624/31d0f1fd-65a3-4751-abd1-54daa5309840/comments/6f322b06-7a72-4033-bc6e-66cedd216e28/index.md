---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:36:49Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:36:49Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build four of the five items, drop `start-card.sh`; one worker, one branch.**

- **Approach**, per item of the body:
  - `frontier.sh` `title_of` → `fm_title`. Display only (`name_of`, `label_of`), so the listing agrees with `read-board.sh` and `arm-pass.sh`.
  - `read-board.sh` title fallback → `lib.sh` `fm_title` on the file, in place of `scalar_text` over one line. Then a folded title prints whole on the fallback too, and the fallback reads the last `title:`, as `arm-pass.sh` does. The one-line read is only there: a title the parser refuses (a bad escape) or a file it refuses (a non-UTF-8 byte). The header's "fallback stays first-wins" sentence goes for `title`.
  - Same fallback: run the shell that runs the script (`$BASH`, passed in), not `bash` from PATH. Any failure to start it or a non-zero exit → the flattened line read, never a traceback. Reason beyond PATH: a newer `bash` first on PATH would decode under a shell the readers were not verified on.
  - `cite_of` → `scalar_text` over `fm_last`, replacing its `sed`. Fixes `card_ref` at the source (`"A\\B"` links as `A\\\\B` today, `read-board.sh` prints `A\B`) and makes `frontier.sh`, `deps.sh` and `resolve-ticket.sh` name a citation as `read-board.sh` does. `read-board.sh`'s Python `cite_of` fallback follows: through `lib.sh` when the raw value is non-empty, no second quote-stripper kept in step by hand.
  - `fm_title` trim: fix it. It is not "past 81,000 only" and not UTF-8 only: the cost is quadratic whenever the title has no space to trim, the usual case. Measured ([numbers](attachments/6021b423-61dc-4f93-812c-29ef75bdd8f8/blob.txt)): 243,000 chars take 2.27 s (C) and 106 s (UTF-8). A trim that tests the end character before removing it is linear. `arm-pass.sh` runs on every watch pass, so one pasted title must not stall it.
  - Smoke bound: grow the existing long-title case, do not add one. Size it so each locale's leg alone fails on today's `lib.sh` inside the 10 s alarm and passes with wide margin after. The fixer measures the size; 243,000 chars is too small for the C leg.
- **Not**:
  - `start-card.sh` `LANE`, `SRCT`, `lane_now` stay on `scalar_text` over `fm_value`. `LANE` and `SRCT` are passed to `move-card.sh`, which finds the lane with `lane_by_title`: same reader on both sides today. `fm_title` there (last `title:`, folded, whitespace collapsed) names a lane `lane_by_title` cannot find, and the rollback move fails with the card left in the working lane. The body records this under a Not covered heading, beside the lane-lookup limit [aa1e1431](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979) already states.
  - No change to `lane_by_title`, `next_cite` or the `T<n>:`/`Q<n>:` prefix scans: a different reading there changes which lane is found or which number is minted.
  - No awk trim: the trim must follow `scalar_text` (quotes and a comment come off first).
- **Split and order**: one worker, one branch, cases before fixes. Depends on none of the five fixes in flight. Shares `lib.sh` and `tests/smoke.sh` text with [87be3b6d](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70), [ae1637dc](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (splits `FM_KEY_AWK`, which `fm_title` splices), [a02ebda3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) and [a13bc5a9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc), and reads `heal-board.py` `Doc`, which [18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) edits: branch from `main` after they merge. `lib.sh` changes, so the run is `full`.
- **Tier**: sonnet to shape. Build: opus (shared readers, bash 3.2, two locales).
- **Review**: adversarial at build: `lib.sh` readers every script calls.
- **Verify**: the body's Files names `frontier.sh`, `read-board.sh`, `lib.sh`, `tests/smoke.sh`, `docs/scripts/lanework.md` (`cite_of`, `read-board.sh` rows) and `docs/scripts/plan.md` if it states the title read. Cases, each red first:
  - a folded and a tabbed ticket title print whole on one line in `frontier.sh`;
  - a card whose folded title the parser refuses, and a non-UTF-8 card with a folded title: `read-board.sh` title equals the `arm-pass.sh` title field;
  - `read-board.sh` under a PATH with no `bash`, a card on the fallback: exit 0, the title decoded, stderr empty;
  - `cite-as: "A\\B"`: `card_ref` gives `A\\B`, `frontier.sh` and `read-board.sh` print `A\B`; the existing `cite_as` and `plan` sections pass unchanged;
  - the grown long-title case fails per locale on today's `lib.sh`.
- **Open calls**: none
- **Back if**: a `cite_of` caller compares the value it reads with something written raw; an existing smoke case pins the first-wins title fallback or the old `cite_of` output; no title size makes the C leg fail inside 10 s without a multi-megabyte fixture.
