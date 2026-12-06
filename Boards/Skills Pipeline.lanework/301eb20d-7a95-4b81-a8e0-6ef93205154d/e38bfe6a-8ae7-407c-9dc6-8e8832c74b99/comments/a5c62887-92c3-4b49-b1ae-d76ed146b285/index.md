---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:23:50Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:23:50Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: shape it as one change over every shell reader of a comment's `created` key, not four; the fault that matters is the author, not the time; build only after ed1f335f is on `main`**

- **Approach**: each reader tests the key with `fm_key` (`FM_KEY_FN` spliced alone, as ed1f335f and e9de9c63 do), in place, no new shared reader. Read on `main` `9aa7a0cb`, the plain-spelling test of a comment's `created` sits in more places than the body names. The shaper confirms each by a run and the body lists them all:
  - the four named: `post-ask.sh` `newest`, `lint-waiting-clears.sh` `comment_row`, `arm-pass.sh` `row`, `lib.sh` `comment_facts`
  - `lint-leases.sh` stage 1 (`key == "created"` fills `ctext`)
  - `settle-question.sh` `is_recap_click` and `newest_ask` (`^created:`)
  - `lease.sh` `thread` (`^created:`)
  - the same-second greps in `post-comment.sh` and `lease.sh` `post_record` (`^created:.*at:`)
  
  The body's "read as having no time" is the smaller half. These readers take the author from the same block, and with no block the author falls to the owner. Run on throwaway files: `comment_facts` gives `agent` for a plain key and `human` for `"created":` and `created :` on the same agent comment. By the code, `arm-pass.sh` then names it `owner`, `lint-waiting-clears.sh` counts it a human reply, `is_recap_click` takes an agent's `Recap:` line as the owner's click, `newest_ask` loses the ask, and `lint-leases.sh` loses the START record. An agent's comment read as the owner's is why this is worth building although no writer makes the spelling: the app, the heal (`emit_stamp`), `comment_file` and the merge all write plain `created:`, so it arrives only by hand or from another tool, and the validator passes it.
- **Not**:
  - not the four alone: the rest would keep the same fault under the same key and need a third card
  - not a shared comment reader in `lib.sh` to replace the copies (`comment_row` and `comment_facts` hold the same lines): a refactor, its own card if wanted
  - not `FM_KEY_AWK` whole, and no second key pattern beside `fm_key`
  - not a card's own `created`/`modified` (e9de9c63), not `lanework-merge.py` (388cb34b reads `created` through `split_doc`), not `heal-board.py` (its own parser reads a quoted key), not `post-ask.sh` `SINCE` (reads the comment it just wrote, always plain)
  - not the inner keys of the stamp (`"at":`, `"by":`): card 19c5ea7e
- **Split and order**: one worker, one branch, tests first in their own commit, red. After ed1f335f lands, never beside it: its working tree edits `post-ask.sh`, `lint-waiting-clears.sh`, `arm-pass.sh`, `lint-leases.sh`, `settle-question.sh` and `lease.sh`, within lines of these readers, and adds `FM_KEY_FN` and `wkey` to `lint-leases.sh` stage 1, which this card then uses for `created`. The proposal is written against `main` with ed1f335f in. 388cb34b shares only `tests/smoke.sh`, in `sec_merge` and `sec_heal_descriptors`: no order between the two. e9de9c63 shares `docs/scripts/work.md` and `tests/smoke.sh`, other sections: rebase, no wait.
- **Tier**: sonnet
- **Review**: adversarial. `comment_facts` in `lib.sh` is read by three scripts, and a wrong author verdict clears a waiting mark or arms a pass with no failing case on a plain board.
- **Verify**: per reader, a red case on a throwaway board: an agent comment spelled `"created":` and `created :`, flow and block, gives the author, time and session the plain spelling gives. Named outcomes: `comment_facts` prints `agent`; `arm-pass.sh` does not name it `owner`; `lint-waiting-clears.sh` does not count it a human reply; `is_recap_click` refuses it; `newest_ask` finds the ask; `lint-leases.sh` sees the START; `post-ask.sh` waits past its second; a second comment in the same second is refused. Plain boards print and write the same bytes. `created` written twice reads as each reader reads it today. Sections by `tests/scope.sh main`; `lib.sh` changes, so expect `full`.
- **Open calls**: none
- **Back if**:
  - a reader named above passes its red case on `main` as it stands (then it leaves the list, with the run in the record)
  - the same-second greps need more than a local change to follow `fm_key`
  - the shaper's inventory finds a reader outside the seven scripts above, or a writer that produces the spelling
  - ed1f335f lands in a form that moves these readers, or does not land
