# Result record

Rules: `references/writing.md` § Record vs ask, § The record. Two uses: the record of a build (the fixer's or the lead's evidence), and the record that closes a card. A check or a choice still owed → its own ask, never a line here (`references/writing.md` § Short form).

Post everything below a line as the comment body. Drop a label that has nothing, except **Not verified**: write `none`.

## Built

---

**Built: <what now holds, one sentence>, at `<sha>` on `<branch>`.**

- **Fail-before**: <the command, at which sha, the one line it failed with>
- **Pass-after**: <sections or suites, each count with its total>
- **Departed from the card**: <what was built differently, and why>
- **Limit seen, unchanged**: <what the change leaves as it was>
- **Not verified**: <what was not run, and whose it is>
- **Attached**: [<what it is>](attach:<file name>): <what it showed>

## Closing

Says only what the thread does not hold yet (`references/writing.md` § The record).

---

**Done: <what now holds, one sentence>, merged to `<branch>` as `<sha>`.**

- **Evidence**: [the build record](lanework://<board>/<card>/<comment>), [the verdict](lanework://<board>/<card>/<comment>)
- **Since the verdict**: <a rebase, a conflict resolved, a rerun and its counts>
- **Follow-ups**: <each a card link>
- **Not verified**: <what stays unchecked after merge>
