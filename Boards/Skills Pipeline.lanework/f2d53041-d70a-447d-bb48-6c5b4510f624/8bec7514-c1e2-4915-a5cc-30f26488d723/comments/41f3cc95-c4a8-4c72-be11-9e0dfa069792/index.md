---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:27:31Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:27:31Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: four scripts (`file-ticket.sh`, `file-question.sh`, `file-record.sh`, `found-board.sh`) refuse every argument and input file that is not valid UTF-8 before they stage anything; `post-comment.sh` is left out**

Traced on throwaway boards with `main` at `88fea03f`, each case under `en_US.UTF-8` and `LC_ALL=C`. No smoke section run.

- **Traced**: the title is the mildest case. It writes nothing. Other inputs land files the validator fails, exit 0.
  - Title (`file-ticket.sh`, `file-record.sh --title`): exit 1, nothing written. UTF-8 locale: an `awk:` line and `triple brace in the frontmatter`. `C`: a `compact_fm` traceback.
  - Title (`file-question.sh`), and its `--round`: a traceback in both locales, nothing written.
  - `--why` (ticket, question): **lands**, exit 0, a founding comment that is not UTF-8.
  - `--depends` (question): **lands**, exit 0, the bytes in the card body. The ticket's `--depends` is already refused, exit 2, by its link pattern.
  - `--body` (ticket, record): **lands**, exit 0. Question: exit 2 with a bare `awk:` line under UTF-8, lands under `C`.
  - `--ask` file (question): **lands**, exit 0, with a lint warning.
  - `found-board.sh`, `--title`, a `--var` value, or a folder name that supplies the title: a traceback, plus `tr: Illegal byte sequence` under UTF-8. No folder made. Both founding wrappers pass the same failure through.
  - `found-board.sh`, `--lanes` file, UTF-8 locale: exit 2 with a bare `awk:` line, and **a board folder holding only `index.md` is left behind**. The header says a failed lane is undone.
  - The validator, run on the discovery board: `not-utf8` on every landed file.
  - `post-comment.sh --attach` with such a file name: exit 2, `no such file`, nothing written. The volume refuses to hold the name, so the file cannot exist here.
- **Approach**: check the inputs at the door, as [the file-card record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8/f04cca92-f6c3-431a-9c3e-be88e7e6a5e1) rules, with that card's two helpers and nothing new in `lib.sh`. A value given as an argument: exit 2, nothing written, one line naming the argument. A file's content: exit 1, nothing written, the file guard's note. Each check sits after the script's existing usage checks and ahead of the first reader of that value. Checking the staged output once before the `mv` would be less code, but the readers crash before the stage is complete, and its message could not name the argument.
  The inputs:
  - `file-ticket.sh`: the title, `--why`, the `--body` file.
  - `file-question.sh`: the title, `--round`, `--why`, each `--depends`, the `--body` and `--ask` files.
  - `file-record.sh`: `--title`, the `--body` file.
  - `found-board.sh`: the title in force (from `--title`, else the folder name; the line says which), each `--var`, the `--index` and `--lanes` files. No folder is made.
  The card's title and body widen to say this. Its `Skill` labels become `plan`, `discovery` and `lanework`; `work` goes.
- **Not**:
  - Not the `--attach` names. Measured above: already a clean refusal, and no smoke case can make the file.
  - Not `post-comment.sh --body`. It lands a comment that is not UTF-8, exit 0 (measured), so the fault is real. But `start-card.sh` and `post-ask.sh` call it and have exit paths of their own, and `settle-question.sh --ruling`, `resolve-ticket.sh --resolution` and the `post-ask.sh` options take the same kind of input. One follow-up card for those, named in Risks.
  - Not a general undo for a failed lanes pipeline in `found-board.sh`. The door check closes the one measured way in. The gap is named in Risks.
  - Not what the board already holds: a lane's defaults, the question card's title that `file-record.sh` links, the citation scan. A board with such a file fails its validator before any script runs.
  - Not the skills' own templates, and not a link-shape check on the question's `--depends`.
  - Not a validator run after the `mv` in the three scripts that have none.
  - Not a transcode, a replacement character, or a locale change around a reader, as on the file-card card.
  - Not `--from` in `file-record.sh`: it is matched against lane titles and never written.
- **Split and order**: one worker, one branch. Build only after [the file-card fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8) is on `main`: both helpers come from there, by the names and messages they landed with. That fix waits on [the post-ask fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) (`fix-utf8`), so this card depends on it too. Of the other four fixes in flight, none is needed. [The stderr-lines fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) edits other lines of `file-question.sh`: either order merges. Files: the four scripts (the calls, the headers' exit lines), `docs/scripts/plan.md`, `docs/scripts/discovery.md`, `docs/scripts/lanework.md`, `tests/smoke.sh`. Tests first, in their own commit, red. Shaping need not wait for the helpers: the proposal names them by role.
- **Tier**: sonnet
- **Review**: standard. Adversarial if the diff touches `lib.sh`, `post-comment.sh`, a founding wrapper or a reader's locale.
- **Verify**: new smoke cases on throwaway boards, each under `en_US.UTF-8` and `LC_ALL=C`:
  - Every argument listed above, with a Latin-1 byte, and one cut-off two-byte sequence per script: exit 2, a line naming the argument, no `Traceback`, no `awk:` or `tr:` line, no brace message, no new folder in any lane.
  - Every file listed above with a bad byte: exit 1, the guard's note, nothing new on the board.
  - `found-board.sh`: after each refusal the board folder does not exist. A folder name with a bad byte and no `--title` is refused by name. Each founding wrapper with a bad title exits with the same code and line.
  - A valid accented and CJK value in every one of these inputs still files and founds, validator clean (passes before and after).
  - The existing cases of the three sections pass unchanged.
  - The closing record gives the changelog sentence and names the narrowing: `--why`, the question's `--depends`, the bodies and `--ask` were written before with exit 0 and are refused now.
- **Open calls**: none
- **Back if**:
  - Either helper is not on `main`, or landed in a shape that cannot name these arguments.
  - The fix needs a change to `lib.sh`, `post-comment.sh`, a template or a founding wrapper.
  - A bad byte from an input of these four scripts, other than the stamp values, still reaches a file on the board.
  - A check changes the exit code or message of an existing refusal.
