---
schema: 1
kind: card
title: "Merge: a symlink where a card folder is needed is written through, outside the repo"
order: 2048
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-29T04:08:20Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T15:18:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-11-29T15:48:48Z
---
When a symlink to a folder sits where the placement pass needs a card folder, the pass writes through the link, which can land files outside the repo.

## What happens now (measured on a throwaway repo by the reviewer of 6eafb655)

- Setup: `.trash/<card>/comments` is a symlink to a folder outside the repo, and a merge sends that card to the trash.
- The pass moves the card comment and writes its merge comment through the link, outside the repo.
- The report shows a raw git error: `Not re-homed: <card8> (git add -f … is beyond a symbolic link)`. The restamp stays unstaged, and a second run says there is nothing to resolve.
- Nothing is lost: the bytes stay staged in the index and the outside copy exists.
- A dead symlink is already handled as a plain file, since [6eafb655](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6eafb655-6a68-4997-8a9a-76b7aa9a901d).

## The fix

In `skills/merge/scripts/lanework-merge.py`:

1. `in_way` treats a symlink at any path component below the board folder as blocking, live or dead. The card is then kept whole and named, exactly as for a plain file in the way. Components above the board folder are never looked at, so a board reached through a symlinked parent works as before.
2. The reason text names the blocking file by its board-relative path, for a plain file and a symlink alike, and says "a symlink" where it is one. "Remove that file" then says which file.
3. When a stopped merge resolves nothing because every remaining card is blocked, the report no longer prints "Nothing was lost, so no merge comment."

`skills/merge/references/rules.md` § Limits: the plain-file bullet also covers a symlink.

## What it touches

- `skills/merge/scripts/lanework-merge.py`
- `skills/merge/references/rules.md`
- `tests/merge-case.sh` (`blocked` mode) and `tests/smoke.sh` if a new mode line is needed
- `README.md` Sizes rows if a word count moves

## Verified by

New phases in the `blocked` mode of `tests/merge-case.sh`, each failing on the old script:

- a live symlink at `.trash/<card>/comments` pointing outside the repo: nothing is written through the link (the outside folder stays empty), the card stays whole in its old folder, the report names the card and the board-relative path and says symlink, no git error text, a second run changes nothing
- the same with the symlink at `.trash/<card>` and at `<lane>/<card>/attachments`
- a dead symlink: still kept whole and named
- a stopped merge with a symlink in the way: the card is left unmerged and untouched, the others are resolved
- a stopped merge rerun with only blocked cards left: the report has no "Nothing was lost" sentence
- the board folder itself reached through a symlinked parent directory: an ordinary merge still resolves and places as before
- the existing plain-file phases still pass, now asserting the board-relative path in the report

Then `tests/smoke.sh --only merge,label_kinds`, every existing `merge-case.sh` mode, then the full smoke.

## Done when

- With a live symlink in the way, no file is created outside the repo and no raw git error prints.
- Every blocked report line names the blocking path relative to the board.
- A board under a symlinked parent merges as before.

## Accepted

- A board that keeps a card folder behind a symlink on purpose is now reported as blocked rather than written through. `lint-symlinks.sh` already flags such boards.
