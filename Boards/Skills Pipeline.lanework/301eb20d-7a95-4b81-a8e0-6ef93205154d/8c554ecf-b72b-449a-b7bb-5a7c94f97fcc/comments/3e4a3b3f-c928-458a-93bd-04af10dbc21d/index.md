---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:29:38Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:29:38Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPER: proposal written, Build on the landing branch with the reader card**

- Body rewritten to counsel's ruling: `emit_str` writes every character libyaml will not read back as a `\uNNNN` escape; no hidden-key guard, no version bump.
- Checked on `main` at `6966f0a5`, set measured against libyaml over every code point: U+0000-001F less tab, LF and CR, U+007F-009F and U+FFFE-FFFF are refused raw; U+0085 is read as a space; surrogates crash the writer. U+2028, U+2029 and U+FEFF read back unchanged raw, so counsel's set is wider than libyaml needs by those three; built as ruled.
- Wrong in the first body: the title and body say "a space" (only U+0085 is); there is no `lib.sh` copy of `emit_str`. Wrong in the record: libyaml refuses an escaped surrogate pair, so the pair goes back as written and stays unreadable to libyaml, as it was; no crash.
- The heal's repair report line also prints through `emit_str`, so the heal died in a traceback on a surrogate; the same fix covers it.
- Out of scope, for the app's board: the board healer's identical `emit_str`, and the validator passing a raw control byte.
- Open calls: none.
