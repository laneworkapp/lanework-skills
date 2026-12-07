---
schema: 1
kind: card
title: "Write and read multi-part questions"
order: 3072
created:  {at: 2026-12-07T11:58:49Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T11:58:49Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The app can now ask a question in several parts, each with its own choices (`0d413ffae`). Our `post-ask.sh` cannot write one, and nothing here reads the multi-line answer.

[The reader refresh](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/92a46d99-0ede-4f7a-9f4f-863156cea796) covers checking such questions, not writing or answering them.
