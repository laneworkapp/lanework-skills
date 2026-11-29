---
schema: 1
kind: card
title: "Merge: a symlink where a card folder is needed is written through, outside the repo"
order: 1024
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-29T04:08:20Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T04:08:20Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
When a symlink to a folder sits where the placement pass needs a card folder, the pass writes through the link, which can land files outside the repo.

## What is known (measured by the reviewer of 6eafb655, on a throwaway repo)

- Setup: `.trash/<card>/comments` is a symlink to a folder outside the repo, and a merge sends that card to the trash.
- The pass moves the card comment and writes its merge comment through the link, outside the repo.
- The report shows a raw git error: `Not re-homed: <card8> (git add -f … is beyond a symbolic link)`. The restamp stays unstaged, and a second run says there is nothing to resolve.
- Nothing is lost: the bytes stay staged in the index and the outside copy exists.
- The script on `main` before [6eafb655](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6eafb655-6a68-4997-8a9a-76b7aa9a901d) does the same. A dead symlink is already handled as a plain file.

## Likely fix

- `in_way` in `skills/merge/scripts/lanework-merge.py` treats any symlink on the path as blocking (`os.path.islink`), so the card is kept whole and named like a plain file in the way.
- Same pass: name the blocking file by its board-relative path in the report, so "remove that file" says which file.

## Not known

- Whether any real board has a symlink inside a card folder; `lint-symlinks.sh` exists because some do.
