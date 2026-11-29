---
schema: 1
kind: lane
title: "Lane"
order: 1024
filter: [{by: "modified", op: "newer", days: 3}, {by: "due", op: "within", days: 7, note: "keep"}]
created:  {at: 2026-10-01T00:00:00Z, by: {name: claude, kind: agent, model: fixture}}
modified: {at: 2026-10-01T00:00:00Z, by: {name: claude, kind: agent, model: fixture}}
---
The lane.
