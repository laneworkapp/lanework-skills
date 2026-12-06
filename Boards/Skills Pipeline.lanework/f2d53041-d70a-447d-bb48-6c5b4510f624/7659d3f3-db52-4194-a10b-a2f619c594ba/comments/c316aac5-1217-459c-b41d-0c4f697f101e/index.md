---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:27:01Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:27:01Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Proposal written, recommending Build; counsel's single consumption check misses two drop shapes, and its third Back if fires.**

- **Decided**: two tests beyond "the parse reaches the end of the `labels` lines": every inner `- ` mapping read reaches its end, and the parse yields no key but `labels`. Both stay in `lib.sh`.
- **Wrong in the counsel record**: "the parser stops at the first line it cannot place". A column-0 item under an indented list (its "2 then 0") and a tab-indented item are read to the end as a second key, then ignored. A short line in a nested value inside a `- ` entry stops an inner read whose position is ignored.
- **For counsel, Back if 3**: a repeated key in an entry, a key line indented long and a block scalar lose or alter text with every line consumed. The body leaves them out, under Risks.
- **Recommended on those three**: a card of its own. A repeated key cannot be seen from `lib.sh` without editing `heal-board.py` or adding a second reader, which is Back if 4 or a Not.
- **For counsel, Back if 1**: the block scalar is valid YAML and is misread today on a board with no validator. The proposed tests do not refuse it.
- **Accepted limitation**: a column-0 `foo: bar` between items still writes; the lines stay on disk.
- **Evidence**: throwaway boards with and without `.schema`; the repro in the body run as written less its edit by hand. The tests were run as a prototype, not as a change to `lib.sh`; no smoke run.
- **Branches**: needs `fix-label-read` for `--card`; it holds test cases only so far, as do `fix-restamp` and `fix-heal-bom`.
- **Attached**: [the shapes run through label-card](attachments/dfa90601-7306-4238-a9a3-59200ae272cb/blob.txt), with which test catches each; [the lines the tests cannot see, the valid controls and the 310-value count](attachments/fce6c1bd-710d-4983-8f37-2b0ddf34b1e9/blob.txt).
