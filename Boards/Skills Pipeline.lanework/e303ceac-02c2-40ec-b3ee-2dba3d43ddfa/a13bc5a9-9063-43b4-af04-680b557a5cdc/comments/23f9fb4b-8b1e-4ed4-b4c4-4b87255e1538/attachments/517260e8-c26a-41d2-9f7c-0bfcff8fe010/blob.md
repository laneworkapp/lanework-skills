# Walk: fix-utf8 at 96329180

- **Context**: card and plan record 11a68757 read; the brief's six checks walked. No linked threads.
- **Diff from the merge-base**: base 88fea03f; 5 files, 74 insertions, 6 deletions (lib.sh +13, post-ask.sh +11/-5, smoke.sh +51, two doc pages).
- **Correctness vs done-when**: own runs from a detached worktree of the branch on throwaway boards, LC_ALL=en_US.UTF-8, guide v130, session id unset.
  - Valid card with an accented and CJK title: posted, rc 0.
  - Bad byte in a second key, in a quoted title, in the body only: each rc 1, one stderr line naming the card and "is not valid UTF-8", no stdout, card and whole board byte-identical, no comments dir.
  - BOM plus bad byte: the BOM message wins. CR plus bad byte: the CR message wins.
  - `has_non_utf8` is Python `data.decode("utf-8")`, the validator's own call (`lanework-validate.py` lines 149-155); an unreadable file returns 1 (not "bad"), so the later steps report it as before.
- **Project conduct**: no assumed facts; the doc rows and the script header comment were updated with the code.
- **Both paths**: restamp awk failing. Own run with a fake awk that fails only for the restamp: merge-base post-ask.sh exits 2 with no message (comment landed, card unchanged); the branch exits 1 with `ask <id> landed, but the card could not be restamped; set waiting by hand`, which is the existing branch's text and exit code, and matches the work.md row (exit 1, new comment left, card unchanged).
  - Open item (3), a bad byte in the ask's own `--body` file, own runs:
    - Board at guide v130 (key-only gate): `lint-ask.sh` refuses it ("unreadable frontmatter (not-utf8)"), rc 1, nothing written. Safe.
    - Board below v130 (tried v100 and v104), UTF-8 locale: the old-form path copies the body byte for byte, post-comment lands the comment, then the `sed -n` that reads `created:` for `SINCE` dies `sed: RE error: illegal byte sequence`. rc 1, comment landed, `waiting` not set, two raw sed lines on stderr, not the set-by-hand message. Under LC_ALL=C: rc 0, fine.
    - The same run on the merge-base script gives the same result, so it is not caused by this branch; it is the sed between post and restamp, not the awk.
- **Fail-before**: fixer's red log (`utf8-red.log`, read with grep -a): every frontmatter shape fails at 82e538ee with the awk `towc` crash (rc 1 with the lease check, rc 2 with a comment landed without it); the body-only and C-locale cases fail on rc 0. The log stops at the first failing block, so the valid-CJK and failing-restamp cases never ran there. REASONED for the CJK case (a pass case). OWN RUN for the restamp case: the merge-base post-ask.sh exits 2, so the case's `rc = 1` and message asserts would be red.
- **Test adequacy**: cases sit in the post_comment section beside the neighbouring post-ask gate cases, same helpers (`gbd`, `mkguide`, `sum`). They assert exit, no comment, board checksum, the exact message, no `awk:` line, and the validator's `not-utf8` on each card. The one gap is the body-file case above.
- **Blast radius**: the other callers of `cr_free` (`resolve-ticket.sh`, `settle-question.sh`) and `bom_free` are untouched; the new helpers are called only by `post-ask.sh`; nothing else in lib.sh moved.
- **Population**: not run: smoke.sh (shared lock). Static checks (`bash -n`, check-refs, check-sizes) belong to the lead's full run. Not checked: the docs README word counts.
