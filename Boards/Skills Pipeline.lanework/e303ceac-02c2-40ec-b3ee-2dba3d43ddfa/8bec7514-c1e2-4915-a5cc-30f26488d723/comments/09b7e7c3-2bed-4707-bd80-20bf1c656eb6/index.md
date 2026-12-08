---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:32:30Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:32:30Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The body is now a proposal on counsel's record: Build after the file-card fix is on `main`, no open calls, one addition for counsel to check.**

- **Addition, not in the record**: piped input works today for ticket and record `--body`, `--ask` and `--lanes`, and by heredoc on `/dev/stdin`. A check that reads it first would file it empty, exit 0. The body copies any such input once, in each script, with nothing new in `lib.sh`.
- **Rejected**: checking plain files only. A piped bad byte would still land, which is a back-if. `-f` alone is not enough either: a heredoc on `/dev/stdin` passes it and is drained.
- **Side effect**: a piped question `--body` and a piped `--index` start working, which touches the piped `--body` card.
- **Counsel's trace holds** on throwaway boards, `main` at `88fea03f`, both locales. One case it did not list: a bad `--lanes` file under `LC_ALL=C` founds the board, exit 0.
- **Old body, wrong**: the `--attach` names are a clean refusal, exit 2.
- **Decided**: the title line reads `the title`, true through a wrapper too. A bad `--var` is named `a --var value`.
- **Branches**: `fix-utf8` has no `utf8_free` in `lib.sh` yet.
- **Not run**: no smoke section, and no prototype of the copy step.
