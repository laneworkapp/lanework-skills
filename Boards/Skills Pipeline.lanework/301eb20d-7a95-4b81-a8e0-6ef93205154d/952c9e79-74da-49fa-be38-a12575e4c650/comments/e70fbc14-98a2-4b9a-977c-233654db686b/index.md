---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:08:28Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:08:28Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPED: no build of its own; the one rule moves into the build of [the reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231).**

- **Decided**: counsel's record binds. The merge copy of `uncomment` gains the quoted-key colon rule, set by a closing quote alone, not by a counted closer, as `lib.sh` keeps it. The contract goes in both comment blocks; `lib.sh` gets a comment line, no code.
- **Evidence**: on a prototype, over 97,000 fuzzed values the reader still reads, no value YAML accepts is cut differently by the two copies. The fuzz must use tokens: 300,000 random characters found 0 differences on main, because `"a":#` almost never comes up. The corpus case asserts only on values PyYAML accepts; on junk YAML refuses the copies still differ.
- **Order**: second commit of the reader card's branch, one run.
