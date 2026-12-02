---
schema: 1
kind: comment
created:  {at: 2026-12-02T02:28:48Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-12-02T02:28:48Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: REJECT.** Round 1 at `43385a48`: 2 blocking findings, both small fixes; 5 should-fix, 3 questions for the lead, 9 notes.

- **Stance**: adversarial (the diff rewrites persisted comment files: a migration)
- **Round**: 1
- **Card**: [A migrate skill that converts old questions to the ask key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cd96925a-3b2b-4594-a2ee-ff1be648e6a5)
- **Branch**: `migrate-skill` at `43385a48dec1e18cb411fda51b3060119c051952` (read off the branch)

**Blocking**

1. `skills/migrate/scripts/migrate-asks.py:312 @ 43385a4` "`os.path.isdir(os.path.join(p, d))`" against `skills/migrate/references/rules.md:7 @ 43385a4` "A symlinked comment is skipped with a `skip` line": a symlinked comment folder (or card or lane folder) is followed, and the file it points at is rewritten outside the board. Measured on a scratch board: a comment folder linked to a folder outside the board was converted (its checksum changed) with a `convert` line, no `skip`. In a git repo the dirty check does not see it either, so the write escapes both the refusal and the board diff. Only a symlinked `index.md` is skipped. Fix: skip any lane, card or comment folder that is a link (or whose real path is not under the board's real path), with a `skip` line; add a smoke case.
2. `skills/migrate/SKILL.md:23 @ 43385a4` "`<board>/.schema/bin/lanework-validate.py --schema <board>/.schema <board>`": the validator is committed as mode 100644 on every board checked, so this command fails with "Permission denied" and step 6 of the skill's own flow cannot run as written. It also restates the validate rule instead of linking it, and drops half of it (pass = exit 0 **and** no `DEPRECATED` line) and the no-`.schema/` fallback. Fix: cite `lanework/references/writes.md` (validate) and `lanework/references/founding.md` § Validate instead of a command, or at least `python3 "<board>/.schema/bin/lanework-validate.py" "<board>"`.

**Should fix**

1. **Tests do not pin the port.** 33 single-line mutations of a scratch copy of the script, `smoke.sh --only migrate` run for each: 20 killed, 13 survived. Survivors: code-span and fence exclusion removed; email boundary removed; label maximum 23 or 100; colon allowed in a label; label not trimmed; empty option text accepted; `Options:` counted below the first option; `trim` swapped for `str.strip`; `anyone` among handles not collapsed; `.trash/` entered; symlinked `index.md` followed; and `waiting` from any comment on the card accepted (the card's "nothing points at it" row is only tested with no `waiting` at all, never with `waiting` pointing at another comment). The `email` and `code_span` cases cannot discriminate: both have a `?` on line 1 and the excluded token is never in opening position. Add a case per survivor.
2. `migrate-asks.py:250 @ 43385a4` "`re.match(r\"ask\s*:\", p)`": a comment whose frontmatter already has a quoted key (`"ask": {for: kim}`) is not seen as migrated, and the script appends a second `ask` key (measured). Match an optionally quoted key.
3. `migrate-asks.py:287 @ 43385a4` "`.lstrip(\" \t\")`": `@kim: which?` leaves the body `: which?`, and `@kim, @sam which?` leaves `, @sam which?` (measured). Not found on the real boards, but cheap: drop a `:` or `,` directly after the last opening handle.
4. `migrate-asks.py:432 @ 43385a4` "`print(\"%s %s: %s\" % (kind, rel, what))`": paths are relative to the board, and nothing names the board, so the SKILL.md `find` one-liner's output over several boards cannot be traced back to a board. Print the board once before its lines.
5. **Port fidelity on CRLF**, `migrate-asks.py:254 @ 43385a4` "`lines = [p[:-1] if c else p ...`": the app keeps the CR. Measured with a Swift probe of Foundation: `components(separatedBy: "\n")` leaves `\r` on each line, `"\r"` is not blank under `.whitespaces`, and `"Options:\r"` is not `"Options:"`. So on a CRLF board the script converts three shapes the app never read as a question: an `Options:`-only question, a body opening with a blank line, and a 3-option comment where `- A: ` (empty text) was a button. Documented as a choice in `rules.md`; the card says the reading "must match what the app did". Either match the app or name the deviation in the rules as a ruling (see Questions 2).

**Questions for the lead**

1. **The bare `?` reading converts records.** Measured on scratch copies of all 47 boards in the sibling repos: 1,261 comments converted, 1 skip, every board still validates, and every body line removed is an option line, an `Options:` line, a blank collapse or a handle line. Only 2 conversions rest on the `?` reading alone (no handle, no `Options:` line), and both are agent records, not questions: [a DONE record](lanework://6c887de3-eb25-4b83-8750-31f1b8743f05/86a1b999-334c-41e5-86e2-70f9fa102bb8/54234ce7-951c-4d97-8096-9616618945f6) (its `?` is inside a code span, `sweep?.cancel()`) and [a measurement record](lanework://6c887de3-eb25-4b83-8750-31f1b8743f05/62df1858-1522-4b39-a76e-5e72193484f5/a4dd23fe-2cee-4f5a-94ef-b44cbea0533a). Their `- Review: …` and `- H1 …` bullets leave the body and become answer buttons. The old app misread them the same way, so the table is followed. Should a conversion resting on `?` alone become a `skip` line for a hand check instead? The owner rules on that.
2. CRLF and BOM: follow the app literally, or keep the forgiving reading? The app refuses a file with a BOM at load (`BoardLoader.swift` says so, and so does the validator), so the `bom` fixture pins converting a comment the app never showed.
3. The card's Risks say the skill "names the guide version it expects on the board". The repo forbids a guide version string under `skills/`, and no guide version carries the format yet. The SKILL text gives the warning in words only. Accept that, or wait for the guide version?

**Notes**

1. Unicode differences from Swift, all measured on the script and checked against a Swift probe where Foundation decides: label length counts code points that are not marks, not graphemes (`migrate-asks.py:117`), so a label of `A` plus 23 flag emoji (24 Characters, accepted by Swift) is rejected. A decomposed `Á` label passes `label[0].isascii()` (`:121`), but Swift's first Character is not ASCII. Handle characters use `isalpha` and not Swift's Alphabetic (`:62`): `@कि` gives `for: "क"` and leaves a lone vowel sign in the body. The boundary before `@` is read per code point (`:103`): `café@anyone` is a mention here, and not in Swift. None of these shapes occur on the real boards.
2. Option-shaped lines inside a fenced code block are read and removed, leaving an empty fence. Faithful to the old line scan, but it edits code blocks.
3. A whitespace-only option text (`- A:  `) becomes `text: " "`. Swift accepted it. The future `lint-ask.sh` "not empty" rule may reject it.
4. A card or lane folder passes the "not a board" check (it has an `index.md`), and the script exits 0 with `converted 0`. This is the repo's usual check (`read-board.sh`, `file-question.sh`), so it does not block.
5. A read-only (0444) comment file is replaced through the rename, and its mode is kept.
6. Duplicate labels are compared with `lower()`: `Straße` and `STRASSE` count as distinct. Fine unless the validator's uniqueness rule casefolds.
7. `for` values are lower-cased (`@Kim` → `kim`). The app compares handles without case, so nothing changes for it.
8. Not in the branch, by design: `CHANGELOG.md`, the version bump, and the board's `Skill` label value `migrate` (the lead's).
9. The fixer's reading `@anyone` anywhere on line 1 as a question reading never fired on the real boards (0 of 1,261).

**Checked**

- **Correctness vs done-when**: all 26 fixtures convert to their `after.md` (gate). The conversion table, row by row, by reading the code and running adversarial bodies through `convert()`: 2+ options with each reading; `@anyone` with 0 and 1 option; a named handle with `waiting` pointing at the comment (converts), absent (left alone), with an upper-case uuid (converts); duplicate labels skip; an existing `ask` key, or a nested `ask:` inside another key's value, or `ask:` in the body (handled correctly).
- **Port fidelity**: read `AskShape.swift`, `MentionGrammar.swift` and `CanonicalHandle` at app `d4009f3f3` beside the script. These match: the first non-blank line under `.whitespaces` (Zs plus tab, not `\f`, `\v`, NEL); one leading token as the opening test; option parse (`- ` after spaces or tabs, the first `: `, ASCII letter first, no colon, non-empty text); tail prefixes on the trimmed line; `Options:` only above the first option; `?` looked for on line 1 only; code exclusions over line 1 only; `fold` = `lowercased()` ≈ `lower()`. Differences: Should fix 5, Notes 1. Labels: Swift behaviour **measured** with a scratch Swift probe of Foundation; the rest **reasoned** line by line.
- **Write safety** (measured): frontmatter lines byte for byte, `ask` appended before the closing `---`, no stamp touched; CRLF and BOM kept; trailing spaces kept; body with no final newline kept; a body that is only `@anyone`; blank collapse only after a removal; a `---` line in the body; a comment line ending the frontmatter; non-UTF-8 → skip; no frontmatter → skip; CR-only line endings → skip; unreadable file → skip; a comment folder with no `index.md` → ignored; `.trash/` → ignored; the mode kept after the atomic temp-and-rename.
- **Emitted YAML**: 101 cases (47 option texts, 46 labels, 11 handles, 1 handle list) covering quotes, backslash, `: `, ` #`, a leading `@ ! & * [ { > | %` and backtick, `yes/no/null/~/1e3/0x10`, `On/off/True/Inf/NaN` as labels, tab, NBSP, non-ASCII, emoji with ZWJ, U+2028, U+2029, U+0085, U+FEFF, U+FFFE, C0 controls, DEL, and 5,000 characters. Each read back by the board validator's own `parse_document` and by Ruby's Psych: 0 mismatches in either reader.
- **Refusals and exits** (measured, tree digest before and after): no `index.md` or a missing folder → 1, with nothing written. A modified or a staged-only target → 1, nothing written, and the file named. `--dry-run` on a dirty board → 0, a note, nothing written. `--force` applies. Dirty files the script would not rewrite, and an untracked file at the repo root → no refusal (as specified). A board outside any repo, and a board path given through a symlinked `/tmp` path → work. No arguments, an unknown flag, `-h`, two boards, `--dry-run` alone → 2.
- **Scale**: 1,000 comments (500 convertible) in a git repo: dry run 0.32 s, apply 0.46 s, rerun 0.12 s with `converted 0`. Validator 0 failures over 1,059 documents.
- **Skill text**: telegraphic; one topic per file except blocking 2; no guide version string; nothing about this repo's process; citations resolve (`check-refs.sh`). The `find` one-liner works on a folder and board names containing spaces (measured). The blocked-write command, the too-early warning and never committing are all present. `plugin.json`, the README table, the install line, "nine", and the sizes (`check-sizes.sh`) are correct.
- **Project conduct**: one commit holding only skill, test and README changes; no board writes in it; no "assume Y" shapes beyond the documented choices raised above.
- **Both paths**: a git repo and no repo, dry run and apply, LF and CRLF, own `waiting` and none: each exercised. The symlinked-folder path was not handled (blocking 1).
- **Fail-before**: not applicable to a new script. Instead, **OWN RUN**: the mutation pass in Should fix 1.
- **Test adequacy**: fixtures and section named and placed like their neighbours (`tests/fixtures/<skill>/`, `sec_migrate`). Adequacy gaps: Should fix 1.
- **Gates (OWN RUN, worktree, foreground)**: `smoke.sh --only static,migrate,headers,usage_guard` → `smoke: 18 passed`. `--only migrate` run 10 times serially → `8 passed` each time (10 of 10). `check-sizes: 61 rows, 0 wrong`. `check-refs: 277 references, 0 missing`. `git status --short` in the worktree empty before and after.
- **Blast radius**: 65 files: `plugin.json`, `README.md`, the skill (3 files), 58 fixture files, `smoke.sh`. As the card lists, less `CHANGELOG.md` (Notes 8).
- **Population**: 33 mutants, 20 killed. 101 YAML cases, 0 mismatches. 47 boards, 1,261 converted, 1 skipped, 0 validator failures, 2 conversions on `?` alone.

**Hypotheses**, formed from the card and the diff. The fixer's [record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cd96925a-3b2b-4594-a2ee-ff1be648e6a5/2442bd90-bac8-4917-bef9-4aa0ff36ee02) had been read with the thread first, so the read order was not kept. 7 of 10 held.

1. The CR handling differs from the app: held (Should fix 5).
2. Grapheme against code point in labels: held (Notes 1).
3. The handle character set differs: held (Notes 1).
4. A quoted `ask` key gets duplicated: held (Should fix 2).
5. Symlinks escape the board: held (Blocking 1).
6. Emitted YAML breaks on some text: refuted (101 cases, 2 readers).
7. The dirty check misfires on a symlinked board path: refuted.
8. Slow on large boards: refuted.
9. The fixtures do not pin the port's details: held (Should fix 1).
10. Real records get converted: held, 2 of 1,261 (Questions 1).
