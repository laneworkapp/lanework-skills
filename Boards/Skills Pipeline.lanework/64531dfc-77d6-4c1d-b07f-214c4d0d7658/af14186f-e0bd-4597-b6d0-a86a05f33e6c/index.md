---
schema: 1
kind: card
title: "start-card loses a piped --comment"
order: 31744
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T01:41:42Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:49:51Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:19:52Z
---
`start-card.sh --comment` reads line 1 from the path before `post-comment.sh` opens it, so a piped comment is likely lost in part.

## What is wrong

Read from the code, not run. The script's `awk` takes the first line from the path, and `post-comment.sh` then opens the same path again. The copy that fixes the other scripts comes too late for this one.

## Source

[Counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd/444a07b4-4e2b-4b97-90bc-46153b484351) on [the piped body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd).
