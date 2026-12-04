---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:15:45Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:15:45Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence, round 2: review notes 1 to 3 of [d5d036b6](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979/d5d036b6-c969-4f6b-9a10-1e34ad0aeb83) fixed on `card/fm-title` (`94e9d1e1` cases, `a5f5604f` fix, from `71045fb4`).**

- **Decided**: full parity with `read-board.sh`'s `" ".join(s.split())`, at no extra cost for most titles. Whitespace = Python's `str.split` set (tab, LF, VT, FF, CR, U+001C..U+001F, space, U+0085, U+00A0, U+1680, U+2000..U+200A, U+2028, U+2029, U+202F, U+205F, U+3000), literal or decoded, matched as bytes: every locale reads the same. No gap left to record.
- **Decided**: linear collapse in two steps. The awk that joins the folded lines (`LC_ALL=C`) also folds space and tab runs, and flags a title holding a backslash or any other whitespace byte. A title with no flag needs only a one-space trim at each end, with no new process. A flagged title takes one `perl` pass after `scalar_text`. Space and tab only in awk, because a U+00A0 before `#` is no YAML blank: `a<U+00A0>#b` stays text, `a #b`, as Python reads it.
- **Decided**: the length check is a timed bound, not a structural one. No structural check catches a superlinear bash expansion. The bound is 10 s (`perl alarm`) on a 9000-character title of short words, against about 0.03 s now, so load cannot flake it.
- **Fail-before** (measured, `71045fb4` plus the new cases): `--only arm_pass` → `smoke: failed in section arm_pass` at the new case, 26 ok before it. Under `LC_ALL=C`, U+00A0, U+3000 and U+001C were kept as bytes. Timed separately at `71045fb4`: 3000 chars 0.441 s (C), 2.588 s (UTF-8); 9000 chars 6.080 s (C), and UTF-8 killed by the 10 s alarm (rc 142).
- **Pass-after** (measured, `a5f5604f`, each run alone): `arm_pass` 49 passed (+1), `static` 6, `lease` 65, `founding` 16, `cite_as` 10. Timed, one fresh `bash` that sources `lib.sh` and calls `fm_title`: 3000 chars 0.024 s (C), 0.025 s (UTF-8); 9000 chars 0.026 s (C), 0.034 s (UTF-8). A 9000-character plain title: 0.032 s and 0.053 s. An escaped title (`\t`, U+00A0), about 9000 chars: 0.036 s and 0.037 s.
- **Note 3**: the `cite_of` comment sits directly above `cite_of()` again.
