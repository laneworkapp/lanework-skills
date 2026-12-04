---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:28:13Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T11:28:13Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The Sizes sentence names no date, names `tests/check-sizes.sh` as the check and keeps the counted and left-out wording; 0 notes.

- **Stance**: adversarial, set by the lead's brief for this batch
- **Round**: 1
- **Card**: [The README date list still dates the heal word counts to 2026-10-10](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7d6b8ce8-94a3-48fc-8877-5f8945239de2)
- **Branch**: `card/small-batch` at `66cdd071`

**Blocking**: none.

**Notes**: none.

**Checked**

- **Correctness vs done-when**: `README.md:45 @ 66cdd071` "Counted with `wc -w` over the Markdown an agent reads" names no date, says "`tests/check-sizes.sh` checks every row against the files on each smoke run", and keeps "Scripts, and the templates only a script reads ... are left out" word for word. Own run: `grep -n '2026-' README.md` returns nothing at the head; `tests/check-sizes.sh` gives `61 rows, 0 wrong`; `tests/check-refs.sh` gives `285 references, 0 missing`.
  - The sentence's claim holds: `check-sizes.sh` checks each row against `wc -w`, each total against its rows and each summary row against its table.
- **Project conduct**: commit `3ccc94cd` touches only `README.md`, one line, plain message, separate from board writes. No "assume Y" shape.
- **Both paths**: one path, a prose edit. No other place in `README.md`, `CLAUDE.md`, `scripts/`, `tests/` or `skills/` cites the date list or "Measured with" (grep).
- **Fail-before**: FIXER RUN checked: `c1-before.txt` shows the control grep hitting line 45 with the old sentence, `c1-after.txt` no hit. A prose change has no failing test; the grep is the discriminating control.
- **Test adequacy**: no test added, as the card says; `sec_label_kinds` runs `check-sizes.sh` (own run: 25 passed, its log line `check-sizes: 61 rows, 0 wrong`).
- **Blast radius**: expected one sentence in `README.md`; actual 1 insertion, 1 deletion. The README count changes elsewhere on the branch belong to `66cdd071` (cards 9b4a9d8e and fe5f4c27), not this commit.
- **Population**: the "0 wrong" is over 61 rows in 9 skill tables; the empty grep is over the whole README, with the before run as its positive control.

**Hypotheses**, written before reading the fixer's raw outputs (`c1-before.txt`, `c1-after.txt`). 2 of 2 refuted.

1. The rewrite drops or rewords the exclusion clause: refuted, it is byte-identical.
2. Another file restates the date list and is left stale: refuted by grep over README, CLAUDE.md, scripts, tests and skills.
